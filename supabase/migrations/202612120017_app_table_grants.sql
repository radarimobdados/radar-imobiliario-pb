-- Explicit SQL privileges complement RLS policies; policies alone do not grant table access.
grant insert, update, delete on table
  public.companies,
  public.company_cnaes,
  public.company_relationships,
  public.developments,
  public.development_companies,
  public.development_documents,
  public.development_features,
  public.development_media,
  public.development_sources,
  public.development_status_history,
  public.discovery_candidates,
  public.entity_match_candidates,
  public.evidence,
  public.construction_progress,
  public.units,
  public.unit_offers,
  public.field_observations,
  public.sources,
  public.source_endpoints,
  public.connector_registry
to authenticated;

-- Temporal facts are append-only from the client; unit availability history is trigger-owned.
revoke update, delete on table
  public.development_status_history,
  public.construction_progress,
  public.unit_offers
from authenticated;

revoke insert, update, delete on table public.unit_availability_history
from authenticated;

-- Role predicates are callable by authenticated RLS policies, never by anonymous users.
revoke all on function public.can_manage_catalog() from public, anon;
revoke all on function public.can_submit_field_observation() from public, anon;
grant execute on function public.can_manage_catalog() to authenticated;
grant execute on function public.can_submit_field_observation() to authenticated;
