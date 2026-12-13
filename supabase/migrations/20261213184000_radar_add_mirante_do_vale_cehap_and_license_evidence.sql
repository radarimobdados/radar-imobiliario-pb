
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
values
('Colinas Engenharia - Mirante do Vale official detail','developer_official_site','https://colinasengenharia.com.br/empreendimento/mirante-do-vale/','public_web',
'Página oficial: vendas abertas, lançamento em Dinamérica, 2 quartos, R-8-117.931 e subsídio CEHAP.',true,'weekly',98,
'{"municipality":"Campina Grande","project":"Mirante do Vale","role":"primary_project_detail"}'::jsonb),
('Diário Oficial da Paraíba - Termo de Ajuste Mirante do Vale CEHAP 2026','official_government',
'https://auniao.pb.gov.br/servicos/doe/2026/maio/diario-oficial-01-05-2026-portal.pdf#page=50','public_document',
'Termo de Ajuste de 29/04/2026 para disponibilização de 384 unidades do Mirante do Vale à CEHAP.',true,'weekly',99,
'{"municipality":"Campina Grande","project":"Mirante do Vale","document_date":"2026-04-29","document_role":"government_housing_agreement"}'::jsonb),
('Prefeitura de Campina Grande - Licença Ambiental Mirante do Vale 002/2026','municipal_official_document',
'https://campinagrande.pb.gov.br/wp-content/uploads/2026/05/SEPARATA-DO-SEMANARIO-OFICIAL-11-DE-MAIO-DE-2026-EDICAO-Na-02.pdf#page=11','public_document',
'Licença de Alteração 002/2026 para construção de condomínio residencial vertical multifamiliar, área construída 20.873,96 m², CNPJ 64.464.606/0001-60.',true,'weekly',99,
'{"municipality":"Campina Grande","project":"Mirante do Vale","license_number":"002/2026","document_date":"2026-05-05"}'::jsonb)
on conflict(name) do update set base_url=excluded.base_url,source_type=excluded.source_type,enabled=true,
 access_method=excluded.access_method,coverage_notes=excluded.coverage_notes,collection_frequency='weekly',
 reliability_score=excluded.reliability_score,configuration=excluded.configuration,updated_at=now();

insert into public.developers(legal_name,trade_name,cnpj,website_url,sales_phone,sales_email,address,notes,identity_key)
values('MIRANTE DO VALE EMPREENDIMENTOS IMOBILIARIOS SPE LTDA','Mirante do Vale Empreendimentos Imobiliário',
 '64.464.606/0001-60','https://colinasengenharia.com.br/','(83) 2157-9038','contato@colinasengenharia.com',
 'Avenida Marechal Floriano Peixoto, 1450, Sala 02, Santo Antônio, Campina Grande/PB',
 'SPE do empreendimento Mirante do Vale; Colinas Engenharia Ltda e CR Construções e Incorporações Imobiliárias Ltda aparecem no quadro societário público.',
 'cnpj:64464606000160')
on conflict(identity_key) do update set legal_name=excluded.legal_name,trade_name=excluded.trade_name,website_url=excluded.website_url,
 sales_phone=excluded.sales_phone,sales_email=excluded.sales_email,address=excluded.address,notes=excluded.notes,updated_at=now();

insert into public.developers(legal_name,trade_name,cnpj,website_url,sales_phone,sales_email,address,notes,identity_key)
select 'MIRANTE DO VALE EMPREENDIMENTOS IMOBILIARIOS SPE LTDA','Residencial Mirante do Vale',
 '64.464.606/0002-41','https://colinasengenharia.com.br/','(83) 2157-9038','contato@colinasengenharia.com',
 'Rua Argemiro Cândido do Nascimento, 551, Dinamérica, Campina Grande/PB',
 'Filial do CNPJ da SPE, cadastrada com nome fantasia Residencial Mirante do Vale. Endereço de filial compatível com o licenciamento municipal.',
 'cnpj:64464606000241'
