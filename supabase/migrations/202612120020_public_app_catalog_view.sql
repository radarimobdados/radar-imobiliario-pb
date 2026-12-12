-- Only verified, new properties can be published to the public app.
alter table public.developments
  add constraint developments_publication_requires_verification
  check (is_published = false or verification_status = 'verified');

drop policy if exists developments_public_or_staff_read on public.developments;
create policy developments_public_or_staff_read
on public.developments
for select to anon, authenticated
using (
  (
    is_published = true
    and is_new_property = true
    and verification_status = 'verified'
  )
  or public.is_staff()
);

create or replace view public.app_published_developments
with (security_invoker = true)
as
select
  d.id,
  d.name,
  d.slug,
  d.description,
  d.development_type,
  d.subtype,
  d.sales_status,
  d.construction_status,
  d.municipality_id,
  m.name as municipality_name,
  m.ibge_code as municipality_ibge_code,
  d.neighborhood,
  d.address_text,
  d.postal_code,
  d.latitude,
  d.longitude,
  d.land_area_m2,
  d.built_area_m2,
  d.total_units,
  d.towers_count,
  d.floors_count,
  d.parking_spaces,
  d.bedrooms_min,
  d.bedrooms_max,
  d.bathrooms_min,
  d.bathrooms_max,
  d.private_area_min_m2,
  d.private_area_max_m2,
  d.launch_date,
  d.expected_delivery_date,
  d.actual_delivery_date,
  d.verification_status,
  d.created_at,
  d.updated_at
from public.developments d
join public.municipalities m on m.id = d.municipality_id
where d.is_published = true
  and d.is_new_property = true
  and d.verification_status = 'verified';

grant select on public.app_published_developments to anon, authenticated;
