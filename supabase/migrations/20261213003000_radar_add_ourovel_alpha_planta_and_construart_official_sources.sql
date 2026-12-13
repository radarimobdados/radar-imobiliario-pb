alter table public.discovery_candidates add column if not exists proposed_developer_id uuid references public.developers(id) on delete set null;
alter table public.source_records add column if not exists developer_id uuid references public.developers(id) on delete cascade;
alter table public.evidence_records add column if not exists developer_id uuid references public.developers(id) on delete cascade;
create index if not exists discovery_candidates_developer_idx on public.discovery_candidates(proposed_developer_id) where proposed_developer_id is not null;

insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select v.name,'developer_official_site',v.url,'public_web',v.notes,true,'weekly',v.reliability,v.config::jsonb
from (values
('Ourovel Construções - Site oficial','https://ourovelconstrucoes.com.br/','Portfólio institucional de empreendimentos residenciais e comerciais; fonte primária para projetos e contato.',95,'{"developer":"Ourovel Construções"}'),
('Alpha Construções - Site oficial','https://alphaconstrucoes.com/','Portfólio institucional com lançamentos, obras em andamento e empreendimentos entregues.',95,'{"developer":"Alpha Construções"}'),
('Planta Transformações Urbanas - Site oficial','https://www.plantaevoce.com/','Portfólio institucional e páginas de produto UNI 501 e NÓZ.',95,'{"developer":"Planta Transformações Urbanas"}')
) v(name,url,notes,reliability,config)
where not exists(select 1 from public.data_sources s where s.name=v.name);

insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Construart - Perfil empresarial','business_directory','https://www.cylex.com.br/campina-grande/construart-12936759.html','public_web','Diretório empresarial para contato e endereço; não é fonte de estoque ou disponibilidade.',true,'weekly',45,'{"developer":"Construart","directory_only":true}'::jsonb
where not exists(select 1 from public.data_sources where name='Construart - Perfil empresarial');

insert into public.developers(legal_name,trade_name,cnpj,identity_key,website_url,sales_phone,sales_whatsapp,sales_email,address,notes)
select v.legal_name,v.trade_name,v.cnpj,v.identity_key,v.website,v.phone,v.whatsapp,v.email,v.address,v.notes
from (values
('OUROVEL CONSTRUCOES LTDA','Ourovel Construções','09.024.568/0001-17','cnpj:09024568000117','https://ourovelconstrucoes.com.br/','(83) 3322-7525','(83) 99955-2414','ourovelconstrucoes@hotmail.com','Rua Paulo de Frontin, 368, Centro, Campina Grande/PB','CNPJ e contatos em diretório secundário; telefone/endereço também aparecem no site institucional.'),
('ALPHA CONSTRUCOES LTDA','Alpha Construções','15.674.200/0001-05','cnpj:15674200000105','https://alphaconstrucoes.com/','(83) 99301-9858',null,null,'Rua Dr. Raif Ramalho, 111, Jardim Tavares, Campina Grande/PB','CNPJ e telefone publicados em base empresarial secundária e contato institucional; email compras@alphaconstrucoes.com é canal de compras, não marcado como vendas.'),
('PLANTA TRANSFORMACOES URBANAS (marca comercial)','Planta Transformações Urbanas',null,'brand:planta-transformacoes-urbanas','https://www.plantaevoce.com/','(83) 99103-2141','(83) 99103-2141','atendimento@plantaevoce.com','Rua Inácio Pedro Diniz, 115, 2º andar, Catolé, Campina Grande/PB','Marca criada em 2022 a partir da união de WB Empreendimentos e CCI Engenharia; CNPJ da entidade atual precisa ser confirmado.'),
('CONSTRUART CONSTRUCAO E INCORPORACAO LTDA','Construart','07.989.796/0001-04','cnpj:07989796000104',null,'(83) 3331-4813','(83) 3331-4813','construartpb@hotmail.com','Rua Otacílio Nepomuceno, 100 A, Loja/Sala 28, Catolé, Campina Grande/PB','CNPJ e contatos de diretório empresarial; confirmar canal comercial e vínculo com SPE do Prestige Residence.')
) v(legal_name,trade_name,cnpj,identity_key,website,phone,whatsapp,email,address,notes)
where not exists(select 1 from public.developers d where d.identity_key=v.identity_key);

