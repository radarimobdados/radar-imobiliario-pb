alter table public.evidence_records add column if not exists candidate_id uuid references public.discovery_candidates(id) on delete cascade;
alter table public.source_records add column if not exists candidate_id uuid references public.discovery_candidates(id) on delete cascade;
create index if not exists evidence_records_candidate_idx on public.evidence_records(candidate_id,observed_at desc) where candidate_id is not null;
create index if not exists source_records_candidate_idx on public.source_records(candidate_id,last_seen_at desc) where candidate_id is not null;

update public.source_records sr set candidate_id=c.id
from public.discovery_candidates c
where sr.source_id=c.source_id and sr.external_id='candidate:'||c.external_key and sr.candidate_id is null;

insert into public.source_records(source_id,external_id,entity_type,candidate_id,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at)
select c.source_id,'candidate:'||c.external_key,'development_candidate',c.id,c.source_url,
jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'claimed_stage',c.claimed_stage,'claimed_address',c.claimed_address,'review_status',c.review_status,'confidence',c.confidence,'raw_claims',c.raw_claims),
md5(jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'claimed_stage',c.claimed_stage,'claimed_address',c.claimed_address,'raw_claims',c.raw_claims)::text),
c.first_discovered_at,c.last_seen_at,c.last_seen_at
from public.discovery_candidates c
where not exists(select 1 from public.source_records sr where sr.source_id=c.source_id and sr.external_id='candidate:'||c.external_key);

update public.source_records sr set candidate_id=c.id
from public.discovery_candidates c
where sr.source_id=c.source_id and sr.external_id='candidate:'||c.external_key and sr.candidate_id is null;

insert into public.evidence_records(source_id,candidate_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select c.source_id,c.id,'discovery_candidate',
jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'claimed_stage',c.claimed_stage,'claimed_address',c.claimed_address,'review_status',c.review_status,'raw_claims',c.raw_claims),
c.source_url,coalesce(c.confidence,30),c.last_seen_at,true
from public.discovery_candidates c
where not exists(select 1 from public.evidence_records e where e.candidate_id=c.id and e.field_name='discovery_candidate' and e.is_current=true);