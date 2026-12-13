create extension if not exists postgis with schema extensions;
create extension if not exists pg_trgm with schema extensions;

create table if not exists public.municipalities (
  id uuid primary key default gen_random_uuid(),
  ibge_code text unique,
  name text not null,
  state_code char(2) not null default 'PB',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

insert into public.municipalities (ibge_code,name,state_code)
values ('2504009','Campina Grande','PB')
on conflict (ibge_code) do update set name=excluded.name, state_code=excluded.state_code;

create table if not exists public.developers (
  id uuid primary key default gen_random_uuid(),
  legal_name text,
  trade_name text not null,
  cnpj text,
  website_url text,
  sales_phone text,
  sales_whatsapp text,
  sales_email text,
  address text,
  notes text,
  identity_key text unique,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.developments (
  id uuid primary key default gen_random_uuid(),
  municipality_id uuid not null references public.municipalities(id),
  developer_id uuid references public.developers(id),
  name text not null,
  normalized_name text,
  development_type text not null default 'residential',
  property_types text[] not null default array['apartment']::text[],
  sales_status text not null default 'unknown'
    check (sales_status in ('available','limited','sold_out','suspended','unknown')),
  construction_stage text not null default 'unknown'
    check (construction_stage in ('land','pre_launch','launch','off_plan','under_construction','advanced_construction','completed','unknown')),
  construction_progress numeric(5,2) check (construction_progress between 0 and 100),
  address text,
  neighborhood text,
  city text not null default 'Campina Grande',
  state_code char(2) not null default 'PB',
  postal_code text,
  latitude double precision,
  longitude double precision,
  location extensions.geography(Point,4326),
  description text,
  total_towers integer,
  total_units integer,
  floors_per_tower integer,
  estimated_delivery_date date,
  actual_delivery_date date,
  launch_date date,
  registry_number text,
  incorporation_number text,
  rrt_art_reference text,
  public_listing boolean not null default false,
  verification_status text not null default 'unverified'
    check (verification_status in ('unverified','candidate','partially_verified','verified','rejected')),
  last_verified_at timestamptz,
  primary_source_id uuid,
  source_confidence numeric(5,2) check (source_confidence between 0 and 100),
  canonical_key text unique,
  extra_attributes jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check ((latitude is null and longitude is null) or (latitude between -90 and 90 and longitude between -180 and 180))
);

create index if not exists developments_municipality_idx on public.developments(municipality_id);
create index if not exists developments_status_stage_idx on public.developments(sales_status,construction_stage);
create index if not exists developments_location_gix on public.developments using gist(location);
create index if not exists developments_name_trgm_idx on public.developments using gin(normalized_name extensions.gin_trgm_ops);

create table if not exists public.development_units (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  unit_code text,
  tower text,
  floor_number integer,
  unit_type text,
  bedrooms smallint,
  suites smallint,
  bathrooms smallint,
  parking_spaces smallint,
  private_area_m2 numeric(12,2),
  total_area_m2 numeric(12,2),
  balcony_area_m2 numeric(12,2),
  garden_area_m2 numeric(12,2),
  sale_status text not null default 'unknown'
    check (sale_status in ('available','reserved','sold','blocked','unknown')),
  asking_price numeric(14,2),
  condominium_fee numeric(12,2),
  iptu_annual numeric(12,2),
  price_currency char(3) not null default 'BRL',
  floor_plan_code text,
  attributes jsonb not null default '{}'::jsonb,
  source_updated_at timestamptz,
  last_verified_at timestamptz,
  identity_key text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(development_id, identity_key)
);
create index if not exists development_units_development_idx on public.development_units(development_id);
create index if not exists development_units_status_price_idx on public.development_units(sale_status,asking_price);

create table if not exists public.amenity_catalog (
  id uuid primary key default gen_random_uuid(),
  category text not null,
  name text not null,
  normalized_name text not null unique,
  created_at timestamptz not null default now()
);

insert into public.amenity_catalog(category,name,normalized_name) values
('leisure','Piscina','piscina'),('fitness','Academia','academia'),
('events','Salão de festas','salao_festas'),('sports','Quadra esportiva','quadra'),
('leisure','Playground','playground'),('leisure','Brinquedoteca','brinquedoteca'),
('leisure','Espaço gourmet','espaco_gourmet'),('leisure','Churrasqueira','churrasqueira'),
('wellness','Spa','spa'),('wellness','Sauna','sauna'),('security','Portaria 24h','portaria_24h'),
('security','Portaria eletrônica','portaria_eletronica'),('mobility','Bicicletário','bicicletario'),
('mobility','Elevador','elevador'),('mobility','Vagas para visitantes','vagas_visitantes'),
('convenience','Coworking','coworking'),('convenience','Pet place','pet_place')
on conflict (normalized_name) do nothing;

create table if not exists public.development_amenities (
  development_id uuid not null references public.developments(id) on delete cascade,
  amenity_id uuid not null references public.amenity_catalog(id),
  status text not null default 'unknown' check (status in ('included','optional','planned','not_included','unknown')),
  details text,
  source_evidence_id uuid,
  primary key(development_id,amenity_id)
);

create table if not exists public.poi_categories (
  id uuid primary key default gen_random_uuid(),
  category text not null,
  subcategory text,
  name text not null,
  unique(category,subcategory,name)
);
insert into public.poi_categories(category,subcategory,name) values
('education','school','Escolas'),('education','university','Faculdades e universidades'),
('health','hospital','Hospitais'),('health','clinic','Clínicas'),('health','pharmacy','Farmácias'),
('food','supermarket','Supermercados'),('food','grocery','Mercados e mercearias'),
('fitness','gym','Academias'),('sports','sports_centre','Centros esportivos'),
('transport','bus_station','Terminais e pontos de ônibus'),('transport','fuel','Postos de combustível'),
('shopping','mall','Shoppings'),('shopping','convenience','Comércio e serviços'),
('leisure','park','Parques e praças'),('leisure','restaurant','Restaurantes'),
('finance','bank','Bancos'),('safety','police','Delegacias'),('religion','place_of_worship','Templos religiosos')
on conflict do nothing;

create table if not exists public.points_of_interest (
  id uuid primary key default gen_random_uuid(),
  municipality_id uuid references public.municipalities(id),
  category_id uuid references public.poi_categories(id),
  name text not null,
  address text,
  latitude double precision not null,
  longitude double precision not null,
  location extensions.geography(Point,4326),
  phone text,
  website_url text,
  opening_hours jsonb,
  external_source text not null,
  external_id text,
  attributes jsonb not null default '{}'::jsonb,
  last_verified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(external_source,external_id)
);
create index if not exists poi_location_gix on public.points_of_interest using gist(location);
create index if not exists poi_category_idx on public.points_of_interest(category_id);

create table if not exists public.media_assets (
  id uuid primary key default gen_random_uuid(),
  development_id uuid references public.developments(id) on delete cascade,
  unit_id uuid references public.development_units(id) on delete cascade,
  media_type text not null check (media_type in ('photo','floor_plan','render','video','document','construction_progress','other')),
  title text,
  description text,
  source_url text not null,
  storage_path text,
  is_primary boolean not null default false,
  captured_at timestamptz,
  source_id uuid,
  content_hash text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  check (development_id is not null or unit_id is not null),
  unique(source_url)
);

create table if not exists public.data_sources (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  source_type text not null,
  base_url text,
  access_method text not null default 'public_web',
  terms_url text,
  coverage_notes text,
  enabled boolean not null default true,
  collection_frequency text not null default 'weekly',
  reliability_score numeric(5,2),
  last_success_at timestamptz,
  last_attempt_at timestamptz,
  configuration jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.collection_runs (
  id uuid primary key default gen_random_uuid(),
  source_id uuid references public.data_sources(id),
  started_at timestamptz not null default now(),
  finished_at timestamptz,
  status text not null default 'running' check (status in ('running','success','partial','failed','skipped')),
  records_seen integer not null default 0,
  records_inserted integer not null default 0,
  records_updated integer not null default 0,
  records_unchanged integer not null default 0,
  records_rejected integer not null default 0,
  error_summary text,
  metrics jsonb not null default '{}'::jsonb
);

create table if not exists public.source_records (
  id uuid primary key default gen_random_uuid(),
  source_id uuid not null references public.data_sources(id),
  external_id text not null,
  entity_type text not null,
  canonical_development_id uuid references public.developments(id),
  canonical_unit_id uuid references public.development_units(id),
  source_url text,
  payload jsonb not null,
  payload_hash text not null,
  first_seen_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  last_changed_at timestamptz not null default now(),
  collection_run_id uuid references public.collection_runs(id),
  unique(source_id,external_id)
);
create index if not exists source_records_payload_gin on public.source_records using gin(payload);

create table if not exists public.evidence_records (
  id uuid primary key default gen_random_uuid(),
  source_id uuid not null references public.data_sources(id),
  development_id uuid references public.developments(id) on delete cascade,
  unit_id uuid references public.development_units(id) on delete cascade,
  field_name text not null,
  field_value jsonb not null,
  source_url text,
  observed_at timestamptz not null default now(),
  confidence numeric(5,2) check (confidence between 0 and 100),
  collection_run_id uuid references public.collection_runs(id),
  is_current boolean not null default true
);
create index if not exists evidence_development_field_idx on public.evidence_records(development_id,field_name,is_current);

create table if not exists public.price_observations (
  id uuid primary key default gen_random_uuid(),
  development_id uuid references public.developments(id) on delete cascade,
  unit_id uuid references public.development_units(id) on delete cascade,
  price_type text not null check (price_type in ('asking','advertised_from','transaction','condominium_fee','iptu')),
  amount numeric(14,2) not null,
  currency char(3) not null default 'BRL',
  observed_at timestamptz not null default now(),
  source_id uuid references public.data_sources(id),
  source_url text,
  confidence numeric(5,2),
  collection_run_id uuid references public.collection_runs(id),
  check (development_id is not null or unit_id is not null)
);
create index if not exists price_observations_recent_idx on public.price_observations(development_id,observed_at desc);

create table if not exists public.availability_observations (
  id uuid primary key default gen_random_uuid(),
  development_id uuid references public.developments(id) on delete cascade,
  unit_id uuid references public.development_units(id) on delete cascade,
  availability text not null check (availability in ('available','reserved','sold','blocked','unknown')),
  observed_at timestamptz not null default now(),
  source_id uuid references public.data_sources(id),
  source_url text,
  confidence numeric(5,2),
  collection_run_id uuid references public.collection_runs(id),
  check (development_id is not null or unit_id is not null)
);

create table if not exists public.collection_schedules (
  id uuid primary key default gen_random_uuid(),
  name text not null unique,
  cron_expression text not null default '0 6 * * 1',
  timezone text not null default 'America/Fortaleza',
  enabled boolean not null default true,
  last_started_at timestamptz,
  last_finished_at timestamptz,
  last_status text,
  config jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
insert into public.collection_schedules(name,cron_expression,timezone)
values ('weekly_campina_grande_refresh','0 6 * * 1','America/Fortaleza')
on conflict(name) do update set cron_expression=excluded.cron_expression, timezone=excluded.timezone;

create or replace function public.set_updated_at()
returns trigger language plpgsql as $$
begin new.updated_at = now(); return new; end;
$$;

create or replace function public.sync_geography_from_coordinates()
returns trigger language plpgsql as $$
begin
  if new.latitude is not null and new.longitude is not null then
    new.location := extensions.ST_SetSRID(extensions.ST_MakePoint(new.longitude,new.latitude),4326)::extensions.geography;
  end if;
  return new;
end;
$$;

drop trigger if exists developments_geography_sync on public.developments;
create trigger developments_geography_sync before insert or update of latitude,longitude on public.developments
for each row execute function public.sync_geography_from_coordinates();
drop trigger if exists poi_geography_sync on public.points_of_interest;
create trigger poi_geography_sync before insert or update of latitude,longitude on public.points_of_interest
for each row execute function public.sync_geography_from_coordinates();

create or replace view public.development_poi_within_1km as
select d.id as development_id, p.id as poi_id, p.name, pc.category, pc.subcategory,
       extensions.ST_Distance(d.location,p.location) as distance_meters,
       p.address,p.phone,p.website_url,p.external_source,p.last_verified_at
from public.developments d
join public.points_of_interest p on d.location is not null and p.location is not null
left join public.poi_categories pc on pc.id=p.category_id
where extensions.ST_DWithin(d.location,p.location,1000);

create or replace view public.public_development_catalog as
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

alter table public.municipalities enable row level security;
alter table public.developers enable row level security;
alter table public.developments enable row level security;
alter table public.development_units enable row level security;
alter table public.amenity_catalog enable row level security;
alter table public.development_amenities enable row level security;
alter table public.poi_categories enable row level security;
alter table public.points_of_interest enable row level security;
alter table public.media_assets enable row level security;
alter table public.data_sources enable row level security;
alter table public.collection_runs enable row level security;
alter table public.source_records enable row level security;
alter table public.evidence_records enable row level security;
alter table public.price_observations enable row level security;
alter table public.availability_observations enable row level security;
alter table public.collection_schedules enable row level security;

drop policy if exists public_read_municipalities on public.municipalities;
create policy public_read_municipalities on public.municipalities for select to anon,authenticated using (is_active);
drop policy if exists public_read_amenity_catalog on public.amenity_catalog;
create policy public_read_amenity_catalog on public.amenity_catalog for select to anon,authenticated using (true);
drop policy if exists public_read_poi_categories on public.poi_categories;
create policy public_read_poi_categories on public.poi_categories for select to anon,authenticated using (true);
drop policy if exists public_read_published_developments on public.developments;
create policy public_read_published_developments on public.developments for select to anon,authenticated using (public_listing and sales_status in ('available','limited') and verification_status in ('partially_verified','verified'));
drop policy if exists public_read_development_units on public.development_units;
create policy public_read_development_units on public.development_units for select to anon,authenticated using (exists(select 1 from public.developments d where d.id=development_id and d.public_listing and d.sales_status in ('available','limited') and d.verification_status in ('partially_verified','verified')));
drop policy if exists public_read_development_amenities on public.development_amenities;
create policy public_read_development_amenities on public.development_amenities for select to anon,authenticated using (exists(select 1 from public.developments d where d.id=development_id and d.public_listing and d.verification_status in ('partially_verified','verified')));
drop policy if exists public_read_pois on public.points_of_interest;
create policy public_read_pois on public.points_of_interest for select to anon,authenticated using (true);
drop policy if exists public_read_public_media on public.media_assets;
create policy public_read_public_media on public.media_assets for select to anon,authenticated using (exists(select 1 from public.developments d where d.id=development_id and d.public_listing and d.verification_status in ('partially_verified','verified')));

grant select on public.municipalities,public.amenity_catalog,public.poi_categories,public.public_development_catalog,public.development_poi_within_1km,public.developments,public.development_units,public.development_amenities,public.points_of_interest,public.media_assets to anon,authenticated;
grant select on public.developers to authenticated;
grant all on public.developers,public.developments,public.development_units,public.development_amenities,public.points_of_interest,public.media_assets,public.data_sources,public.collection_runs,public.source_records,public.evidence_records,public.price_observations,public.availability_observations,public.collection_schedules to service_role;

comment on table public.developments is 'Canonical new-build developments for sale; one row per real-world project.';
comment on table public.development_units is 'Individual saleable units; idempotent identity_key within each development.';
comment on table public.source_records is 'Latest normalized raw source record, unique by source and external ID.';
comment on table public.evidence_records is 'Field-level evidence trail for every important claim.';
comment on table public.collection_schedules is 'Desired weekly schedule; actual pg_cron invocation is installed with the collector deployment.';