insert into public.developers(legal_name,trade_name,cnpj,identity_key,notes)
select 'CONCEPT GARDEN INCORPORACAO SPE LTDA','Concept Garden SPE','57.412.091/0002-70','cnpj:57412091000270','SPE associada ao candidato Concept Garden segundo diretório empresarial secundário; vínculo societário e situação cadastral precisam de confirmação na Receita Federal.'
where not exists(select 1 from public.developers where identity_key='cnpj:57412091000270');

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,reviewer_notes)
select m.id,s.id,x.ext,x.nm,x.developer,x.stage,x.address,s.base_url,'needs_validation',x.confidence,x.claims,
'Projeto listado pela própria incorporadora ou documento público. Estoque atual e documentação individual ainda precisam de confirmação.'
from public.municipalities m cross join lateral (values
('Ourovel Construções - Site oficial','leidson-farias-official','Residencial Leidson Farias','Ourovel Construções','under_construction','Avenida Marechal Floriano Peixoto, 2.099, Jardim Tavares',95,jsonb_build_object('official_portfolio',true,'property_type','residential_apartments','sales_stock','not_confirmed')),
('Ourovel Construções - Site oficial','zuhaus-club-official','ZUHAUS Club Residence','Ourovel Construções','under_construction','Rua Jaime Barbosa da Silva, 180, Sandra Cavalcante',95,jsonb_build_object('official_portfolio',true,'towers',3,'floors_per_tower',15,'bedrooms','2 e 3','sales_stock','not_confirmed')),
('Ourovel Construções - Site oficial','mansoes-mirante','Residencial Mansões Mirante','Ourovel Construções','completed','Avenida Engenheiro José Celino Filho, 143, Mirante',90,jsonb_build_object('official_status','delivered','floors',33,'area_m2',260,'suites',4,'parking_spaces',4,'sales_stock','not_confirmed')),
('Ourovel Construções - Site oficial','mandriani-home-business','Mandriani Home & Business','Ourovel Construções','completed',null,90,jsonb_build_object('official_status','delivered','property_type','mixed_use','sales_stock','not_confirmed')),
('Ourovel Construções - Site oficial','wmce-world-medical-center','WMCE World Medical Center','Ourovel Construções','completed',null,90,jsonb_build_object('official_status','delivered','property_type','commercial_medical_offices','floors',22,'commercial_units',176,'parking_spaces',600,'sales_stock','not_confirmed')),
('Alpha Construções - Site oficial','greenville-i','Greenville I','Alpha Construções','unknown',null,85,jsonb_build_object('official_portfolio',true,'program','Minha Casa Minha Vida','sales_stock','not_confirmed')),
('Alpha Construções - Site oficial','alpha-park','Alpha Park','Alpha Construções','unknown',null,85,jsonb_build_object('official_portfolio',true,'program','Minha Casa Minha Vida','sales_stock','not_confirmed')),
('Alpha Construções - Site oficial','beija-flor','Beija-Flor','Alpha Construções','unknown',null,85,jsonb_build_object('official_portfolio',true,'program','Minha Casa Minha Vida','sales_stock','not_confirmed')),
('Alpha Construções - Site oficial','alpha-green','Alpha Green','Alpha Construções','unknown',null,85,jsonb_build_object('official_portfolio',true,'program','Minha Casa Minha Vida','sales_stock','not_confirmed')),
('Alpha Construções - Site oficial','alpha-grey','Alpha Grey','Alpha Construções','unknown',null,85,jsonb_build_object('official_portfolio',true,'program','Minha Casa Minha Vida','sales_stock','not_confirmed')),
('Alpha Construções - Site oficial','alpha-das-malvinas','Alpha das Malvinas','Alpha Construções','unknown',null,85,jsonb_build_object('official_portfolio',true,'program','Minha Casa Minha Vida','sales_stock','not_confirmed')),
('Alpha Construções - Site oficial','alpha-jardins-galante','Alpha Jardins de Galante','Alpha Construções','unknown','Galante, Campina Grande/PB',85,jsonb_build_object('official_portfolio',true,'program','Minha Casa Minha Vida','district','Galante','sales_stock','not_confirmed')),
('Alpha Construções - Site oficial','living-catole','Residencial Living Catolé','Alpha Construções','under_construction','Rua Manoel Alves de Oliveira, s/n, Catolé, Campina Grande/PB',95,jsonb_build_object('source_document','CEHAP Chamamento Público 001/2026','cnpj','15.674.200/0001-05','units',160,'all_units_available_for_commercialization_at_application','2026-07-22','sales_stock_current','not_confirmed')),
('Planta Transformações Urbanas - Site oficial','uni-501','UNI 501','Planta Transformações Urbanas','completed','Rua Arquilino de Souza Guimarães, 501, Jardim Tavares',95,jsonb_build_object('official_status','completed','floors',22,'units',68,'area_range_m2',jsonb_build_array(69,111),'sales_stock','not_confirmed')),
('Planta Transformações Urbanas - Site oficial','noz-official','NÓZ','Planta Transformações Urbanas','under_construction','Rua Aluísio Cunha Lima, 535, Catolé',95,jsonb_build_object('official_portfolio',true,'apartments',45,'lofts',45,'area_range_m2',jsonb_build_array(26,60),'amenities',jsonb_build_array('piscina rooftop','academia panorâmica','espaço gourmet','coworking','pet place'),'sales_stock','not_confirmed')),
('Construart - Perfil empresarial','prestige-residence-official','Prestige Residence','Construart','unknown','Liberdade, Campina Grande/PB',85,jsonb_build_object('developer_cnpj','07.989.796/0001-04','source_type','business_directory','sales_stock','not_confirmed'))
) x(source_name,ext,nm,developer,stage,address,confidence,claims)
join public.data_sources s on s.name=x.source_name
where m.ibge_code='2504009'
and not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_key=x.ext);

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,reviewer_notes)
select m.id,s.id,'living-catole-cehap','Residencial Living Catolé','Alpha Construções','under_construction','Rua Manoel Alves de Oliveira, s/n, Catolé, Campina Grande/PB',
'https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf','needs_validation',95,
jsonb_build_object('cnpj','15.674.200/0001-05','units',160,'document_date','2026-07-22','all_units_available_for_commercialization_at_application',true,'sales_stock_current','not_confirmed'),
'Documento oficial CEHAP informa 160 apartamentos e disponibilidade comercial declarada na data da homologação; estoque atual deve ser reconfirmado.'
from public.municipalities m cross join public.data_sources s
where m.ibge_code='2504009' and s.name='CEHAP-PB - Homologações de empreendimentos 2026'
and not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_key='living-catole-cehap');

