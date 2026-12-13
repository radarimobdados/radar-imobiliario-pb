create or replace view public.app_dashboard_overview
with (security_invoker = true)
as
select
  (select count(*)::bigint from public.companies) as companies_total,
  (select count(*)::bigint from public.companies where company_status in ('ATIVA','active','2','02')) as companies_active,
  (select count(*)::bigint from public.developments) as developments_total,
  (select count(*)::bigint from public.developments where verification_status = 'verified') as developments_verified,
  (select count(*)::bigint from public.developments where is_published = true and is_new_property = true and verification_status = 'verified') as developments_published,
  (select count(*)::bigint from public.developments where verification_status in ('unverified','partially_verified','disputed')) as developments_pending_verification,
  (select count(*)::bigint from public.discovery_candidates where review_status = 'needs_review') as candidates_pending_review,
  (select count(*)::bigint from public.discovery_candidates) as candidates_total,
  (select count(*)::bigint from public.units) as units_total,
  (select count(*)::bigint from public.units where is_new = true and availability_status = 'available') as units_claimed_available,
  (select count(*)::bigint from public.unit_offers) as offers_total,
  (select count(*)::bigint from public.unit_offers where observed_at >= now() - interval '30 days') as offers_observed_last_30d,
  (select count(*)::bigint from public.unit_offers where observed_at < now() - interval '30 days') as offers_stale,
  (select count(*)::bigint from public.evidence) as evidence_total,
  (select count(*)::bigint from public.development_documents) as documents_total,
  (select count(*)::bigint from public.collection_runs) as collection_runs_total,
  (select count(*)::bigint from public.collection_runs where status = 'failed') as collection_runs_failed,
  (select count(*)::bigint from public.lead_inquiries where status not in ('won','lost','spam')) as open_leads,
  (select count(*)::bigint from public.property_visit_requests where status in ('requested','confirmed','rescheduled')) as active_visit_requests,
  now() as calculated_at
where (select public.is_staff());

create or replace view public.app_municipality_market_summary
with (security_invoker = true)
as
select m.id as municipality_id,m.ibge_code as municipality_ibge_code,m.name as municipality_name,
  count(distinct c.id) as companies_total,count(distinct dc.id) as candidates_total,
  count(distinct dc.id) filter (where dc.review_status = 'needs_review') as candidates_pending_review,
  count(distinct d.id) as developments_total,
  count(distinct d.id) filter (where d.verification_status = 'verified') as developments_verified,
  count(distinct d.id) filter (where d.is_published = true and d.is_new_property = true and d.verification_status = 'verified') as developments_published,
  count(distinct u.id) as units_total,
  count(distinct u.id) filter (where u.is_new = true and u.availability_status = 'available') as units_claimed_available,
  count(distinct o.id) filter (where o.observed_at >= now() - interval '30 days') as offers_last_30d,
  max(o.observed_at) as latest_offer_observed_at
from public.municipalities m
left join public.companies c on c.municipality_id = m.id
left join public.discovery_candidates dc on dc.municipality_id = m.id
left join public.developments d on d.municipality_id = m.id
left join public.units u on u.development_id = d.id
left join public.unit_offers o on o.development_id = d.id
where m.is_active = true and (select public.is_staff())
group by m.id,m.ibge_code,m.name;

create or replace view public.app_source_monitoring
with (security_invoker = true)
as
select s.id as source_id,s.code as source_code,s.name as source_name,s.category,s.base_url,
  s.permission_status,s.reliability_level,s.is_active as source_active,
  count(distinct se.id) as endpoints_total,
  count(distinct se.id) filter (where se.is_enabled = true) as endpoints_enabled,
  count(distinct cr.id) as connectors_total,
  count(distinct cr.id) filter (where cr.status = 'ready') as connectors_ready,
  count(distinct cr.id) filter (where cr.status = 'planned') as connectors_planned,
  count(distinct cr.id) filter (where cr.status = 'authorization_required') as connectors_authorization_required,
  latest_run.status as latest_run_status,latest_run.started_at as latest_run_started_at,
  latest_run.finished_at as latest_run_finished_at,latest_run.records_seen as latest_run_records_seen,
  latest_run.error_message as latest_run_error
from public.sources s
left join public.source_endpoints se on se.source_id = s.id
left join public.connector_registry cr on cr.source_id = s.id
left join lateral (select r.status,r.started_at,r.finished_at,r.records_seen,r.error_message
  from public.collection_runs r where r.source_id = s.id order by r.started_at desc limit 1) latest_run on true
