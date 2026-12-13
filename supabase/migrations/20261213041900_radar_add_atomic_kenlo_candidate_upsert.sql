create or replace function public.radar_upsert_kenlo_candidate(
 p_source_id uuid,p_municipality_id uuid,p_listing_id text,p_candidate_name text,p_claimed_stage text,
 p_confidence numeric,p_source_url text,p_payload jsonb,p_payload_hash text
)
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare
 v_candidate_id uuid; v_existing public.discovery_candidates%rowtype; v_dev_id uuid; v_dev_name text;
 v_refs jsonb; v_claims jsonb; v_inserted boolean:=false;
begin
 select * into v_existing from public.discovery_candidates
 where source_id=p_source_id and external_key='kenlo:'||p_listing_id limit 1 for update;
 if not found then
  select * into v_existing from public.discovery_candidates
  where source_id=p_source_id and (candidate_name=p_candidate_name or candidate_name like p_candidate_name||',%')
  order by confidence desc,last_seen_at desc limit 1 for update;
 end if;
 if v_existing.id is not null then
  v_candidate_id:=v_existing.id; v_dev_id:=v_existing.proposed_developer_id; v_dev_name:=v_existing.proposed_developer;
 else
  select proposed_developer_id,proposed_developer into v_dev_id,v_dev_name
  from public.discovery_candidates where proposed_developer_id is not null
   and (candidate_name=p_candidate_name or candidate_name like p_candidate_name||',%')
  order by confidence desc,last_seen_at desc limit 1;
 end if;
 select coalesce(jsonb_agg(distinct x),'[]'::jsonb) into v_refs
 from jsonb_array_elements_text(coalesce(v_existing.raw_claims->'listing_references','[]'::jsonb)||jsonb_build_array(p_listing_id)) as t(x);
 v_claims:=coalesce(v_existing.raw_claims,'{}'::jsonb)||coalesce(p_payload,'{}'::jsonb)||
  jsonb_build_object('listing_references',v_refs,'last_listing_payload',coalesce(p_payload,'{}'::jsonb),'discovery_method','kenlo_paginated_card_parser');
 if v_candidate_id is not null then
  update public.discovery_candidates set candidate_name=p_candidate_name,claimed_stage=coalesce(p_claimed_stage,claimed_stage),
   proposed_developer_id=coalesce(proposed_developer_id,v_dev_id),proposed_developer=coalesce(proposed_developer,v_dev_name),
   confidence=greatest(coalesce(confidence,0),coalesce(p_confidence,0)),raw_claims=v_claims,source_url=p_source_url,last_seen_at=now()
  where id=v_candidate_id;
 else
  insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,proposed_developer_id,claimed_stage,source_url,review_status,confidence,raw_claims,last_seen_at)
  values(p_municipality_id,p_source_id,'kenlo:'||p_listing_id,p_candidate_name,v_dev_name,v_dev_id,p_claimed_stage,p_source_url,'needs_validation',p_confidence,v_claims,now())
  on conflict(source_id,external_key) do update set
   candidate_name=excluded.candidate_name,
   proposed_developer=coalesce(public.discovery_candidates.proposed_developer,excluded.proposed_developer),
   proposed_developer_id=coalesce(public.discovery_candidates.proposed_developer_id,excluded.proposed_developer_id),
   claimed_stage=coalesce(excluded.claimed_stage,public.discovery_candidates.claimed_stage),
   confidence=greatest(coalesce(public.discovery_candidates.confidence,0),coalesce(excluded.confidence,0)),
   raw_claims=coalesce(public.discovery_candidates.raw_claims,'{}'::jsonb)||excluded.raw_claims,
   source_url=excluded.source_url,last_seen_at=now()
  returning id,(xmax=0) into v_candidate_id,v_inserted;
 end if;
 insert into public.source_records(source_id,external_id,entity_type,candidate_id,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at)
 values(p_source_id,'kenlo:'||p_listing_id,'development_candidate',v_candidate_id,p_source_url,
  jsonb_build_object('candidate_name',p_candidate_name)||coalesce(p_payload,'{}'::jsonb),p_payload_hash,now(),now(),now())
 on conflict(source_id,external_id) do update set candidate_id=excluded.candidate_id,source_url=excluded.source_url,payload=excluded.payload,
  payload_hash=excluded.payload_hash,last_seen_at=now(),
  last_changed_at=case when public.source_records.payload_hash is distinct from excluded.payload_hash then now() else public.source_records.last_changed_at end;
 return jsonb_build_object('candidate_id',v_candidate_id,'inserted',v_inserted,'updated',not v_inserted);
end $$;
revoke all on function public.radar_upsert_kenlo_candidate(uuid,uuid,text,text,text,numeric,text,jsonb,text) from public,anon,authenticated;
grant execute on function public.radar_upsert_kenlo_candidate(uuid,uuid,text,text,text,numeric,text,jsonb,text) to service_role;
