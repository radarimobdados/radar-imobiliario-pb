-- Staff review queue for the Flutter app; source evidence remains traceable.
create index if not exists discovery_candidates_review_queue_idx
  on public.discovery_candidates (review_status, municipality_id, created_at desc);

create or replace view public.app_candidate_review_queue
with (security_invoker = true)
as
select
  c.id,
  c.candidate_type,
  c.external_id,
  c.candidate_name,
  c.review_status,
  c.match_score,
  c.matched_company_id,
  c.matched_development_id,
  c.reviewed_by,
  c.reviewed_at,
  c.review_notes,
  c.created_at,
  m.name as municipality_name,
  m.ibge_code as municipality_ibge_code,
  s.code as source_code,
  s.name as source_name,
  c.candidate_payload->>'source_url' as source_url,
  c.candidate_payload->>'source_type' as source_type,
  c.candidate_payload->>'observed_on' as observed_on,
  c.candidate_payload->>'confidence' as confidence,
  c.candidate_payload->>'claim_status' as claim_status,
  c.candidate_payload->>'neighborhood_hint' as neighborhood_hint,
  c.candidate_payload->>'company_hint' as company_hint,
  c.candidate_payload->'validation_required' as validation_required,
  c.candidate_payload as candidate_payload
from public.discovery_candidates c
left join public.municipalities m on m.id = c.municipality_id
left join public.sources s on s.id = c.source_id;

grant select on public.app_candidate_review_queue to authenticated;
