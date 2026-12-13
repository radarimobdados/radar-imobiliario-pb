create table if not exists public.discovery_candidates (
  id uuid primary key default gen_random_uuid(),
  municipality_id uuid not null references public.municipalities(id),
  source_id uuid not null references public.data_sources(id),
  external_key text not null,
  candidate_name text not null,
  proposed_developer text,
  claimed_stage text,
  claimed_address text,
  source_url text not null,
  first_discovered_at timestamptz not null default now(),
  last_seen_at timestamptz not null default now(),
  review_status text not null default 'needs_validation'
    check (review_status in ('needs_validation','validating','accepted','rejected','duplicate')),
  confidence numeric(5,2) check (confidence between 0 and 100),
  raw_claims jsonb not null default '{}'::jsonb,
  canonical_development_id uuid references public.developments(id),
  reviewer_notes text,
  unique(source_id,external_key)
);
create index if not exists discovery_candidates_status_idx on public.discovery_candidates(review_status);
alter table public.discovery_candidates enable row level security;
grant all on public.discovery_candidates to service_role;

insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,reliability_score)
values
('Prefeitura de Campina Grande - Licenciamento e Habite-se','official_government','https://campinagrande.pb.gov.br/servicos/habite-se/','public_web','Serviço municipal de habite-se; protocolo e trâmite pelo 1Doc. Acesso a processos individuais pode exigir solicitação/autorização.',90),
('CEHAP-PB - Homologações de empreendimentos 2026','official_government','https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf','public_document','Documento oficial com empreendimentos habitacionais selecionados; não comprova por si só estoque disponível para venda.',95),
('Fabiano Porto - Catálogo de lançamentos Campina Grande','broker_listing','https://fabianoportocorretor.com.br/lancamentos','public_web','Catálogo comercial secundário; preços e unidades sujeitos a confirmação com construtora.',55),
('CNPJDato - CNAE 4110-7/00 Campina Grande','business_directory','https://cnpjdato.com/municipio/pb/campina-grande/cnae/4110700','public_web','Diretório secundário para descoberta de incorporadoras; confirmar CNPJ e vínculo com empreendimento em fonte oficial.',45),
('OpenStreetMap Overpass API','geospatial_open_data','https://overpass-api.de/api/interpreter','public_api','Pontos de interesse e equipamentos urbanos; respeitar política de uso e atribuição ODbL.',80)
on conflict(name) do update set base_url=excluded.base_url,coverage_notes=excluded.coverage_notes,reliability_score=excluded.reliability_score,updated_at=now();

with src as (
 select id from public.data_sources where name='CEHAP-PB - Homologações de empreendimentos 2026'
), mun as (select id from public.municipalities where ibge_code='2504009')
insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_address,source_url,confidence,raw_claims)
select mun.id,src.id,v.external_key,v.candidate_name,v.developer,v.address,
'https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf',85,v.claims::jsonb
from src,mun,(values
('cehap-vibe-01','Condomínio Residencial Vibe 01','LMF Construções SPE Ltda','Rua Engenheiro Lourival Andrade, 1805, Dinamérica, Campina Grande/PB','{"cnpj":"59.666.035/0001-07","units_declared":216,"document":"Homologações CEHAP 2026","status":"selected_for_agreement","not_proof_of_sale_inventory":true}'),
('cehap-campina-residence-club-ii','Campina Residence Club II','Construtora Rocha Cavalcante Ltda','Rua Geógrafo Milton Almeida dos Santos, s/n, Aluízio Campos, Campina Grande/PB','{"cnpj":"09.323.098/0001-92","units_declared":560,"document":"Homologações CEHAP 2026","status":"selected_for_agreement","not_proof_of_sale_inventory":true}'),
('cehap-inspire-itarare-i','Inspire Itararé Residence I','Plano Incorporações Ltda','Rua José Maria Filho, 1069, Jardim Itararé, Campina Grande/PB','{"cnpj":"33.957.708/0001-94","units_declared":256,"document":"Homologações CEHAP 2026","status":"selected_for_agreement","not_proof_of_sale_inventory":true}')
) as v(external_key,candidate_name,developer,address,claims)
on conflict(source_id,external_key) do update set candidate_name=excluded.candidate_name,proposed_developer=excluded.proposed_developer,claimed_address=excluded.claimed_address,raw_claims=excluded.raw_claims,last_seen_at=now();

with src as (
 select id from public.data_sources where name='Fabiano Porto - Catálogo de lançamentos Campina Grande'
), mun as (select id from public.municipalities where ibge_code='2504009')
insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,claimed_address,source_url,confidence,raw_claims)
select mun.id,src.id,v.external_key,v.name,v.developer,v.stage,v.neighborhood,
'https://fabianoportocorretor.com.br/lancamentos',v.confidence,v.claims::jsonb
from src,mun,(values
('zuhaus-club-residence','ZUHAUS Club Residence','Ourovel Construções','under_construction','Catolé',65,'{"claimed_area_m2":"64.94-111.51","claimed_bedrooms":"2-3","claimed_parking":"2","advertised_from_brl":519520,"availability_requires_confirmation":true}'),
('residencial-leidson-farias','Residencial Leidson Farias','Ourovel Construções','launch','Jardim Tavares',60,'{"claimed_area_m2":"136-189","claimed_suites":"3-4","claimed_towers":2,"claimed_floors_per_tower":33,"advertised_from_brl":1075600,"availability_requires_confirmation":true}'),
('concept-garden','Concept Garden','Alpha Construções','launch','Catolé',65,'{"claimed_types":"studios, 2 e 3 quartos e coberturas","claimed_amenities":"rooftop com piscina aquecida","advertised_from_brl":231500,"availability_requires_confirmation":true}'),
('prestige-residence','Prestige Residence','Construart','under_construction','Liberdade',60,'{"claimed_delivery":"mar/2027","claimed_units_remaining":3,"advertised_from_brl":212231,"availability_requires_confirmation":true}'),
('mirante-da-serra','Mirante da Serra','Colinas Engenharia','under_construction','Dinamérica',55,'{"claimed_type":"2 quartos com varanda","advertised_from_brl":212240,"availability_requires_confirmation":true}'),
('noz','NÓZ','Planta Empreendimentos','launch','Catolé',50,'{"claimed_types":"lofts e apartamentos","advertised_from_brl":189099,"availability_requires_confirmation":true}'),
('vitta-sudoeste-21','Vitta Sudoeste 21','RL Construções','launch','Três Irmãs e Portal Sudoeste',55,'{"claimed_types":"Tipo A, Tipo B, Tipo C","advertised_from_brl":175000,"availability_requires_confirmation":true}'),
('alpha-das-figueiras','Alpha das Figueiras','Alpha Construções','launch','Acácio Figueiredo',60,'{"claimed_area_m2":42,"claimed_bedrooms":2,"claimed_suites":1,"advertised_from_brl":189000,"availability_requires_confirmation":true}')
) as v(external_key,name,developer,stage,neighborhood,confidence,claims)
on conflict(source_id,external_key) do update set candidate_name=excluded.candidate_name,proposed_developer=excluded.proposed_developer,claimed_stage=excluded.claimed_stage,claimed_address=excluded.claimed_address,raw_claims=excluded.raw_claims,last_seen_at=now();
