create table if not exists public.development_approvals (
 id uuid primary key default gen_random_uuid(),
 development_id uuid not null references public.developments(id) on delete restrict,
 approval_type text not null check (approval_type in ('land_use','preliminary_project','building_permit','subdivision_approval','environmental_license','incorporation_registration','habite_se','occupancy_certificate','fire_department','utility','other')),
 issuer text,protocol_number text,document_number text,
 status text not null default 'unknown' check (status in ('planned','filed','approved','denied','expired','revoked','suspended','unknown')),
 application_date date,decision_date date,expiration_date date,
 source_id uuid references public.sources(id) on delete set null,
 evidence_id uuid references public.evidence(id) on delete set null,
 source_url text,document_storage_path text,notes text,
 metadata jsonb not null default '{}'::jsonb,
 created_by uuid references auth.users(id) on delete set null,
 created_at timestamptz not null default now(),updated_at timestamptz not null default now(),
 constraint development_approvals_dates_valid check ((decision_date is null or application_date is null or decision_date >= application_date) and (expiration_date is null or decision_date is null or expiration_date >= decision_date)),
 constraint development_approvals_metadata_object check (jsonb_typeof(metadata) = 'object')
);
create table if not exists public.development_approval_events (
 id uuid primary key default gen_random_uuid(),
 approval_id uuid not null references public.development_approvals(id) on delete restrict,
 actor_user_id uuid references auth.users(id) on delete set null,
 event_type text not null,previous_status text,new_status text,notes text,
 payload jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),
 constraint development_approval_events_payload_object check (jsonb_typeof(payload) = 'object')
);
create table if not exists public.development_land_parcels (
 id uuid primary key default gen_random_uuid(),
 development_id uuid not null references public.developments(id) on delete restrict,
 municipality_id uuid references public.municipalities(id) on delete restrict,
 cadastral_registration text,property_registry_office text,registry_number text,registry_book text,registry_page text,
 block_identifier text,lot_identifier text,
 parcel_area_m2 numeric check (parcel_area_m2 is null or parcel_area_m2 > 0),
 frontage_m numeric check (frontage_m is null or frontage_m > 0),
 zoning_code text,land_use text,
 legal_status text check (legal_status in ('regular','pending_regularization','disputed','unknown')),
 boundary_geojson jsonb,
 source_id uuid references public.sources(id) on delete set null,
 evidence_id uuid references public.evidence(id) on delete set null,
 source_url text,notes text,metadata jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),updated_at timestamptz not null default now(),
 constraint land_parcel_boundary_object check (boundary_geojson is null or jsonb_typeof(boundary_geojson) = 'object'),
 constraint land_parcel_metadata_object check (jsonb_typeof(metadata) = 'object')
);
create table if not exists public.market_indicators (
 id uuid primary key default gen_random_uuid(),code text not null unique,name text not null,
 category text not null check (category in ('interest_rate','construction_cost','inflation','credit','transactions','supply','demand','other')),
 unit text not null,provider text,
 frequency text not null check (frequency in ('daily','weekly','monthly','quarterly','annual','irregular')),
 description text,source_id uuid references public.sources(id) on delete set null,
 is_active boolean not null default true,created_at timestamptz not null default now(),updated_at timestamptz not null default now()
);
create table if not exists public.market_indicator_observations (
 id uuid primary key default gen_random_uuid(),
 indicator_id uuid not null references public.market_indicators(id) on delete restrict,
 municipality_id uuid references public.municipalities(id) on delete restrict,
 observed_date date not null,reference_period text,value numeric not null,
 source_id uuid references public.sources(id) on delete set null,source_url text,
 confidence text not null default 'unverified' check (confidence in ('official','high','medium','low','unverified')),
 metadata jsonb not null default '{}'::jsonb,captured_at timestamptz not null default now(),
 constraint market_indicator_metadata_object check (jsonb_typeof(metadata) = 'object'),
 constraint market_indicator_observation_unique unique (indicator_id,municipality_id,observed_date,reference_period)
);
create index if not exists development_approvals_development_idx on public.development_approvals(development_id,status,approval_type);
create index if not exists development_approvals_document_idx on public.development_approvals(document_number,protocol_number);
create index if not exists development_approval_events_approval_idx on public.development_approval_events(approval_id,created_at desc);
create index if not exists development_land_parcels_development_idx on public.development_land_parcels(development_id);
create index if not exists development_land_parcels_registry_idx on public.development_land_parcels(property_registry_office,registry_number);
create index if not exists market_indicator_observations_lookup_idx on public.market_indicator_observations(indicator_id,municipality_id,observed_date desc);
alter table public.development_approvals enable row level security;
alter table public.development_approval_events enable row level security;
alter table public.development_land_parcels enable row level security;
alter table public.market_indicators enable row level security;
alter table public.market_indicator_observations enable row level security;
create policy development_approvals_staff_read on public.development_approvals for select to authenticated using ((select public.is_staff()));
create policy development_approvals_manager_insert on public.development_approvals for insert to authenticated with check ((select public.can_manage_catalog()) and created_by = (select auth.uid()));
create policy development_approvals_manager_update on public.development_approvals for update to authenticated using ((select public.can_manage_catalog())) with check ((select public.can_manage_catalog()));
create policy development_approval_events_staff_read on public.development_approval_events for select to authenticated using ((select public.is_staff()));
create policy development_approval_events_manager_insert on public.development_approval_events for insert to authenticated with check ((select public.can_manage_catalog()) and actor_user_id = (select auth.uid()));
create policy development_land_parcels_staff_read on public.development_land_parcels for select to authenticated using ((select public.is_staff()));
create policy development_land_parcels_manager_insert on public.development_land_parcels for insert to authenticated with check ((select public.can_manage_catalog()));
create policy development_land_parcels_manager_update on public.development_land_parcels for update to authenticated using ((select public.can_manage_catalog())) with check ((select public.can_manage_catalog()));
create policy market_indicators_staff_read on public.market_indicators for select to authenticated using ((select public.is_staff()));
create policy market_indicators_admin_manage on public.market_indicators for all to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
create policy market_indicator_observations_staff_read on public.market_indicator_observations for select to authenticated using ((select public.is_staff()));
create policy market_indicator_observations_manager_insert on public.market_indicator_observations for insert to authenticated with check ((select public.can_manage_catalog()));
grant select,insert,update on public.development_approvals to authenticated;
grant select,insert on public.development_approval_events to authenticated;
grant select,insert,update on public.development_land_parcels to authenticated;
grant select,insert,update,delete on public.market_indicators to authenticated;
grant select,insert on public.market_indicator_observations to authenticated;
create trigger development_approvals_touch_updated_at before update on public.development_approvals for each row execute function public.touch_updated_at();
create trigger development_land_parcels_touch_updated_at before update on public.development_land_parcels for each row execute function public.touch_updated_at();
create trigger market_indicators_touch_updated_at before update on public.market_indicators for each row execute function public.touch_updated_at();
create or replace function public.log_development_approval_event()
returns trigger language plpgsql security definer set search_path = public as $$
begin
 if tg_op = 'INSERT' then
  insert into public.development_approval_events(approval_id,actor_user_id,event_type,new_status,payload)
  values (new.id,auth.uid(),'approval_created',new.status,jsonb_build_object('approval_type',new.approval_type,'document_number',new.document_number));
  return new;
 end if;
 if new.status is distinct from old.status then
  insert into public.development_approval_events(approval_id,actor_user_id,event_type,previous_status,new_status)
  values (new.id,auth.uid(),'approval_status_changed',old.status,new.status);
 end if;
 return new;
end;
$$;
create trigger development_approvals_event_log after insert or update of status on public.development_approvals for each row execute function public.log_development_approval_event();
revoke all on function public.log_development_approval_event() from public,anon,authenticated;
create or replace view public.app_market_indicator_latest with (security_invoker = true) as
select mi.code as indicator_code,mi.name as indicator_name,mi.category,mi.unit,mi.provider,mi.frequency,
 m.name as municipality_name,o.observed_date,o.reference_period,o.value,o.confidence,o.source_url,o.captured_at
from public.market_indicators mi join public.market_indicator_observations o on o.indicator_id = mi.id
left join public.municipalities m on m.id = o.municipality_id
where mi.is_active = true and (select public.is_staff());
grant select on public.app_market_indicator_latest to authenticated;
