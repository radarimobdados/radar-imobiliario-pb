alter table public.market_indicator_observations drop constraint if exists market_indicator_observation_unique;
create unique index if not exists market_indicator_observation_unique_scope_idx
on public.market_indicator_observations (
 indicator_id,coalesce(municipality_id,'00000000-0000-0000-0000-000000000000'::uuid),
 observed_date,coalesce(reference_period,'')
);
create or replace view public.app_public_development_offers with (security_invoker = true) as
select o.id,o.development_id,o.unit_id,o.price,o.price_per_m2,o.down_payment,o.payment_terms,o.promotion,
 o.currency,o.observed_at,o.availability_claim,o.confidence,o.source_url,o.offer_status,o.valid_until,o.payment_conditions
from public.unit_offers o join public.developments d on d.id = o.development_id
where o.observed_at >= now() - interval '30 days' and o.offer_status = 'active'
 and (o.valid_until is null or o.valid_until >= current_date)
 and d.is_published = true and d.is_new_property = true and d.verification_status = 'verified';
create or replace view public.app_offer_freshness with (security_invoker = true) as
select o.id as offer_id,o.development_id,d.name as development_name,d.municipality_id,m.name as municipality_name,
 o.unit_id,o.price,o.price_per_m2,o.down_payment,o.payment_terms,o.currency,o.availability_claim,
 o.confidence,o.source_id,s.name as source_name,o.source_url,o.observed_at,
 floor(extract(epoch from (now() - o.observed_at)) / 86400)::integer as age_days,
 case
  when o.offer_status in ('expired','withdrawn','superseded') or (o.valid_until is not null and o.valid_until < current_date) then 'expired'
  when o.observed_at >= now() - interval '7 days' then 'fresh'
  when o.observed_at >= now() - interval '30 days' then 'recent'
  when o.observed_at >= now() - interval '90 days' then 'stale'
  else 'expired'
 end as freshness_status,
 o.payment_conditions,o.broker_commission_percent,o.discount_amount,o.discount_percent,o.offer_status,o.valid_until
from public.unit_offers o join public.developments d on d.id = o.development_id
left join public.municipalities m on m.id = d.municipality_id
left join public.sources s on s.id = o.source_id
where (select public.is_staff());
