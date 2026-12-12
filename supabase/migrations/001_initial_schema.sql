-- RADAR IMOBILIÁRIO PB
-- Schema inicial completo. Execute uma única vez em um projeto Supabase novo.
create extension if not exists pgcrypto;

-- MUNICÍPIOS
create table if not exists public.municipalities (
  id uuid primary key default gen_random_uuid(),
  ibge_code text not null unique,
  name text not null,
  state_code text not null default 'PB',
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

insert into public.municipalities (ibge_code, name) values
 ('2507507','João Pessoa'),
 ('2504009','Campina Grande'),
 ('2513703','Santa Rita'),
 ('2510808','Patos'),
 ('2501807','Bayeux')
on conflict (ibge_code) do update set name = excluded.name;

-- PERFIS E PERMISSÕES
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text,
  email text,
  phone text,
  avatar_url text,
  role text not null default 'client'
    check (role in ('owner','admin','commercial_manager','broker','analyst','client')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.current_user_role()
returns text language sql stable security definer set search_path = public
as $$
  select role from public.profiles
  where id = auth.uid() and is_active = true limit 1;
$$;

create or replace function public.is_staff()
returns boolean language sql stable security definer set search_path = public
as $$
  select coalesce(public.current_user_role() in
    ('owner','admin','commercial_manager','broker','analyst'), false);
$$;

create or replace function public.is_admin()
returns boolean language sql stable security definer set search_path = public
as $$
  select coalesce(public.current_user_role() in ('owner','admin'), false);
$$;

create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path = public
as $$
begin
  insert into public.profiles (id, full_name, email, role)
  values (new.id, coalesce(new.raw_user_meta_data->>'full_name',''), new.email, 'client')
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

-- FONTES E COLETA
create table if not exists public.sources (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  category text not null,
  base_url text,
  access_method text,
  terms_url text,
  permission_status text not null default 'to_review'
    check (permission_status in ('to_review','public_allowed','contract_required','restricted','unavailable')),
  reliability_level smallint check (reliability_level between 1 and 5),
  default_frequency text,
  is_active boolean not null default true,
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.source_endpoints (
  id uuid primary key default gen_random_uuid(),
  source_id uuid not null references public.sources(id) on delete cascade,
  code text not null,
  endpoint_url text,
  method text not null default 'GET',
  format text,
  schedule_cron text,
  is_enabled boolean not null default false,
  access_notes text,
  last_checked_at timestamptz,
  created_at timestamptz not null default now(),
  unique(source_id, code)
);

create table if not exists public.collection_runs (
  id uuid primary key default gen_random_uuid(),
  source_id uuid references public.sources(id) on delete set null,
  endpoint_id uuid references public.source_endpoints(id) on delete set null,
  trigger_type text not null default 'manual',
  status text not null default 'queued'
    check (status in ('queued','running','success','partial','failed','cancelled')),
  started_at timestamptz,
  finished_at timestamptz,
  records_seen integer not null default 0,
  records_new integer not null default 0,
  records_changed integer not null default 0,
  records_rejected integer not null default 0,
  error_message text,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.raw_records (
  id uuid primary key default gen_random_uuid(),
  source_id uuid references public.sources(id) on delete set null,
  endpoint_id uuid references public.source_endpoints(id) on delete set null,
  collection_run_id uuid references public.collection_runs(id) on delete set null,
  external_id text,
  record_type text,
  source_url text,
  payload jsonb not null,
  payload_hash text,
  captured_at timestamptz not null default now(),
  processed_at timestamptz,
  processing_status text not null default 'pending'
    check (processing_status in ('pending','processed','rejected','error')),
  processing_error text
);

create index if not exists raw_records_source_time_idx on public.raw_records(source_id, captured_at desc);
create index if not exists raw_records_hash_idx on public.raw_records(payload_hash);

-- EMPRESAS
create table if not exists public.companies (
  id uuid primary key default gen_random_uuid(),
  cnpj text unique,
  legal_name text not null,
  trade_name text,
  company_status text,
  primary_cnae text,
  secondary_cnaes jsonb not null default '[]'::jsonb,
  address jsonb not null default '{}'::jsonb,
  municipality_id uuid references public.municipalities(id),
  phone text,
  email text,
  website text,
  creci_registration text,
  company_roles text[] not null default '{}',
  notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists companies_name_idx on public.companies using gin (to_tsvector('portuguese', coalesce(legal_name,'') || ' ' || coalesce(trade_name,'')));
create index if not exists companies_municipality_idx on public.companies(municipality_id);

create table if not exists public.company_source_records (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  raw_record_id uuid references public.raw_records(id) on delete set null,
  source_id uuid references public.sources(id) on delete set null,
  observed_at timestamptz not null default now(),
  source_url text,
  evidence_note text
);

-- EMPREENDIMENTOS
create table if not exists public.developments (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique,
  description text,
  development_type text not null
    check (development_type in ('residential','commercial','land','subdivision','mixed_use','other')),
  subtype text,
  sales_status text not null default 'under_review'
    check (sales_status in ('pre_launch','launch','under_construction','ready_new_stock','sold_out','suspended','under_review')),
  construction_status text not null default 'unknown'
    check (construction_status in ('not_started','foundation','structure','finishing','completed','unknown')),
  municipality_id uuid not null references public.municipalities(id),
  neighborhood text,
  address_text text,
  postal_code text,
  latitude double precision,
  longitude double precision,
  land_area_m2 numeric(14,2),
  built_area_m2 numeric(14,2),
  total_units integer,
  towers_count integer,
  floors_count integer,
  parking_spaces integer,
  bedrooms_min integer,
  bedrooms_max integer,
  bathrooms_min integer,
  bathrooms_max integer,
  private_area_min_m2 numeric(12,2),
  private_area_max_m2 numeric(12,2),
  launch_date date,
  expected_delivery_date date,
  actual_delivery_date date,
  incorporation_registration text,
  building_permit text,
  habite_se text,
  is_new_property boolean not null default true,
  is_published boolean not null default false,
  verification_status text not null default 'unverified'
    check (verification_status in ('unverified','partially_verified','verified','disputed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create index if not exists developments_city_idx on public.developments(municipality_id);
create index if not exists developments_status_idx on public.developments(sales_status, is_published);
create index if not exists developments_geo_idx on public.developments(latitude, longitude);

create table if not exists public.development_companies (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  company_id uuid not null references public.companies(id) on delete restrict,
  relationship_type text not null
    check (relationship_type in ('developer','builder','sales_agency','special_purpose_company','landowner','technical_responsible','other')),
  is_primary boolean not null default false,
  valid_from date,
  valid_until date,
  evidence_note text,
  unique(development_id, company_id, relationship_type)
);

create table if not exists public.development_sources (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  source_id uuid references public.sources(id) on delete set null,
  raw_record_id uuid references public.raw_records(id) on delete set null,
  source_url text,
  source_title text,
  observed_at timestamptz not null default now(),
  confidence text not null default 'unverified'
    check (confidence in ('official_document','company_published','advertised','inferred','unverified')),
  notes text
);

create table if not exists public.units (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  external_code text,
  tower text,
  floor_label text,
  unit_number text,
  unit_type text,
  private_area_m2 numeric(12,2),
  bedrooms smallint,
  suites smallint,
  bathrooms smallint,
  parking_spaces smallint,
  orientation text,
  availability_status text not null default 'unknown'
    check (availability_status in ('available','reserved','sold','unavailable','unknown')),
  is_new boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  unique(development_id, external_code)
);

create table if not exists public.unit_offers (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid references public.units(id) on delete cascade,
  development_id uuid not null references public.developments(id) on delete cascade,
  source_id uuid references public.sources(id) on delete set null,
  source_url text,
  price numeric(14,2),
  price_per_m2 numeric(14,2),
  down_payment numeric(14,2),
  payment_terms text,
  promotion text,
  currency text not null default 'BRL',
  observed_at timestamptz not null default now(),
  availability_claim text,
  confidence text not null default 'advertised'
);

-- CARACTERÍSTICAS, DOCUMENTOS, MÍDIA E EVIDÊNCIAS
create table if not exists public.development_features (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  feature_category text not null,
  feature_name text not null,
  feature_value jsonb,
  source_id uuid references public.sources(id) on delete set null,
  observed_at timestamptz not null default now()
);

create table if not exists public.evidence (
  id uuid primary key default gen_random_uuid(),
  development_id uuid references public.developments(id) on delete cascade,
  company_id uuid references public.companies(id) on delete cascade,
  source_id uuid references public.sources(id) on delete set null,
  raw_record_id uuid references public.raw_records(id) on delete set null,
  evidence_type text not null,
  title text,
  document_number text,
  issuer text,
  issue_date date,
  expiration_date date,
  storage_path text,
  source_url text,
  verification_status text not null default 'unverified',
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

create table if not exists public.development_documents (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  document_type text not null,
  title text not null,
  storage_path text,
  original_url text,
  mime_type text,
  file_size_bytes bigint,
  checksum text,
  source_id uuid references public.sources(id) on delete set null,
  captured_at timestamptz not null default now(),
  access_level text not null default 'staff'
    check (access_level in ('public','staff','admin')),
  metadata jsonb not null default '{}'::jsonb
);

create table if not exists public.development_media (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  media_type text not null,
  title text,
  storage_path text,
  original_url text,
  source_id uuid references public.sources(id) on delete set null,
  captured_at timestamptz not null default now(),
  is_public boolean not null default false
);

create table if not exists public.construction_progress (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  progress_percent numeric(5,2) check (progress_percent between 0 and 100),
  stage text,
  reported_at date,
  source_id uuid references public.sources(id) on delete set null,
  source_url text,
  notes text,
  created_at timestamptz not null default now()
);

create table if not exists public.field_observations (
  id uuid primary key default gen_random_uuid(),
  entity_type text not null,
  entity_id uuid not null,
  field_name text not null,
  field_value jsonb,
  source_id uuid references public.sources(id) on delete set null,
  raw_record_id uuid references public.raw_records(id) on delete set null,
  observed_at timestamptz not null default now(),
  confidence text not null default 'unverified',
  is_current boolean not null default true
);

create index if not exists field_observations_entity_idx on public.field_observations(entity_type, entity_id, field_name, observed_at desc);

-- USUÁRIOS DO APP
create table if not exists public.user_favorites (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  development_id uuid not null references public.developments(id) on delete cascade,
  created_at timestamptz not null default now(),
  unique(user_id, development_id)
);

create table if not exists public.notifications (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references auth.users(id) on delete cascade,
  title text not null,
  body text not null,
  notification_type text,
  data jsonb not null default '{}'::jsonb,
  read_at timestamptz,
  created_at timestamptz not null default now()
);

-- RLS
do $$
declare t text;
begin
  foreach t in array array[
    'municipalities','profiles','sources','source_endpoints','collection_runs',
    'raw_records','companies','company_source_records','developments',
    'development_companies','development_sources','units','unit_offers',
    'development_features','evidence','development_documents','development_media',
    'construction_progress','field_observations','user_favorites','notifications'
  ] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- Leitura pública apenas de municípios e empreendimentos publicados.
drop policy if exists "municipalities_read_all" on public.municipalities;
create policy "municipalities_read_all" on public.municipalities
for select to anon, authenticated using (true);

drop policy if exists "profiles_read_self_or_admin" on public.profiles;
create policy "profiles_read_self_or_admin" on public.profiles
for select to authenticated using (id = auth.uid() or public.is_admin());

drop policy if exists "profiles_admin_update" on public.profiles;
create policy "profiles_admin_update" on public.profiles
for update to authenticated using (public.is_admin()) with check (public.is_admin());

-- Trigger creates client profile; users cannot set their own role.
drop policy if exists "developments_public_or_staff_read" on public.developments;
create policy "developments_public_or_staff_read" on public.developments
for select to anon, authenticated
using (is_published = true or public.is_staff());

drop policy if exists "companies_staff_read" on public.companies;
create policy "companies_staff_read" on public.companies
for select to authenticated using (public.is_staff());

drop policy if exists "sources_admin_read" on public.sources;
create policy "sources_admin_read" on public.sources
for select to authenticated using (public.is_admin());

drop policy if exists "source_endpoints_admin_read" on public.source_endpoints;
create policy "source_endpoints_admin_read" on public.source_endpoints
for select to authenticated using (public.is_admin());

drop policy if exists "collection_runs_admin_read" on public.collection_runs;
create policy "collection_runs_admin_read" on public.collection_runs
for select to authenticated using (public.is_admin());

drop policy if exists "raw_records_admin_read" on public.raw_records;
create policy "raw_records_admin_read" on public.raw_records
for select to authenticated using (public.is_admin());

-- Demais tabelas operacionais: equipe autenticada lê.
do $$
declare t text;
begin
  foreach t in array array[
    'company_source_records','development_companies','development_sources',
    'units','unit_offers','development_features','evidence',
    'development_documents','development_media','construction_progress',
    'field_observations'
  ] loop
    execute format('drop policy if exists %I on public.%I', t || '_staff_read', t);
    execute format('create policy %I on public.%I for select to authenticated using (public.is_staff())', t || '_staff_read', t);
  end loop;
end $$;

-- Favoritos: cada usuário só vê e altera os próprios.
drop policy if exists "favorites_own_all" on public.user_favorites;
create policy "favorites_own_all" on public.user_favorites
for all to authenticated
using (user_id = auth.uid())
with check (user_id = auth.uid());

drop policy if exists "notifications_own_read" on public.notifications;
create policy "notifications_own_read" on public.notifications
for select to authenticated using (user_id = auth.uid());

drop policy if exists "notifications_own_update" on public.notifications;
create policy "notifications_own_update" on public.notifications
for update to authenticated using (user_id = auth.uid()) with check (user_id = auth.uid());

-- Escritas operacionais ficam no backend protegido (service role), não no app cliente.
-- Não conceder service_role ao Flutter.