on conflict(identity_key) do update set legal_name=excluded.legal_name,trade_name=excluded.trade_name,website_url=excluded.website_url,
 sales_phone=excluded.sales_phone,sales_email=excluded.sales_email,address=excluded.address,notes=excluded.notes,updated_at=now();

insert into public.developer_relationships(child_developer_id,parent_developer_id,relationship_type,relationship_status,confidence,evidence,created_at,updated_at)
select child.id,parent.id,'BRANCH_OF','confirmed',98,
 jsonb_build_object('basis','CNPJ establishment relationship 64.464.606/0002-41 is a branch of the Mirante do Vale SPE 64.464.606/0001-60.',
  'qsa','Colinas Engenharia Ltda and CR Construções e Incorporações Imobiliárias Ltda are listed as shareholders of the SPE.'),
 now(),now()
from public.developers child,public.developers parent
where child.identity_key='cnpj:64464606000241' and parent.identity_key='cnpj:64464606000160'
on conflict(child_developer_id,parent_developer_id,relationship_type) do update set
 relationship_status='confirmed',confidence=98,evidence=excluded.evidence,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,total_units,registry_number,verification_status,last_verified_at,
 primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Mirante do Vale','mirantedovale','residential',array['apartment'],'available','under_construction',
 'Rua Argemiro Cândido do Nascimento, 551, Dinamérica, Campina Grande/PB','Dinamérica','Campina Grande','PB',
 384,'R-8-117.931','partially_verified',now(),s.id,99,'campina-grande|mirantedovale',false,
 jsonb_build_object('official_sales_status','Vendas Abertas','official_typology','2 quartos',
  'cehap_units',384,'cehap_agreement_date','2026-04-29','municipal_environmental_license','002/2026',
  'licensed_built_area_m2',20873.96,'license_issue_date','2026-05-05',
  'cehap_program','Disponibilização de unidades para inscritos no cadastro da CEHAP',
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:64464606000241'
join public.data_sources s on s.name='Colinas Engenharia - Mirante do Vale official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=excluded.address,neighborhood=excluded.neighborhood,total_units=coalesce(public.developments.total_units,excluded.total_units),
 sales_status='available',construction_stage='under_construction',
 registry_number=coalesce(public.developments.registry_number,excluded.registry_number),
 verification_status='partially_verified',last_verified_at=now(),primary_source_id=excluded.primary_source_id,
 source_confidence=99,extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.development_unit_types(development_id,external_reference,unit_type_name,bedrooms,availability_status,
 source_id,source_url,confidence,extra_attributes,updated_at)
select d.id,'mirante-do-vale:2q','Apartamento 2 quartos',2,'unknown',s.id,s.base_url,98,
 jsonb_build_object('area_not_published','true','official_typology','2 Quartos'),now()
from public.developments d join public.data_sources s on s.name='Colinas Engenharia - Mirante do Vale official detail'
where d.canonical_key='campina-grande|mirantedovale'
on conflict(development_id,external_reference) do update set unit_type_name=excluded.unit_type_name,
 bedrooms=excluded.bedrooms,source_id=excluded.source_id,source_url=excluded.source_url,confidence=98,
 extra_attributes=excluded.extra_attributes,updated_at=now();

insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,'available',now(),s.id,s.base_url,95,
 jsonb_build_object('official_claim','Vendas Abertas','cehap_subsidy_up_to_brl',28000,
  'unit_level_stock','not_published','sales_note','Eligibility and subsidy depend on CEHAP and financing rules.')
from public.developments d join public.data_sources s on s.name='Colinas Engenharia - Mirante do Vale official detail'
where d.canonical_key='campina-grande|mirantedovale'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at>now()-interval '1 day');

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,d.developer_id,'incorporation_registry',
 jsonb_build_object('registry_number','R-8-117.931','published_by_developer',true,'sales_status','Vendas Abertas',
  'project_location','Dinamérica, Campina Grande/PB','typology','2 quartos','cehap_subsidy_up_to_brl',28000),
 s.base_url,98,now(),true
