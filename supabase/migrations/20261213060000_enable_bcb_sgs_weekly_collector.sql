-- Initial attempt to schedule official BCB SGS snapshots.
-- Follow-up migration 20261213061000_suspend_bcb_sync_job.sql suspends this
-- synchronous DB collector after the external HTTP call exceeded its 5s timeout.
create extension if not exists http with schema extensions;
create extension if not exists pg_cron with schema pg_catalog;

update public.sources set is_active=true, notes=coalesce(notes,'')||E'\nColeta automática planejada somente para API pública SGS do Banco Central.'
where code='BCB_SELIC_SGS' and permission_status='public_allowed';

insert into public.market_indicators(code,name,category,unit,provider,frequency,description,source_id,is_active)
select 'IPCA_BCB_SGS','IPCA mensal — variação (%)','inflation','percent','Banco Central do Brasil / SGS série 433','monthly',
'Variação mensal do IPCA, série 433 do SGS. Indicador macroeconômico nacional; não representa inflação municipal.',s.id,true
from public.sources s where s.code='BCB_SELIC_SGS'
on conflict(code) do update set source_id=excluded.source_id,is_active=true;

insert into public.source_endpoints(source_id,code,endpoint_url,method,format,schedule_cron,is_enabled,access_notes)
select s.id,'sgs_selic_meta_432','https://api.bcb.gov.br/dados/serie/bcdata.sgs.432/dados/ultimos/10?formato=json','GET','json','0 11 * * 1',true,
'API pública oficial BCB/SGS. Coleta pretendida semanal 08:00 America/Fortaleza.'
from public.sources s where s.code='BCB_SELIC_SGS'
on conflict(source_id,code) do update set endpoint_url=excluded.endpoint_url,format='json',schedule_cron=excluded.schedule_cron,is_enabled=true,access_notes=excluded.access_notes;

insert into public.source_endpoints(source_id,code,endpoint_url,method,format,schedule_cron,is_enabled,access_notes)
select s.id,'sgs_ipca_mensal_433','https://api.bcb.gov.br/dados/serie/bcdata.sgs.433/dados/ultimos/6?formato=json','GET','json','0 11 * * 1',true,
'API pública oficial BCB/SGS. Valores nacionais mensais; não inferir município.'
from public.sources s where s.code='BCB_SELIC_SGS'
on conflict(source_id,code) do update set endpoint_url=excluded.endpoint_url,format='json',schedule_cron=excluded.schedule_cron,is_enabled=true,access_notes=excluded.access_notes;

create or replace function public.collect_bcb_weekly()
returns jsonb language plpgsql security definer
set search_path=public,extensions,pg_catalog as $$
declare
 v_source uuid; v_indicator uuid; v_endpoint uuid; v_run uuid;
 v_response extensions.http_response; v_item jsonb; v_date date; v_value numeric;
 v_seen int:=0; v_new int:=0; v_series text; v_url text;
begin
 select id into v_source from public.sources where code='BCB_SELIC_SGS' and permission_status='public_allowed' and is_active=true;
 if v_source is null then raise exception 'Fonte BCB não autorizada/ativa'; end if;
 for v_series,v_indicator,v_url in
  select '432',id,'https://api.bcb.gov.br/dados/serie/bcdata.sgs.432/dados/ultimos/10?formato=json' from public.market_indicators where code='SELIC_META'
  union all
  select '433',id,'https://api.bcb.gov.br/dados/serie/bcdata.sgs.433/dados/ultimos/6?formato=json' from public.market_indicators where code='IPCA_BCB_SGS'
 loop
  select id into v_endpoint from public.source_endpoints where source_id=v_source and code=case v_series when '432' then 'sgs_selic_meta_432' else 'sgs_ipca_mensal_433' end;
  insert into public.collection_runs(source_id,endpoint_id,trigger_type,status,started_at,metadata)
  values(v_source,v_endpoint,'scheduled','running',now(),jsonb_build_object('provider','BCB SGS','series',v_series,'url',v_url)) returning id into v_run;
  v_response:=extensions.http_get(v_url);
  if v_response.status<200 or v_response.status>=300 then
   update public.collection_runs set status='failed',finished_at=now(),error_message='HTTP '||v_response.status where id=v_run;
   continue;
  end if;
  for v_item in select value from jsonb_array_elements(v_response.content::jsonb) loop
   v_date:=to_date(v_item->>'data','DD/MM/YYYY'); v_value:=replace(v_item->>'valor',',','.')::numeric; v_seen:=v_seen+1;
   if not exists(select 1 from public.raw_records where source_id=v_source and external_id='SGS-'||v_series||'-'||to_char(v_date,'YYYY-MM-DD')) then
    insert into public.raw_records(source_id,endpoint_id,collection_run_id,external_id,record_type,source_url,payload,payload_hash,processing_status,processed_at)
    values(v_source,v_endpoint,v_run,'SGS-'||v_series||'-'||to_char(v_date,'YYYY-MM-DD'),'official_economic_series_observation',v_url,
    v_item||jsonb_build_object('series_code',v_series,'captured_at',now()),md5(v_item::text||v_series),'processed',now());
   end if;
   if not exists(select 1 from public.market_indicator_observations where indicator_id=v_indicator and observed_date=v_date and source_id=v_source) then
    insert into public.market_indicator_observations(indicator_id,observed_date,reference_period,value,source_id,source_url,confidence,metadata)
    values(v_indicator,v_date,to_char(v_date,'YYYY-MM'),v_value,v_source,v_url,'high',
    jsonb_build_object('series_code',v_series,'provider','Banco Central do Brasil — SGS','national_scope',true));
    v_new:=v_new+1;
   end if;
  end loop;
  update public.collection_runs set status='success',finished_at=now(),records_seen=jsonb_array_length(v_response.content::jsonb) where id=v_run;
  update public.source_endpoints set last_checked_at=now() where id=v_endpoint;
 end loop;
 return jsonb_build_object('status','success','records_seen',v_seen,'observations_inserted',v_new,'captured_at',now());
end $$;
revoke all on function public.collect_bcb_weekly() from public,anon,authenticated;
grant execute on function public.collect_bcb_weekly() to postgres,service_role;
select cron.schedule('radar-bcb-sgs-weekly','0 11 * * 1','select public.collect_bcb_weekly();');
