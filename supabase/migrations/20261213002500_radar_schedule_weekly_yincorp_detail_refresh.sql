update public.data_sources set configuration=configuration||jsonb_build_object('detail_pages',jsonb_build_array(
jsonb_build_object('canonical_key','campina-grande|inspire-itarare-residence-i','url','https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733'),
jsonb_build_object('canonical_key','campina-grande|life-jardim-tavares-residence','url','https://www.yincorp.com.br/pb/campina-grande/empreendimento/life-jardim-tavares-residence--orulo-83737'),
jsonb_build_object('canonical_key','campina-grande|trend-residence','url','https://www.yincorp.com.br/pb/campina-grande/empreendimento/trend-residence--orulo-83699')
))
where name='Yincorp/Órulo - Catálogo de empreendimentos';

do $job$
declare existing_job_id bigint;
begin
  select jobid into existing_job_id from cron.job where jobname='radar-weekly-yincorp-detail-refresh-monday' limit 1;
  if existing_job_id is not null then perform cron.unschedule(existing_job_id); end if;
  perform cron.schedule(
    'radar-weekly-yincorp-detail-refresh-monday',
    '0 10 * * 1',
    $cmd$select net.http_post(
      url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-yincorp-detail-collector',
      headers := jsonb_build_object('Content-Type','application/json'),
      body := '{}'::jsonb
    );$cmd$
  );
end
$job$;

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
select 'weekly_yincorp_detail_refresh','0 7 * * 1','America/Fortaleza',true,
'{"function":"radar-yincorp-detail-collector","purpose":"Refresh detail pages, prices and reported inventory by configuration for canonical Yincorp developments."}'::jsonb
where not exists(select 1 from public.collection_schedules where name='weekly_yincorp_detail_refresh');