-- Read models for the Radar Imobiliário PB application.
-- Views preserve source provenance and rely on caller RLS (security_invoker).
create or replace view public.app_radar_market_indicators
with (security_invoker=true, security_barrier=true) as
select
  o.id as observation_id,
  i.code as indicator_code,
  i.name as indicator_name,
  i.category,
  i.unit,
  i.provider,
  m.id as municipality_id,
  m.ibge_code,
  m.name as municipality_name,
  o.observed_date,
  o.reference_period,
  o.value,
  o.confidence,
  o.source_url,
  s.name as source_name,
  o.metadata,
  o.captured_at
from public.market_indicator_observations o
join public.market_indicators i on i.id=o.indicator_id
left join public.municipalities m on m.id=o.municipality_id
left join public.sources s on s.id=o.source_id
where i.is_active=true;

create or replace view public.app_radar_city_summary
with (security_invoker=true, security_barrier=true) as
select
  m.id as municipality_id,
  m.ibge_code,
  m.name as municipality_name,
  coalesce(c.candidate_count,0) as candidate_count,
  coalesce(c.pending_review_count,0) as pending_review_count,
  coalesce(d.development_count,0) as development_count,
  coalesce(d.verified_development_count,0) as verified_development_count,
  coalesce(u.unit_count,0) as unit_count,
  coalesce(o.offer_count,0) as offer_count
from public.municipalities m
left join (
  select municipality_id,count(*) as candidate_count,
         count(*) filter (where review_status='needs_review') as pending_review_count
  from public.discovery_candidates group by municipality_id
) c on c.municipality_id=m.id
left join (
  select municipality_id,count(*) as development_count,
         count(*) filter (where verification_status='verified') as verified_development_count
  from public.developments group by municipality_id
) d on d.municipality_id=m.id
left join (
  select d.municipality_id,count(u.id) as unit_count
  from public.developments d left join public.units u on u.development_id=d.id
  group by d.municipality_id
) u on u.municipality_id=m.id
left join (
  select d.municipality_id,count(o.id) as offer_count
  from public.developments d left join public.unit_offers o on o.development_id=d.id
  group by d.municipality_id
) o on o.municipality_id=m.id
where m.is_active=true;
