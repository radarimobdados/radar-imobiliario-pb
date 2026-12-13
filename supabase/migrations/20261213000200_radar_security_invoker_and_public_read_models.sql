create or replace view public.public_development_catalog
with (security_invoker = true) as
select d.id,d.name,d.development_type,d.property_types,d.construction_stage,d.construction_progress,
       d.sales_status,d.address,d.neighborhood,d.city,d.state_code,d.latitude,d.longitude,
       d.description,d.total_towers,d.total_units,d.estimated_delivery_date,d.actual_delivery_date,
       d.verification_status,d.last_verified_at,dev.trade_name as developer_name,
       dev.website_url as developer_website,dev.sales_phone as developer_phone,
       dev.sales_whatsapp as developer_whatsapp,dev.sales_email as developer_email
from public.developments d
left join public.developers dev on dev.id=d.developer_id
where d.public_listing=true and d.sales_status in ('available','limited')
  and d.verification_status in ('partially_verified','verified');

create or replace view public.development_poi_within_1km
with (security_invoker = true) as
select d.id as development_id, p.id as poi_id, p.name, pc.category, pc.subcategory,
       extensions.ST_Distance(d.location,p.location) as distance_meters,
       p.address,p.phone,p.website_url,p.external_source,p.last_verified_at
from public.developments d
join public.points_of_interest p on d.location is not null and p.location is not null
left join public.poi_categories pc on pc.id=p.category_id
where extensions.ST_DWithin(d.location,p.location,1000);

create or replace function public.set_updated_at()
returns trigger language plpgsql
set search_path = pg_catalog, public
as $$
begin new.updated_at = now(); return new; end;
$$;

create or replace function public.sync_geography_from_coordinates()
returns trigger language plpgsql
set search_path = pg_catalog, public, extensions
as $$
begin
  if new.latitude is not null and new.longitude is not null then
    new.location := extensions.ST_SetSRID(extensions.ST_MakePoint(new.longitude,new.latitude),4326)::extensions.geography;
  end if;
  return new;
end;
$$;

do $$
declare t text;
begin
  foreach t in array array['developers','developments','development_units','points_of_interest','data_sources','collection_schedules'] loop
    execute format('drop trigger if exists %I on public.%I',t||'_updated_at',t);
    execute format('create trigger %I before update on public.%I for each row execute function public.set_updated_at()',t||'_updated_at',t);
  end loop;
end $$;

drop policy if exists public_read_developers_for_catalog on public.developers;
create policy public_read_developers_for_catalog on public.developers for select to anon,authenticated
using (exists(select 1 from public.developments d where d.developer_id=developers.id and d.public_listing and d.verification_status in ('partially_verified','verified')));

drop policy if exists public_read_price_observations on public.price_observations;
create policy public_read_price_observations on public.price_observations for select to anon,authenticated
using (exists(select 1 from public.developments d where d.id=price_observations.development_id and d.public_listing and d.verification_status in ('partially_verified','verified'))
or exists(select 1 from public.development_units u join public.developments d on d.id=u.development_id where u.id=price_observations.unit_id and d.public_listing and d.verification_status in ('partially_verified','verified')));

drop policy if exists public_read_availability_observations on public.availability_observations;
create policy public_read_availability_observations on public.availability_observations for select to anon,authenticated
using (exists(select 1 from public.developments d where d.id=availability_observations.development_id and d.public_listing and d.verification_status in ('partially_verified','verified'))
or exists(select 1 from public.development_units u join public.developments d on d.id=u.development_id where u.id=availability_observations.unit_id and d.public_listing and d.verification_status in ('partially_verified','verified')));

drop policy if exists public_read_public_media on public.media_assets;
create policy public_read_public_media on public.media_assets for select to anon,authenticated
using (
  exists(select 1 from public.developments d where d.id=media_assets.development_id and d.public_listing and d.verification_status in ('partially_verified','verified'))
  or exists(select 1 from public.development_units u join public.developments d on d.id=u.development_id where u.id=media_assets.unit_id and d.public_listing and d.verification_status in ('partially_verified','verified'))
);

grant select on public.developers,public.price_observations,public.availability_observations to anon,authenticated;
