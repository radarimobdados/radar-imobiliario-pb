-- Prevent duplicate candidate ingestion for the same source and external identifier.
create unique index if not exists discovery_candidates_source_external_uidx
  on public.discovery_candidates (source_id, external_id)
  where source_id is not null and external_id is not null;
