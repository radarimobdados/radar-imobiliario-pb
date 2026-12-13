-- Secure internal broker feed: only active broker/admin users may read broker-ready developments.
create table if not exists public.app_access_roles (
  user_id uuid primary key references auth.users(id) on delete cascade,
  role text not null check (role in ('admin','broker')),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  created_by uuid references auth.users(id) on delete set null,
  notes text
);

alter table public.app_access_roles enable row level security;
revoke all on table public.app_access_roles from anon, authenticated;
grant all on table public.app_access_roles to service_role;

create or replace function public.get_broker_development_feed()
returns setof jsonb
language plpgsql
stable
security definer
set search_path = public, auth, pg_temp
as $$
begin
  if auth.role() <> 'service_role' and not exists (
    select 1 from public.app_access_roles ar
    where ar.user_id = auth.uid()
      and ar.is_active = true
      and ar.role in ('broker','admin')
  ) then
    raise exception 'broker_access_required' using errcode = '42501';
  end if;

  return query
  select
    to_jsonb(r) || jsonb_build_object(
      'total_units', d.total_units,
      'development_type', d.development_type,
      'property_types', d.property_types,
      'sales_status', d.sales_status,
      'construction_stage', d.construction_stage,
      'developer_id', d.developer_id,
      'developer_cnpj', dev.cnpj,
      'last_verified_at', d.last_verified_at,
      'primary_source_url', src.base_url,
      'catalog_visibility', 'internal_broker',
      'price_display_note', case
        when r.latest_price_amount is null then 'Preço não informado'
        else 'Último preço observado; conferir data e fonte antes de negociar.'
      end,
      'unit_stock_note', 'Disponibilidade individual de unidades não é presumida.'
    )
  from public.development_broker_readiness r
  join public.developments d on d.id = r.id
  left join public.developers dev on dev.id = d.developer_id
  left join public.data_sources src on src.id = d.primary_source_id
  where r.broker_minimum_ready = true
  order by d.name;
end;
$$;

create or replace function public.set_app_access_role(
  p_user_id uuid,
  p_role text,
  p_is_active boolean default true,
  p_notes text default null
)
returns void
language plpgsql
security definer
set search_path = public, auth, pg_temp
as $$
begin
  if p_role not in ('admin','broker') then
    raise exception 'invalid_app_role' using errcode = '22023';
  end if;

  if auth.role() <> 'service_role' and not exists (
    select 1 from public.app_access_roles ar
    where ar.user_id = auth.uid()
      and ar.role = 'admin'
      and ar.is_active = true
  ) then
    raise exception 'admin_access_required' using errcode = '42501';
  end if;

  insert into public.app_access_roles(user_id,role,is_active,created_by,notes)
  values (p_user_id,p_role,p_is_active,auth.uid(),p_notes)
  on conflict (user_id) do update
  set role = excluded.role,
      is_active = excluded.is_active,
      notes = excluded.notes;
end;
$$;

revoke all on function public.get_broker_development_feed() from public, anon;
grant execute on function public.get_broker_development_feed() to authenticated, service_role;
revoke all on function public.set_app_access_role(uuid,text,boolean,text) from public, anon;
grant execute on function public.set_app_access_role(uuid,text,boolean,text) to authenticated, service_role;

comment on table public.app_access_roles is 'Role assignments for the Radar Imobiliário PB internal broker/admin app. No direct client table access.';
comment on function public.get_broker_development_feed() is 'Returns only broker_minimum_ready developments to active broker/admin users. Public catalog remains separate.';
comment on function public.set_app_access_role(uuid,text,boolean,text) is 'Admin-only role assignment; first admin must be bootstrapped by service_role.';