update public.discovery_candidates c set proposed_developer_id=d.id
from public.developers d
where c.proposed_developer_id is null
and (lower(c.proposed_developer)=lower(d.trade_name) or lower(c.proposed_developer)=lower(d.legal_name));

update public.discovery_candidates c set proposed_developer_id=d.id
from public.developers d
where c.proposed_developer_id is null and c.raw_claims->>'cnpj'=d.cnpj;

update public.source_records sr set developer_id=c.proposed_developer_id
from public.discovery_candidates c
where sr.candidate_id=c.id and c.proposed_developer_id is not null and sr.developer_id is null;

insert into public.source_records(source_id,external_id,entity_type,candidate_id,developer_id,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at)
select c.source_id,'candidate:'||c.external_key,'development_candidate',c.id,c.proposed_developer_id,c.source_url,
jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'proposed_developer_id',c.proposed_developer_id,'claimed_stage',c.claimed_stage,'claimed_address',c.claimed_address,'raw_claims',c.raw_claims),
md5(jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'proposed_developer_id',c.proposed_developer_id,'claimed_stage',c.claimed_stage,'raw_claims',c.raw_claims)::text),now(),now(),now()
from public.discovery_candidates c
where c.source_id in (select id from public.data_sources where name in ('Ourovel Construções - Site oficial','Alpha Construções - Site oficial','Planta Transformações Urbanas - Site oficial','Construart - Perfil empresarial','CEHAP-PB - Homologações de empreendimentos 2026'))
and not exists(select 1 from public.source_records sr where sr.source_id=c.source_id and sr.external_id='candidate:'||c.external_key);

insert into public.evidence_records(source_id,candidate_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select c.source_id,c.id,c.proposed_developer_id,'discovery_candidate',
jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'claimed_stage',c.claimed_stage,'claimed_address',c.claimed_address,'raw_claims',c.raw_claims),
c.source_url,coalesce(c.confidence,50),now(),true
from public.discovery_candidates c
where c.source_id in (select id from public.data_sources where name in ('Ourovel Construções - Site oficial','Alpha Construções - Site oficial','Planta Transformações Urbanas - Site oficial','Construart - Perfil empresarial','CEHAP-PB - Homologações de empreendimentos 2026'))
and not exists(select 1 from public.evidence_records e where e.candidate_id=c.id and e.field_name='discovery_candidate' and e.is_current=true);