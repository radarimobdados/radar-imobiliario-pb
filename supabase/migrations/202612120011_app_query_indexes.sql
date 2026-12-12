-- Indexes for the app's primary catalog, offer, evidence and monitoring queries.
create index if not exists developments_municipality_published_status_idx
  on public.developments (municipality_id, is_published, sales_status, construction_status);

create index if not exists units_development_availability_idx
  on public.units (development_id, availability_status)
  where is_new = true;

create index if not exists unit_offers_development_observed_idx
  on public.unit_offers (development_id, observed_at desc);

create index if not exists unit_offers_unit_observed_idx
  on public.unit_offers (unit_id, observed_at desc)
  where unit_id is not null;

create index if not exists development_sources_development_observed_idx
  on public.development_sources (development_id, observed_at desc);

create index if not exists development_companies_company_idx
  on public.development_companies (company_id, development_id);

create index if not exists evidence_development_verification_idx
  on public.evidence (development_id, verification_status, created_at desc)
  where development_id is not null;

create index if not exists evidence_company_verification_idx
  on public.evidence (company_id, verification_status, created_at desc)
  where company_id is not null;

create index if not exists collection_runs_source_created_idx
  on public.collection_runs (source_id, created_at desc, status);

create index if not exists notifications_user_created_idx
  on public.notifications (user_id, created_at desc)
  where user_id is not null;
