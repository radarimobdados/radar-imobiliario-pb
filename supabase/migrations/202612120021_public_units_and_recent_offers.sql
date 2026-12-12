-- Public app inventory: only new units and recently observed offers for verified published developments.
grant select on table public.units, public.unit_offers to anon;

drop policy if exists units_public_published_new_read on public.units;
create policy units_public_published_new_read
on public.units
for select to anon, authenticated
using (
  is_new = true
  and exists (
    select 1 from public.developments d
    where d.id = units.development_id
      and d.is_published = true
      and d.is_new_property = true
      and d.verification_status = 'verified'
  )
);

drop policy if exists unit_offers_public_recent_read on public.unit_offers;
create policy unit_offers_public_recent_read
on public.unit_offers
for select to anon, authenticated
using (
  observed_at >= now() - interval '30 days'
  and exists (
    select 1 from public.developments d
    where d.id = unit_offers.development_id
      and d.is_published = true
      and d.is_new_property = true
      and d.verification_status = 'verified'
  )
);

create or replace view public.app_public_development_units
with (security_invoker = true)
as
select
  u.id,
  u.development_id,
  u.external_code,
  u.tower,
  u.floor_label,
  u.unit_number,
  u.unit_type,
  u.private_area_m2,
  u.bedrooms,
  u.suites,
  u.bathrooms,
  u.parking_spaces,
  u.availability_status,
  u.updated_at
from public.units u
join public.developments d on d.id = u.development_id
where u.is_new = true
  and d.is_published = true
  and d.is_new_property = true
  and d.verification_status = 'verified';

create or replace view public.app_public_development_offers
with (security_invoker = true)
as
select
  o.id,
  o.development_id,
  o.unit_id,
  o.price,
  o.price_per_m2,
  o.down_payment,
  o.payment_terms,
  o.promotion,
  o.currency,
  o.observed_at,
  o.availability_claim,
  o.confidence,
  o.source_url
from public.unit_offers o
join public.developments d on d.id = o.development_id
where o.observed_at >= now() - interval '30 days'
  and d.is_published = true
  and d.is_new_property = true
  and d.verification_status = 'verified';

grant select on public.app_public_development_units to anon, authenticated;
grant select on public.app_public_development_offers to anon, authenticated;
