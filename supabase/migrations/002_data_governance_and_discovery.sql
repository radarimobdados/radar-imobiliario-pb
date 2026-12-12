-- RADAR IMOBILIARIO PB
-- Migration 002: governanca, descoberta empresarial, conectores e linhagem.
-- Executar DEPOIS da migration 001. Nao remove nem recria dados existentes.

create extension if not exists pgcrypto;

-- 1) Governanca de perfis: somente owner pode alterar papel ou ativacao.
create or replace function public.guard_profile_privileges()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
declare
  actor_role text;
begin
  actor_role := public.current_user_role();

  if new.role is distinct from old.role
     or new.is_active is distinct from old.is_active then
    if actor_role is distinct from 'owner' then
      raise exception 'Somente o owner pode alterar papel ou ativacao de usuarios'
        using errcode = '42501';
    end if;
  end if;

  if new.id is distinct from old.id then
    raise exception 'O identificador do perfil nao pode ser alterado'
      using errcode = '42501';
  end if;

  new.updated_at := now();
  return new;
end;
$$;

drop trigger if exists profiles_guard_privileges on public.profiles;
create trigger profiles_guard_privileges
before update on public.profiles
for each row execute function public.guard_profile_privileges();

-- Restringe a politica de atualizacao: owner/admin podem atualizar dados de perfil,
-- mas a funcao acima reserva alteracao de role/is_active ao owner.
drop policy if exists profiles_admin_update on public.profiles;
drop policy if exists profiles_admin_update on public.profiles;
create policy profiles_admin_update on public.profiles
for update to authenticated
using (public.is_admin())
with check (public.is_admin());

-- 2) Empresas: cobertura ampla com estado de verificacao e identificacao de grupo.
alter table public.companies
  add column if not exists discovery_status text not null default 'candidate'
    check (discovery_status in ('candidate','identified','verified','rejected')),
  add column if not exists cnpj_root text,
  add column if not exists legal_nature text,
  add column if not exists opening_date date,
  add column if not exists registration_source text,
  add column if not exists last_verified_at timestamptz,
  add column if not exists data_quality_score numeric(5,2)
    check (data_quality_score between 0 and 100);

create index if not exists companies_cnpj_root_idx on public.companies(cnpj_root);
create index if not exists companies_discovery_status_idx on public.companies(discovery_status);
create index if not exists companies_cnae_primary_idx on public.companies(primary_cnae);

create table if not exists public.company_cnaes (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  cnae_code text not null,
  is_primary boolean not null default false,
  description text,
  source_id uuid references public.sources(id) on delete set null,
  observed_at timestamptz not null default now(),
  unique(company_id, cnae_code)
);

create table if not exists public.company_relationships (
  id uuid primary key default gen_random_uuid(),
  company_id uuid not null references public.companies(id) on delete cascade,
  related_company_id uuid not null references public.companies(id) on delete cascade,
  relationship_type text not null,
  evidence_id uuid references public.evidence(id) on delete set null,
  valid_from date,
  valid_until date,
  created_at timestamptz not null default now(),
  check (company_id <> related_company_id),
  unique(company_id, related_company_id, relationship_type)
);

-- 3) Catálogo técnico dos conectores. Segredos nunca devem ser gravados aqui.
create table if not exists public.connector_registry (
  id uuid primary key default gen_random_uuid(),
  code text not null unique,
  name text not null,
  source_id uuid references public.sources(id) on delete set null,
  connector_type text not null
    check (connector_type in ('api','bulk_download','web_public','manual_import','partner_feed')),
  implementation_key text not null,
  status text not null default 'planned'
    check (status in ('planned','ready','active','paused','error','retired','authorization_required')),
  auth_method text,
  secret_reference text,
  schedule_cron text,
  terms_reviewed_at timestamptz,
  permission_reviewed_at timestamptz,
  last_success_at timestamptz,
  last_error_at timestamptz,
  last_error text,
  configuration jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.connector_events (
  id uuid primary key default gen_random_uuid(),
  connector_id uuid not null references public.connector_registry(id) on delete cascade,
  collection_run_id uuid references public.collection_runs(id) on delete set null,
  event_level text not null default 'info'
    check (event_level in ('debug','info','warning','error')),
  event_code text,
  message text not null,
  details jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- 4) Descoberta e reconciliação.
create table if not exists public.discovery_candidates (
  id uuid primary key default gen_random_uuid(),
  candidate_type text not null
    check (candidate_type in ('company','development','unit','other')),
  source_id uuid references public.sources(id) on delete set null,
  raw_record_id uuid references public.raw_records(id) on delete set null,
  external_id text,
  candidate_name text,
  municipality_id uuid references public.municipalities(id) on delete set null,
  candidate_payload jsonb not null default '{}'::jsonb,
  review_status text not null default 'pending'
    check (review_status in ('pending','accepted','rejected','duplicate','needs_review')),
  matched_company_id uuid references public.companies(id) on delete set null,
  matched_development_id uuid references public.developments(id) on delete set null,
  match_score numeric(5,2) check (match_score between 0 and 100),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  review_notes text,
  created_at timestamptz not null default now()
);

create index if not exists discovery_candidates_status_idx
  on public.discovery_candidates(review_status, candidate_type, created_at desc);

create table if not exists public.entity_match_candidates (
  id uuid primary key default gen_random_uuid(),
  entity_type text not null
    check (entity_type in ('company','development','unit')),
  entity_a uuid not null,
  entity_b uuid not null,
  match_score numeric(5,2) not null check (match_score between 0 and 100),
  match_reasons jsonb not null default '[]'::jsonb,
  status text not null default 'pending'
    check (status in ('pending','confirmed_same','confirmed_different','ignored')),
  reviewed_by uuid references auth.users(id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  check (entity_a <> entity_b)
);

-- 5) Linhagem por campo: preserva observacoes e define a observacao aceita como atual.
alter table public.field_observations
  add column if not exists normalized_value jsonb,
  add column if not exists verification_status text not null default 'unverified'
    check (verification_status in ('unverified','supported','verified','disputed','stale')),
  add column if not exists verified_by uuid references auth.users(id) on delete set null,
  add column if not exists verified_at timestamptz,
  add column if not exists source_published_at timestamptz,
  add column if not exists expires_at timestamptz;

create index if not exists field_observations_current_idx
  on public.field_observations(entity_type, entity_id, field_name, is_current);

-- 6) Historico de status e comercial.
create table if not exists public.development_status_history (
  id uuid primary key default gen_random_uuid(),
  development_id uuid not null references public.developments(id) on delete cascade,
  previous_sales_status text,
  new_sales_status text not null,
  previous_construction_status text,
  new_construction_status text,
  source_id uuid references public.sources(id) on delete set null,
  raw_record_id uuid references public.raw_records(id) on delete set null,
  evidence_id uuid references public.evidence(id) on delete set null,
  changed_at timestamptz not null default now(),
  change_reason text
);

