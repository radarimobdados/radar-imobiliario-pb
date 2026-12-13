create table if not exists public.municipality_boundaries (
  id uuid primary key default gen_random_uuid(),
  municipality_id uuid not null unique references public.municipalities(id) on delete cascade,
  source_id uuid not null references public.data_sources(id),
  boundary_geojson jsonb not null,
  bbox jsonb not null,
  source_url text not null,
  observed_at timestamptz not null default now(),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);
alter table public.municipality_boundaries enable row level security;
grant all privileges on table public.municipality_boundaries to service_role;
create index if not exists municipality_boundaries_source_idx on public.municipality_boundaries(source_id,observed_at desc);
comment on table public.municipality_boundaries is 'Official municipal boundary snapshots used to enforce strict geographic collection scope.';