-- Keep temporal facts append-only from the app; unit availability history is trigger-owned.
drop policy if exists development_status_history_catalog_manager_all
  on public.development_status_history;
create policy development_status_history_manager_insert
  on public.development_status_history
  for insert to authenticated
  with check (public.can_manage_catalog());

drop policy if exists unit_offers_catalog_manager_all
  on public.unit_offers;
create policy unit_offers_manager_insert
  on public.unit_offers
  for insert to authenticated
  with check (public.can_manage_catalog());

drop policy if exists construction_progress_catalog_manager_all
  on public.construction_progress;
create policy construction_progress_manager_insert
  on public.construction_progress
  for insert to authenticated
  with check (public.can_manage_catalog());

drop policy if exists unit_availability_history_catalog_manager_all
  on public.unit_availability_history;
-- The SECURITY DEFINER trigger on units is the only writer for availability history.
