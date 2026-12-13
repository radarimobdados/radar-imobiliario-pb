alter table public.unit_offers
 add column if not exists payment_conditions jsonb not null default '{}'::jsonb,
 add column if not exists broker_commission_percent numeric,
 add column if not exists discount_amount numeric,
 add column if not exists discount_percent numeric,
 add column if not exists valid_until date,
 add column if not exists offer_status text not null default 'unknown';
alter table public.unit_offers
 drop constraint if exists unit_offers_payment_conditions_object,
 add constraint unit_offers_payment_conditions_object check (jsonb_typeof(payment_conditions) = 'object'),
 drop constraint if exists unit_offers_commission_range,
 add constraint unit_offers_commission_range check (broker_commission_percent is null or broker_commission_percent between 0 and 100),
 drop constraint if exists unit_offers_discount_amount_nonnegative,
 add constraint unit_offers_discount_amount_nonnegative check (discount_amount is null or discount_amount >= 0),
 drop constraint if exists unit_offers_discount_percent_range,
 add constraint unit_offers_discount_percent_range check (discount_percent is null or discount_percent between 0 and 100),
 drop constraint if exists unit_offers_status_valid,
 add constraint unit_offers_status_valid check (offer_status in ('active','expired','withdrawn','superseded','unknown'));
create table if not exists public.development_inventory_snapshots (
 id uuid primary key default gen_random_uuid(),
 development_id uuid not null references public.developments(id) on delete restrict,
 snapshot_date date not null,
 total_units integer check (total_units is null or total_units >= 0),
 units_released integer check (units_released is null or units_released >= 0),
 units_sold integer check (units_sold is null or units_sold >= 0),
 units_reserved integer check (units_reserved is null or units_reserved >= 0),
 units_available integer check (units_available is null or units_available >= 0),
 units_unreleased integer check (units_unreleased is null or units_unreleased >= 0),
 source_id uuid references public.sources(id) on delete set null,source_url text,
 evidence_id uuid references public.evidence(id) on delete set null,
 confidence text not null default 'unverified' check (confidence in ('official','high','medium','low','unverified')),
 notes text,metadata jsonb not null default '{}'::jsonb,
 captured_by uuid references auth.users(id) on delete set null,captured_at timestamptz not null default now(),
 constraint inventory_snapshot_metadata_object check (jsonb_typeof(metadata) = 'object'),
 constraint inventory_snapshot_units_consistent check (
 (total_units is null or units_released is null or units_released <= total_units)
 and (units_sold is null or units_released is null or units_sold <= units_released)
 and (units_reserved is null or units_released is null or units_reserved <= units_released)
 and (units_available is null or units_released is null or units_available <= units_released)
 and (units_unreleased is null or total_units is null or units_unreleased <= total_units)
 )
);
create index if not exists inventory_snapshots_development_date_idx on public.development_inventory_snapshots(development_id,snapshot_date desc);
create index if not exists inventory_snapshots_date_idx on public.development_inventory_snapshots(snapshot_date desc);
alter table public.development_inventory_snapshots enable row level security;
create policy inventory_snapshots_staff_read on public.development_inventory_snapshots for select to authenticated using ((select public.is_staff()));
create policy inventory_snapshots_manager_insert on public.development_inventory_snapshots for insert to authenticated with check ((select public.can_manage_catalog()));
grant select,insert on public.development_inventory_snapshots to authenticated;
create or replace view public.app_development_inventory_latest with (security_invoker = true) as
select distinct on (s.development_id) s.development_id,d.name as development_name,d.municipality_id,m.name as municipality_name,
 s.snapshot_date,s.total_units,s.units_released,s.units_sold,s.units_reserved,s.units_available,s.units_unreleased,
 case when s.units_released > 0 then round((s.units_sold::numeric / s.units_released) * 100,2) end as sell_through_percent,
 case when s.units_released > 0 then round((s.units_available::numeric / s.units_released) * 100,2) end as availability_percent,
 s.source_id,s.source_url,s.evidence_id,s.confidence,s.captured_at
from public.development_inventory_snapshots s join public.developments d on d.id = s.development_id
left join public.municipalities m on m.id = d.municipality_id
where (select public.is_staff()) order by s.development_id,s.snapshot_date desc,s.captured_at desc;
create or replace view public.app_municipality_supply_summary with (security_invoker = true) as
select municipality_id,municipality_name,count(*) as developments_with_inventory,
 sum(total_units) as total_units_reported,sum(units_released) as units_released_reported,
 sum(units_sold) as units_sold_reported,sum(units_reserved) as units_reserved_reported,
 sum(units_available) as units_available_reported,sum(units_unreleased) as units_unreleased_reported,
 case when sum(units_released) > 0 then round(sum(units_sold)::numeric / sum(units_released) * 100,2) end as sell_through_percent,
 max(snapshot_date) as latest_snapshot_date
from public.app_development_inventory_latest
where (select public.is_staff())
group by municipality_id,municipality_name;
grant select on public.app_development_inventory_latest,public.app_municipality_supply_summary to authenticated;
