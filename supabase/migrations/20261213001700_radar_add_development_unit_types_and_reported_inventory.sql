create table if not exists public.development_unit_types (
 id uuid primary key default gen_random_uuid(),
 development_id uuid not null references public.developments(id) on delete cascade,
 external_reference text not null,
 unit_type_name text not null,
 area_m2 numeric,
 bedrooms integer,
 suites integer,
 bathrooms numeric,
 parking_spaces integer,
 last_reported_price numeric,
 currency char(3) not null default 'BRL',
 reported_stock integer,
 stock_as_of timestamptz,
 availability_status text not null default 'unknown',
 floorplan_url text,
 source_id uuid references public.data_sources(id),
 source_url text,
 confidence numeric,
 extra_attributes jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),
 updated_at timestamptz not null default now(),
 unique(development_id,external_reference),
 check(reported_stock is null or reported_stock>=0),
 check(availability_status in ('available','limited','sold_out','reported_available','unknown'))
);
alter table public.price_observations add column if not exists unit_type_id uuid references public.development_unit_types(id) on delete set null;
alter table public.availability_observations add column if not exists unit_type_id uuid references public.development_unit_types(id) on delete set null;
alter table public.availability_observations add column if not exists reported_quantity integer;
alter table public.development_unit_types enable row level security;
grant all privileges on table public.development_unit_types to service_role;
grant all privileges on table public.price_observations to service_role;
grant all privileges on table public.availability_observations to service_role;
create index if not exists development_unit_types_development_idx on public.development_unit_types(development_id);
create index if not exists price_observations_unit_type_idx on public.price_observations(unit_type_id,observed_at desc);
create index if not exists availability_observations_unit_type_idx on public.availability_observations(unit_type_id,observed_at desc);

insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,bedrooms,suites,bathrooms,parking_spaces,last_reported_price,reported_stock,stock_as_of,availability_status,source_id,source_url,confidence,extra_attributes)
select d.id,v.ref,v.type_name,42.07,2,0,1,v.parking,v.price,v.stock,'2026-11-25T12:00:00Z'::timestamptz,'reported_available',s.id,
'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',75,
jsonb_build_object('reference_type','configuration_reference_not_physical_unit','stock_label','Estoque informado','source_updated_at','2026-11-25')
from public.developments d cross join public.data_sources s
cross join (values
('A1','2 dormitórios · 42,07 m² · sem vaga',0,219500::numeric,89),
('B802','2 dormitórios · 42,07 m² · 1 vaga',1,229000::numeric,86)
) v(ref,type_name,parking,price,stock)
where d.canonical_key='campina-grande|inspire-itarare-residence-i' and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
on conflict(development_id,external_reference) do update set
unit_type_name=excluded.unit_type_name,area_m2=excluded.area_m2,bedrooms=excluded.bedrooms,suites=excluded.suites,bathrooms=excluded.bathrooms,parking_spaces=excluded.parking_spaces,last_reported_price=excluded.last_reported_price,reported_stock=excluded.reported_stock,stock_as_of=excluded.stock_as_of,availability_status=excluded.availability_status,source_id=excluded.source_id,source_url=excluded.source_url,confidence=excluded.confidence,extra_attributes=excluded.extra_attributes,updated_at=now();

update public.price_observations po set unit_type_id=ut.id
from public.development_unit_types ut
where po.development_id=ut.development_id and po.amount=ut.last_reported_price and po.source_id=ut.source_id and po.unit_type_id is null;

insert into public.availability_observations(development_id,unit_type_id,availability,reported_quantity,observed_at,source_id,source_url,confidence)
select ut.development_id,ut.id,'available',ut.reported_stock,ut.stock_as_of,ut.source_id,ut.source_url,ut.confidence
from public.development_unit_types ut
where ut.development_id=(select id from public.developments where canonical_key='campina-grande|inspire-itarare-residence-i')
and not exists(select 1 from public.availability_observations a where a.unit_type_id=ut.id and a.source_id=ut.source_id and a.observed_at=ut.stock_as_of);