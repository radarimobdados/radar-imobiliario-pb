create table if not exists public.development_candidate_matches(
 id uuid primary key default gen_random_uuid(),candidate_id uuid not null references public.discovery_candidates(id) on delete cascade,
 development_id uuid not null references public.developments(id) on delete cascade,
 match_status text not null default 'proposed' check(match_status in ('proposed','confirmed','rejected')),
 match_method text not null,confidence numeric(5,2) not null default 0 check(confidence>=0 and confidence<=100),
 source_id uuid references public.data_sources(id),evidence jsonb not null default '{}'::jsonb,verified_at timestamptz,
 created_at timestamptz not null default now(),updated_at timestamptz not null default now(),unique(candidate_id)
);
create index if not exists development_candidate_matches_development_idx on public.development_candidate_matches(development_id,match_status);
alter table public.development_candidate_matches enable row level security;
revoke all on public.development_candidate_matches from anon,authenticated;
grant select,insert,update,delete on public.development_candidate_matches to service_role;
with targets(listing_id,development_name,match_method) as (
 values ('24929833-AJAR','Inspire Itararé Residence I','project_name_variant_and_exact_street'),
 ('25156749-AJAR','Life Jardim Tavares Residence','project_name_and_exact_street'),
 ('22021326-FAJN','Trend Residence','exact_project_name_and_street')
), matched as (
 select t.listing_id,t.match_method,d.id development_id,d.name canonical_name,d.address canonical_address,d.developer_id,dev.trade_name developer_name,
  sr.candidate_id,c.candidate_name,c.claimed_address,sr.payload->>'location_claim' detail_address,sr.payload->>'detail_url' detail_url
 from targets t join public.developments d on d.name=t.development_name join public.developers dev on dev.id=d.developer_id
 join public.source_records sr on sr.external_id='kenlo-detail:'||t.listing_id
 join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
 join public.discovery_candidates c on c.id=sr.candidate_id
)
insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at,updated_at)
select candidate_id,development_id,'confirmed',match_method,95,(select id from public.data_sources where base_url='https://portal.kenlo.com.br/empreendimento/'),
 jsonb_build_object('listing_id',listing_id,'candidate_name',candidate_name,'candidate_address',claimed_address,'detail_address',detail_address,
 'canonical_name',canonical_name,'canonical_address',canonical_address,'developer_name',developer_name,'detail_url',detail_url,
 'rationale','Nome do empreendimento e logradouro coincidem com o registro canônico; demais atributos permanecem como alegações da ficha de corretor.'),now(),now()
from matched on conflict(candidate_id) do update set development_id=excluded.development_id,match_status='confirmed',match_method=excluded.match_method,
 confidence=excluded.confidence,source_id=excluded.source_id,evidence=excluded.evidence,verified_at=now(),updated_at=now();
update public.discovery_candidates c set review_status='accepted',proposed_developer_id=d.developer_id,proposed_developer=dev.trade_name,
 raw_claims=coalesce(c.raw_claims,'{}'::jsonb)||jsonb_build_object('matched_development_id',d.id,'candidate_match_status','confirmed','candidate_match_confidence',95)
from public.development_candidate_matches m join public.developments d on d.id=m.development_id
join public.developers dev on dev.id=d.developer_id where c.id=m.candidate_id and m.match_status='confirmed';
with matched as (
 select m.development_id,sr.external_id,sr.source_url,sr.candidate_id,sr.payload
 from public.development_candidate_matches m join public.source_records sr on sr.candidate_id=m.candidate_id
 join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
 where m.match_status='confirmed' and sr.external_id like 'kenlo-detail:%'
), rows as (
 select m.development_id,m.external_id,m.source_url,m.candidate_id,m.payload,x.row_value,x.ord,regexp_replace(m.external_id,'^kenlo-detail:','') listing_id
 from matched m cross join lateral jsonb_array_elements(coalesce(m.payload->'unit_table_rows','[]'::jsonb)) with ordinality as x(row_value,ord)
)
insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,bedrooms,suites,bathrooms,parking_spaces,currency,availability_status,source_id,source_url,confidence,extra_attributes)
select r.development_id,'kenlo:'||r.listing_id||':unit:'||r.ord::text,
 coalesce(nullif(r.row_value->>'unit_type',''),'Unidade')||' - finais '||coalesce(nullif(r.row_value->>'final',''),'?')||
 case when nullif(r.row_value->>'area_usable_m2','') is not null then ' ('||(r.row_value->>'area_usable_m2')||' m²)' else '' end,
 nullif(r.row_value->>'area_usable_m2','')::numeric,nullif(r.row_value->>'bedrooms','')::numeric::integer,
 nullif(r.row_value->>'suites','')::numeric::integer,nullif(r.row_value->>'bathrooms','')::numeric::integer,nullif(r.row_value->>'parking','')::numeric::integer,
 'BRL','unknown',(select id from public.data_sources where base_url='https://portal.kenlo.com.br/empreendimento/'),r.source_url,70,
 jsonb_build_object('floor',r.row_value->>'floor','final',r.row_value->>'final','area_gross_m2',r.row_value->>'area_gross_m2',
 'listing_id',r.listing_id,'candidate_id',r.candidate_id,'broker_reported',true,'source_disclaimer',r.payload->'source_disclaimer',
 'address_claim',r.payload->>'location_claim','availability_not_confirmed',true,'unit_table_row',r.row_value)
from rows r where nullif(r.row_value->>'area_usable_m2','') is not null
on conflict(development_id,external_reference) do update set unit_type_name=excluded.unit_type_name,area_m2=excluded.area_m2,bedrooms=excluded.bedrooms,
 suites=excluded.suites,bathrooms=excluded.bathrooms,parking_spaces=excluded.parking_spaces,source_id=excluded.source_id,source_url=excluded.source_url,
 confidence=excluded.confidence,extra_attributes=excluded.extra_attributes,updated_at=now();
