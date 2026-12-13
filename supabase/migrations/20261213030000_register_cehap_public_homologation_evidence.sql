-- Register source-backed evidence for eight CEHAP public-selection candidates.
-- This does NOT create developments, units, or public-market offers.
with src as (
  select s.id source_id, e.id endpoint_id
  from public.sources s
  left join public.source_endpoints e on e.source_id=s.id and e.code='homologacoes_chamamento_001_2026'
  where s.code='CEHAP_PB_HABITACAO'
), run as (
  insert into public.collection_runs(source_id,endpoint_id,trigger_type,status,started_at,finished_at,records_seen,records_new,records_changed,records_rejected,metadata)
  select source_id,endpoint_id,'manual','success',now(),now(),8,8,0,0,
         jsonb_build_object('ingestion_kind','one_time_public_document_evidence_registration','source_document','https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf','scope','CEHAP public selection only; not general public market inventory')
  from src returning id,source_id,endpoint_id
), inserted_raw as (
  insert into public.raw_records(source_id,endpoint_id,collection_run_id,external_id,record_type,source_url,payload,payload_hash,processing_status,processed_at)
  select r.source_id,r.endpoint_id,r.id,c.id::text,'cehap_homologated_housing_candidate',
         c.candidate_payload->>'source_url',
         jsonb_build_object('candidate_id',c.id,'candidate_name',c.candidate_name,'candidate_payload',c.candidate_payload,'matched_company_id',c.matched_company_id),
         md5(c.id::text || coalesce(c.candidate_payload::text,'')),'processed',now()
  from public.discovery_candidates c cross join run r
  where c.source_id=r.source_id and c.matched_company_id is not null
    and c.candidate_payload->>'source_type'='official_housing_document'
    and c.candidate_payload->>'availability_scope'='units_offered_to_CEHAP_in_public_selection_not_current_general_market_inventory'
    and not exists (select 1 from public.raw_records rr where rr.external_id=c.id::text and rr.record_type='cehap_homologated_housing_candidate')
  returning id,source_id,collection_run_id,payload,source_url
)
insert into public.evidence(company_id,source_id,raw_record_id,evidence_type,title,issuer,source_url,verification_status,metadata)
select (ir.payload->>'matched_company_id')::uuid,ir.source_id,ir.id,
       'official_public_selection_homologation',
       (ir.payload->'candidate_payload'->>'responsible_party_hint') || ' — ' || (ir.payload->'candidate_payload'->>'process'),
       'CEHAP-PB',ir.source_url,'unverified',
       jsonb_build_object('candidate_id',ir.payload->>'candidate_id','development_name',ir.payload->>'candidate_name',
         'reported_units',ir.payload->'candidate_payload'->'total_units_reported',
         'address_hint',ir.payload->'candidate_payload'->>'address_hint',
         'cnpj_hint',ir.payload->'candidate_payload'->>'responsible_party_cnpj_hint',
         'administrative_process',ir.payload->'candidate_payload'->>'administrative_process',
         'availability_scope','units_offered_to_CEHAP_in_public_selection_not_current_general_market_inventory',
         'verification_required',jsonb_build_array('current_company_registration','current_development_status','incorporation_registration','licenses','general_market_availability'))
from inserted_raw ir
where not exists (select 1 from public.evidence ev where ev.company_id=(ir.payload->>'matched_company_id')::uuid and ev.source_url=ir.source_url and ev.evidence_type='official_public_selection_homologation');