where (select public.is_staff())
group by s.id,s.code,s.name,s.category,s.base_url,s.permission_status,s.reliability_level,s.is_active,
  latest_run.status,latest_run.started_at,latest_run.finished_at,latest_run.records_seen,latest_run.error_message;

create or replace view public.app_offer_freshness
with (security_invoker = true)
as
select o.id as offer_id,o.development_id,d.name as development_name,d.municipality_id,m.name as municipality_name,
  o.unit_id,o.price,o.price_per_m2,o.down_payment,o.payment_terms,o.currency,o.availability_claim,o.confidence,
  o.source_id,s.name as source_name,o.source_url,o.observed_at,
  floor(extract(epoch from (now() - o.observed_at)) / 86400)::integer as age_days,
  case when o.observed_at >= now() - interval '7 days' then 'fresh'
       when o.observed_at >= now() - interval '30 days' then 'recent'
       when o.observed_at >= now() - interval '90 days' then 'stale'
       else 'expired' end as freshness_status
from public.unit_offers o join public.developments d on d.id = o.development_id
left join public.municipalities m on m.id = d.municipality_id
left join public.sources s on s.id = o.source_id
where (select public.is_staff());

create or replace view public.app_market_price_benchmarks
with (security_invoker = true)
as
select d.municipality_id,m.name as municipality_name,d.development_type,
  count(*) as offer_observations,count(distinct o.development_id) as developments_with_offers,
  round(avg(o.price)::numeric,2) as average_total_price,
  round(percentile_cont(0.5) within group (order by o.price)::numeric,2) as median_total_price,
  round(avg(o.price_per_m2)::numeric,2) as average_price_per_m2,
  round(percentile_cont(0.5) within group (order by o.price_per_m2)::numeric,2) as median_price_per_m2,
  min(o.price) as minimum_total_price,max(o.price) as maximum_total_price,
  max(o.observed_at) as latest_observation_at,
  count(*) filter (where o.observed_at >= now() - interval '30 days') as observations_last_30d
from public.unit_offers o join public.developments d on d.id = o.development_id
join public.municipalities m on m.id = d.municipality_id
where d.is_new_property = true and o.price > 0 and o.observed_at >= now() - interval '90 days'
  and (select public.is_staff())
group by d.municipality_id,m.name,d.development_type;

create or replace view public.app_lead_pipeline_summary
with (security_invoker = true)
as
select status,count(*) as leads_total,
  count(*) filter (where created_at >= now() - interval '7 days') as leads_last_7d,
  count(*) filter (where created_at >= now() - interval '30 days') as leads_last_30d,
  count(*) filter (where assigned_to is null and status not in ('won','lost','spam')) as leads_unassigned,
  min(created_at) as oldest_lead_at,max(created_at) as latest_lead_at
from public.lead_inquiries
where (select public.is_staff())
group by status;

create or replace view public.app_development_data_quality
with (security_invoker = true)
as
select d.id as development_id,d.name as development_name,d.municipality_id,m.name as municipality_name,
  d.verification_status,d.is_published,d.is_new_property,d.sales_status,d.construction_status,d.updated_at,
  array_remove(array[
    case when d.municipality_id is null then 'missing_municipality' end,
    case when nullif(trim(d.name),'') is null then 'missing_name' end,
    case when nullif(trim(d.address_text),'') is null and (d.latitude is null or d.longitude is null) then 'missing_location' end,
    case when not exists (select 1 from public.development_companies dc where dc.development_id = d.id) then 'missing_responsible_company' end,
    case when not exists (select 1 from public.development_sources ds where ds.development_id = d.id) then 'missing_source_link' end,
    case when not exists (select 1 from public.evidence e where e.development_id = d.id and e.verification_status = 'verified') then 'missing_verified_evidence' end,
    case when d.is_new_property is distinct from true then 'new_property_not_confirmed' end,
    case when d.is_published = true and d.verification_status <> 'verified' then 'published_without_verification' end
  ]::text[],null) as quality_flags
from public.developments d left join public.municipalities m on m.id = d.municipality_id
where (select public.is_staff());

grant select on public.app_dashboard_overview,public.app_municipality_market_summary,
  public.app_source_monitoring,public.app_offer_freshness,public.app_market_price_benchmarks,
  public.app_lead_pipeline_summary,public.app_development_data_quality to authenticated;