from public.data_sources s,public.developments d
where s.name='Colinas Engenharia - Mirante do Vale official detail' and d.canonical_key='campina-grande|mirantedovale'
and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='incorporation_registry' and e.is_current=true);

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,d.developer_id,'cehap_term_of_adjustment',
 jsonb_build_object('document_date','2026-04-29','units',384,'purpose','Disponibilização de unidades habitacionais para inscritos no cadastro da CEHAP',
  'company','Mirante do Vale Empreendimentos Imobiliários SPE Ltda','cnpj','64.464.606/0001-60'),
 s.base_url,99,now(),true
from public.data_sources s,public.developments d
where s.name='Diário Oficial da Paraíba - Termo de Ajuste Mirante do Vale CEHAP 2026'
 and d.canonical_key='campina-grande|mirantedovale'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='cehap_term_of_adjustment' and e.is_current=true);

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,d.developer_id,'municipal_environmental_license',
 jsonb_build_object('license_number','002/2026','issued_on','2026-05-05','validity_days',1461,
  'licensed_activity','Construção de condomínio residencial vertical multifamiliar',
  'built_area_m2',20873.96,'license_address','Rua Argemiro Cândido do Nascimento, s/n, Dinamérica, Campina Grande/PB',
  'cnpj','64.464.606/0001-60'),
 s.base_url,99,now(),true
from public.data_sources s,public.developments d
where s.name='Prefeitura de Campina Grande - Licença Ambiental Mirante do Vale 002/2026'
 and d.canonical_key='campina-grande|mirantedovale'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='municipal_environmental_license' and e.is_current=true);

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,proposed_developer_id,
 claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,canonical_development_id,reviewer_notes)
select m.id,s.id,'official:mirantedovale','Mirante do Vale',dev.trade_name,dev.id,'under_construction',
 'Rua Argemiro Cândido do Nascimento, 551, Dinamérica, Campina Grande/PB',s.base_url,'accepted',98,
 jsonb_build_object('official_registry_number','R-8-117.931','cehap_units',384,'municipal_license','002/2026',
  'official_sales_status','Vendas Abertas','cehap_subsidy_up_to_brl',28000),
 d.id,'Identidade e status comercial publicados pela Colinas; 384 unidades e licenciamento municipal corroborados por Diário Oficial e Semanário Oficial.'
from public.municipalities m
join public.data_sources s on s.name='Colinas Engenharia - Mirante do Vale official detail'
join public.developments d on d.canonical_key='campina-grande|mirantedovale'
join public.developers dev on dev.id=d.developer_id
where m.ibge_code='2504009'
on conflict(source_id,external_key) do update set candidate_name=excluded.candidate_name,proposed_developer=excluded.proposed_developer,
 proposed_developer_id=excluded.proposed_developer_id,claimed_stage=excluded.claimed_stage,claimed_address=excluded.claimed_address,
 source_url=excluded.source_url,review_status='accepted',confidence=98,raw_claims=excluded.raw_claims,
 canonical_development_id=excluded.canonical_development_id,reviewer_notes=excluded.reviewer_notes,last_seen_at=now();

insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at)
select c.id,d.id,'confirmed','official_developer_site_government_and_municipal_license',99,c.source_id,
 jsonb_build_object('official_page',c.source_url,'registry_number','R-8-117.931','cehap_units',384,
  'municipal_license','002/2026','limitations','CEHAP units are for eligible applicants; current individual unit stock and price not published.'),
 now()
from public.discovery_candidates c join public.developments d on d.canonical_key='campina-grande|mirantedovale'
where c.external_key='official:mirantedovale'
on conflict(candidate_id) do update set development_id=excluded.development_id,match_status='confirmed',
 match_method=excluded.match_method,confidence=99,source_id=excluded.source_id,evidence=excluded.evidence,verified_at=now(),updated_at=now();

update public.data_sources set last_success_at=null,last_attempt_at=null,updated_at=now()
where name='BrasilAPI - Consulta CNPJ (agregador público)';
