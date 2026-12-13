insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Kenlo - Fichas detalhadas dos anúncios de empreendimentos novos','broker_listing','https://portal.kenlo.com.br/empreendimento/','public_web','Fichas detalhadas vinculadas aos IDs do catálogo de empreendimentos novos; fonte publicitária de responsabilidade da imobiliária anunciante, não confirma estoque nem documentos oficiais.',true,'weekly',70,'{"city_ibge":"2504009","refresh_batch_size":123,"detail_pages":true}'::jsonb
where not exists(select 1 from public.data_sources where base_url='https://portal.kenlo.com.br/empreendimento/');

create or replace function public.radar_upsert_kenlo_detail_record(
 p_source_id uuid,p_candidate_id uuid,p_listing_id text,p_source_url text,p_payload jsonb,p_payload_hash text
)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_old_hash text; v_changed boolean; v_now timestamptz:=now();
begin
 select payload_hash into v_old_hash from public.source_records where source_id=p_source_id and external_id='kenlo-detail:'||p_listing_id limit 1;
 v_changed:=v_old_hash is distinct from p_payload_hash;
 insert into public.source_records(source_id,external_id,entity_type,candidate_id,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at)
 values(p_source_id,'kenlo-detail:'||p_listing_id,'development_candidate',p_candidate_id,p_source_url,coalesce(p_payload,'{}'::jsonb),p_payload_hash,v_now,v_now,v_now)
 on conflict(source_id,external_id) do update set candidate_id=excluded.candidate_id,source_url=excluded.source_url,payload=excluded.payload,payload_hash=excluded.payload_hash,
  last_seen_at=v_now,last_changed_at=case when public.source_records.payload_hash is distinct from excluded.payload_hash then v_now else public.source_records.last_changed_at end;
 if p_candidate_id is not null then
  update public.discovery_candidates set
   raw_claims=coalesce(raw_claims,'{}'::jsonb)||jsonb_build_object('kenlo_detail_pages',coalesce(raw_claims->'kenlo_detail_pages','{}'::jsonb)||jsonb_build_object(p_listing_id,coalesce(p_payload,'{}'::jsonb)),'last_kenlo_detail_payload',coalesce(p_payload,'{}'::jsonb)),
   claimed_address=case when coalesce((p_payload->>'address_conflict')::boolean,true)=false and nullif(trim(claimed_address),'') is null then nullif(p_payload->>'location_claim','') else claimed_address end,
   claimed_stage=coalesce(claimed_stage,nullif(p_payload->>'claimed_stage','')),
   confidence=greatest(coalesce(confidence,0),70),last_seen_at=v_now
  where id=p_candidate_id;
  if v_changed then
   update public.evidence_records set is_current=false where source_id=p_source_id and candidate_id=p_candidate_id and field_name='kenlo_detail_snapshot:'||p_listing_id and is_current=true;
   insert into public.evidence_records(source_id,candidate_id,field_name,field_value,source_url,observed_at,confidence,is_current)
   values(p_source_id,p_candidate_id,'kenlo_detail_snapshot:'||p_listing_id,coalesce(p_payload,'{}'::jsonb),p_source_url,v_now,70,true);
  end if;
 end if;
 return jsonb_build_object('candidate_id',p_candidate_id,'changed',v_changed);
end $$;
revoke all on function public.radar_upsert_kenlo_detail_record(uuid,uuid,text,text,jsonb,text) from public,anon,authenticated;
grant execute on function public.radar_upsert_kenlo_detail_record(uuid,uuid,text,text,jsonb,text) to service_role;
do $$ declare v_job bigint; begin
 select jobid into v_job from cron.job where jobname='radar-weekly-kenlo-detail-refresh-monday' limit 1;
 if v_job is not null then perform cron.unschedule(v_job); end if;
 perform cron.schedule('radar-weekly-kenlo-detail-refresh-monday','15 10 * * 1',
  $cmd$select net.http_post(url:='https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-kenlo-detail-collector',headers:=jsonb_build_object('Content-Type','application/json'),body:='{}'::jsonb);$cmd$);
end $$;
