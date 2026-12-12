create table if not exists public.saved_searches (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users(id) on delete cascade,
  name text not null default 'Minha busca',
  filters jsonb not null default '{}'::jsonb,
  alert_frequency text not null default 'none' check (alert_frequency in ('none','instant','daily','weekly')),
  is_active boolean not null default true,
  last_notified_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint saved_searches_filters_object check (jsonb_typeof(filters) = 'object')
);

create table if not exists public.lead_inquiries (
  id uuid primary key default gen_random_uuid(),
  customer_user_id uuid references auth.users(id) on delete set null,
  development_id uuid not null references public.developments(id) on delete restrict,
  unit_id uuid references public.units(id) on delete set null,
  full_name text not null,
  email text,
  phone text,
  preferred_contact_channel text not null default 'whatsapp' check (preferred_contact_channel in ('whatsapp','phone','email')),
  message text,
  source_channel text not null default 'app' check (source_channel in ('app','website','whatsapp','phone','campaign','broker','other')),
  status text not null default 'new' check (status in ('new','contacted','qualified','visit_scheduled','proposal','won','lost','spam')),
  assigned_to uuid references auth.users(id) on delete set null,
  consent_to_contact boolean not null default false,
  consent_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  constraint lead_inquiries_contact_required check (nullif(trim(coalesce(email,'')), '') is not null or nullif(trim(coalesce(phone,'')), '') is not null),
  constraint lead_inquiries_name_not_blank check (length(trim(full_name)) > 1)
);

create table if not exists public.lead_activity_events (
  id uuid primary key default gen_random_uuid(),
  lead_id uuid not null references public.lead_inquiries(id) on delete cascade,
  actor_user_id uuid references auth.users(id) on delete set null,
  event_type text not null,
  notes text,
  payload jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  constraint lead_activity_payload_object check (jsonb_typeof(payload) = 'object')
);

create table if not exists public.property_visit_requests (
  id uuid primary key default gen_random_uuid(),
  lead_id uuid references public.lead_inquiries(id) on delete set null,
  customer_user_id uuid references auth.users(id) on delete set null,
  development_id uuid not null references public.developments(id) on delete restrict,
  unit_id uuid references public.units(id) on delete set null,
  preferred_date date,
  preferred_period text check (preferred_period in ('morning','afternoon','evening','flexible')),
  scheduled_at timestamptz,
  status text not null default 'requested' check (status in ('requested','confirmed','rescheduled','completed','cancelled','no_show')),
  assigned_to uuid references auth.users(id) on delete set null,
  customer_notes text,
  internal_notes text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.user_notification_preferences (
  user_id uuid primary key references auth.users(id) on delete cascade,
  push_enabled boolean not null default true,
  email_enabled boolean not null default true,
  whatsapp_enabled boolean not null default false,
  saved_search_alerts boolean not null default true,
  price_change_alerts boolean not null default true,
  availability_alerts boolean not null default true,
  marketing_messages boolean not null default false,
  quiet_hours_start time,
  quiet_hours_end time,
  updated_at timestamptz not null default now()
);

create index if not exists saved_searches_user_active_idx on public.saved_searches(user_id, is_active, updated_at desc);
create index if not exists lead_inquiries_status_created_idx on public.lead_inquiries(status, created_at desc);
create index if not exists lead_inquiries_assignee_status_idx on public.lead_inquiries(assigned_to, status, created_at desc);
create index if not exists lead_inquiries_development_idx on public.lead_inquiries(development_id, created_at desc);
create index if not exists lead_activity_lead_created_idx on public.lead_activity_events(lead_id, created_at desc);
create index if not exists property_visit_status_date_idx on public.property_visit_requests(status, preferred_date, scheduled_at);
create index if not exists property_visit_assignee_idx on public.property_visit_requests(assigned_to, status, preferred_date);

alter table public.saved_searches enable row level security;
alter table public.lead_inquiries enable row level security;
alter table public.lead_activity_events enable row level security;
alter table public.property_visit_requests enable row level security;
alter table public.user_notification_preferences enable row level security;

create policy saved_searches_owner_all on public.saved_searches for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy lead_inquiries_public_insert on public.lead_inquiries for insert to anon, authenticated with check (
 status = 'new' and assigned_to is null and (customer_user_id is null or customer_user_id = (select auth.uid()))
 and exists (select 1 from public.developments d where d.id = development_id and d.is_published = true and d.is_new_property = true and d.verification_status = 'verified')
 and (unit_id is null or exists (select 1 from public.units u where u.id = unit_id and u.development_id = development_id and u.is_new = true))
);
create policy lead_inquiries_customer_read on public.lead_inquiries for select to authenticated using (customer_user_id = (select auth.uid()) or (select public.is_staff()));
create policy lead_inquiries_staff_update on public.lead_inquiries for update to authenticated using ((select public.is_staff())) with check ((select public.is_staff()));
create policy lead_activity_staff_read on public.lead_activity_events for select to authenticated using ((select public.is_staff()));
create policy lead_activity_staff_insert on public.lead_activity_events for insert to authenticated with check ((select public.is_staff()) and actor_user_id = (select auth.uid()));
create policy property_visit_public_insert on public.property_visit_requests for insert to anon, authenticated with check (
 status = 'requested' and assigned_to is null and internal_notes is null and (customer_user_id is null or customer_user_id = (select auth.uid()))
 and exists (select 1 from public.developments d where d.id = development_id and d.is_published = true and d.is_new_property = true and d.verification_status = 'verified')
 and (unit_id is null or exists (select 1 from public.units u where u.id = unit_id and u.development_id = development_id and u.is_new = true))
);
create policy property_visit_customer_read on public.property_visit_requests for select to authenticated using (customer_user_id = (select auth.uid()) or (select public.is_staff()));
create policy property_visit_staff_update on public.property_visit_requests for update to authenticated using ((select public.is_staff())) with check ((select public.is_staff()));
create policy user_notification_preferences_owner_all on public.user_notification_preferences for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));

grant select, insert, update, delete on public.saved_searches to authenticated;
grant select, insert, update on public.lead_inquiries to authenticated;
grant insert on public.lead_inquiries to anon;
grant select, insert on public.lead_activity_events to authenticated;
grant select, insert, update on public.property_visit_requests to authenticated;
grant insert on public.property_visit_requests to anon;
grant select, insert, update, delete on public.user_notification_preferences to authenticated;
