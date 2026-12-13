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
   claimed_address=case
    when coalesce((p_payload->>'address_conflict')::boolean,true)=false and nullif(trim(p_payload->>'location_claim'),'') is not null then p_payload->>'location_claim'
    when nullif(trim(claimed_address),'') is not null and (length(claimed_address)>180 or claimed_address !~* '(Rua|Avenida|Av\.|Travessa|Alameda|Praça|Rodovia|Estrada|BR-[0-9]+)') then null
    else claimed_address end,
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
update public.discovery_candidates c set claimed_address=null
where c.id in (select sr.candidate_id from public.source_records sr
 where sr.source_id=(select id from public.data_sources where base_url='https://portal.kenlo.com.br/empreendimento/')
 and sr.external_id like 'kenlo-detail:%' and sr.candidate_id is not null)
and nullif(trim(c.claimed_address),'') is not null
and (length(c.claimed_address)>180 or c.claimed_address !~* '(Rua|Avenida|Av\.|Travessa|Alameda|Praça|Rodovia|Estrada|BR-[0-9]+)');