create table if not exists public.unit_availability_history (
  id uuid primary key default gen_random_uuid(),
  unit_id uuid not null references public.units(id) on delete cascade,
  previous_status text,
  new_status text not null,
  source_id uuid references public.sources(id) on delete set null,
  source_url text,
  observed_at timestamptz not null default now(),
  confidence text not null default 'unverified'
);

create index if not exists unit_availability_history_idx
  on public.unit_availability_history(unit_id, observed_at desc);

-- 7) Auditoria de acoes administrativas e operacionais.
create table if not exists public.audit_events (
  id uuid primary key default gen_random_uuid(),
  actor_user_id uuid references auth.users(id) on delete set null,
  action text not null,
  entity_type text,
  entity_id uuid,
  before_data jsonb,
  after_data jsonb,
  metadata jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now()
);

-- 8) Atualizacao automatica do historico de disponibilidade.
create or replace function public.capture_unit_availability_history()
returns trigger
language plpgsql
security definer
set search_path = public
as $$
begin
  if tg_op = 'INSERT' then
    insert into public.unit_availability_history
      (unit_id, previous_status, new_status, observed_at, confidence)
    values
      (new.id, null, new.availability_status, now(), 'unverified');
  elsif new.availability_status is distinct from old.availability_status then
    insert into public.unit_availability_history
      (unit_id, previous_status, new_status, observed_at, confidence)
    values
      (new.id, old.availability_status, new.availability_status, now(), 'unverified');
  end if;
  return new;
end;
$$;

drop trigger if exists units_availability_history on public.units;
create trigger units_availability_history
after insert or update of availability_status on public.units
for each row execute function public.capture_unit_availability_history();

-- 9) RLS nas novas tabelas.
do $$
declare t text;
begin
  foreach t in array array[
    'company_cnaes','company_relationships','connector_registry',
    'connector_events','discovery_candidates','entity_match_candidates',
    'development_status_history','unit_availability_history','audit_events'
  ] loop
    execute format('alter table public.%I enable row level security', t);
  end loop;
end $$;

-- Leitura operacional para equipe; configuracao de conectores e auditoria apenas admin.
create policy company_cnaes_staff_read on public.company_cnaes
for select to authenticated using (public.is_staff());

create policy company_relationships_staff_read on public.company_relationships
for select to authenticated using (public.is_staff());

create policy discovery_candidates_staff_read on public.discovery_candidates
for select to authenticated using (public.is_staff());

create policy entity_match_candidates_staff_read on public.entity_match_candidates
for select to authenticated using (public.is_staff());

create policy development_status_history_staff_read on public.development_status_history
for select to authenticated using (public.is_staff());

create policy unit_availability_history_staff_read on public.unit_availability_history
for select to authenticated using (public.is_staff());

create policy connector_registry_admin_read on public.connector_registry
for select to authenticated using (public.is_admin());

create policy connector_events_admin_read on public.connector_events
for select to authenticated using (public.is_admin());

create policy audit_events_admin_read on public.audit_events
for select to authenticated using (public.is_admin());

-- Sem politicas de escrita para anon/authenticated: gravacao pelo backend confiavel.
-- Nunca colocar SUPABASE_SERVICE_ROLE_KEY no Flutter, navegador ou repositorio.
