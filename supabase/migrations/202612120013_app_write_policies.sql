-- App write permissions: catalog managers may maintain validated catalog data.
-- Brokers may submit observations for review; analysts remain read-only.
create or replace function public.can_manage_catalog()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_user_role() in ('owner','admin','commercial_manager'), false);
$$;

create or replace function public.can_submit_field_observation()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(public.current_user_role() in ('owner','admin','commercial_manager','broker'), false);
$$;

do $$
declare
  table_name text;
begin
  foreach table_name in array array[
    'companies',
    'company_cnaes',
    'company_relationships',
    'developments',
    'development_companies',
    'development_documents',
    'development_features',
    'development_media',
    'development_sources',
    'development_status_history',
    'discovery_candidates',
    'entity_match_candidates',
    'evidence',
    'construction_progress',
    'units',
    'unit_offers',
    'unit_availability_history'
  ]
  loop
    execute format('drop policy if exists %I on public.%I', table_name || '_catalog_manager_all', table_name);
    execute format(
      'create policy %I on public.%I for all to authenticated using (public.can_manage_catalog()) with check (public.can_manage_catalog())',
      table_name || '_catalog_manager_all', table_name
    );
  end loop;
end;
$$;

drop policy if exists field_observations_broker_insert on public.field_observations;
create policy field_observations_broker_insert
on public.field_observations
for insert to authenticated
with check (public.can_submit_field_observation());

drop policy if exists field_observations_manager_update on public.field_observations;
create policy field_observations_manager_update
on public.field_observations
for update to authenticated
using (public.can_manage_catalog())
with check (public.can_manage_catalog());

drop policy if exists field_observations_manager_delete on public.field_observations;
create policy field_observations_manager_delete
on public.field_observations
for delete to authenticated
using (public.can_manage_catalog());

-- Only owners/admins can administer source definitions and connector configuration.
do $$
declare
  table_name text;
begin
  foreach table_name in array array['sources','source_endpoints','connector_registry']
  loop
    execute format('drop policy if exists %I on public.%I', table_name || '_admin_manage', table_name);
    execute format(
      'create policy %I on public.%I for all to authenticated using (public.is_admin()) with check (public.is_admin())',
      table_name || '_admin_manage', table_name
    );
  end loop;
end;
$$;
