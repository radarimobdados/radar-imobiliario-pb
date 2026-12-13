
-- New detail sources: all are Campina Grande-only and will be refreshed by the weekly property discovery job.
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
values
('Colinas Engenharia - Mirante da Serra official detail','developer_official_site','https://colinasengenharia.com.br/empreendimento/mirante-da-serra/','public_web','Página oficial com endereço, vendas abertas, estágio de obra e registro R-3-193407.',true,'weekly',98,'{"municipality":"Campina Grande","project":"Mirante da Serra","role":"primary_project_detail"}'::jsonb),
('Fabiano Porto - Mirante da Serra current pricing','broker_listing','https://fabianoportocorretor.com.br/lancamentos/mirante-da-serra-campina-grande','public_web','Página de corretor com tabela de 06/12/2026, preço inicial, tipologias e previsão de entrega; confirmar disponibilidade com a construtora.',true,'weekly',85,'{"municipality":"Campina Grande","project":"Mirante da Serra","role":"broker_pricing"}'::jsonb),
('Planta Empreendimentos - NÓZ official detail','developer_official_site','https://www.plantaevoce.com/produtos/noz','public_web','Página oficial com endereço, 90 unidades, andamento de obra, plantas e contato comercial.',true,'weekly',98,'{"municipality":"Campina Grande","project":"NÓZ","role":"primary_project_detail"}'::jsonb),
('Fabiano Porto - NÓZ current listing detail','broker_listing','https://fabianoportocorretor.com.br/lancamentos/noz-campina-grande','public_web','Página de corretor com tipologias e tabela datada de 25/09; preços históricos até nova confirmação.',true,'weekly',80,'{"municipality":"Campina Grande","project":"NÓZ","role":"broker_pricing"}'::jsonb),
('Ourovel - ZUHAUS Club Residence official detail','developer_official_site','https://ourovelconstrucoes.com.br/empreendimentos/zuhaus_club_residence','public_web','Página oficial com torres, pavimentos, sete plantas, áreas e lazer.',true,'weekly',98,'{"municipality":"Campina Grande","project":"ZUHAUS Club Residence","role":"primary_project_detail"}'::jsonb),
('Ourovel - Residencial Leidson Farias official detail','developer_official_site','https://www.ourovelconstrucoes.com.br/empreendimentos/residencial_leidson_farias','public_web','Página oficial com duas torres, 33 pavimentos, tipologias, áreas e itens de lazer.',true,'weekly',98,'{"municipality":"Campina Grande","project":"Residencial Leidson Farias","role":"primary_project_detail"}'::jsonb),
('Fabiano Porto - Prestige Residence current unit table','broker_listing','https://fabianoportocorretor.com.br/lancamentos/prestige-residence-campina-grande','public_web','Tabela de 01/12/2026 com três unidades individualizadas, preços, áreas e previsão de entrega março de 2027.',true,'weekly',90,'{"municipality":"Campina Grande","project":"Prestige Residence","role":"broker_unit_inventory"}'::jsonb),
('RL Construções - Linktree official contact','developer_official_site','https://linktr.ee/rlconstrucoes_','public_web','Canal oficial da RL Construções com contatos de atendimento geral e Vitta 37.',true,'weekly',95,'{"municipality":"Campina Grande","developer":"RL Construções","role":"official_sales_contact"}'::jsonb)
on conflict(name) do update set base_url=excluded.base_url,source_type=excluded.source_type,enabled=true,
 access_method=excluded.access_method,coverage_notes=excluded.coverage_notes,collection_frequency='weekly',
 reliability_score=excluded.reliability_score,configuration=excluded.configuration,updated_at=now();

-- Developer group and SPE records.
insert into public.developers(legal_name,trade_name,cnpj,website_url,sales_phone,sales_whatsapp,address,notes,identity_key)
values('RL CONSTRUCAO LTDA','RL Construções','12.229.457/0001-51','https://linktr.ee/rlconstrucoes_',
 '(83) 98152-7070','(83) 98152-7070','R. Quebra Quilos, 47, Centro, Campina Grande/PB',
 'Contato comercial publicado no Linktree oficial da RL Construções. Vitta 37 SPE aparece no quadro societário como investida/participada; confirmar canal comercial específico do empreendimento.',
 'cnpj:12229457000151')
on conflict(identity_key) do update set legal_name=excluded.legal_name,trade_name=excluded.trade_name,
 website_url=excluded.website_url,sales_phone=excluded.sales_phone,sales_whatsapp=excluded.sales_whatsapp,
 address=excluded.address,notes=excluded.notes,updated_at=now();

insert into public.developers(legal_name,trade_name,cnpj,website_url,sales_phone,sales_whatsapp,sales_email,notes,identity_key)
select 'CONSTRUART CONSTRUCAO E INCORPORACAO LTDA','Prestige Residence','07.989.796/0004-49',
 null,dev.sales_phone,dev.sales_whatsapp,dev.sales_email,
 'Estabelecimento filial associado ao empreendimento Prestige Residence; contato comercial herdado do cadastro da Construart matriz e deve ser confirmado para atendimento específico.',
 'cnpj:07989796000449'
from public.developers dev where dev.identity_key='cnpj:07989796000104'
on conflict(identity_key) do update set legal_name=excluded.legal_name,trade_name=excluded.trade_name,
 sales_phone=coalesce(excluded.sales_phone,public.developers.sales_phone),
 sales_whatsapp=coalesce(excluded.sales_whatsapp,public.developers.sales_whatsapp),
 sales_email=coalesce(excluded.sales_email,public.developers.sales_email),notes=excluded.notes,updated_at=now();

update public.developers
set website_url='https://linktr.ee/rlconstrucoes_',sales_phone='(83) 98138-7070',
 sales_whatsapp='(83) 98138-7070',address='R. Quebra Quilos, 47, Centro, Campina Grande/PB',
 notes=coalesce(notes,'')||' Contato específico Vitta 37 publicado no Linktree oficial da RL Construções.',
 updated_at=now()
where identity_key='cnpj:56147471000424';

update public.developers
set sales_phone=coalesce(sales_phone,'(83) 2157-9038'),sales_email=coalesce(sales_email,'comercial@colinasengenharia.com'),
 website_url='https://colinasengenharia.com.br/',updated_at=now()
where identity_key='cnpj:65355036000133';

insert into public.developer_relationships(child_developer_id,parent_developer_id,relationship_type,relationship_status,confidence,evidence,created_at,updated_at)
select child.id,parent.id,'HAS_SHAREHOLDER','confirmed',95,
 jsonb_build_object('basis','RL Construção Ltda appears as shareholder in the CNPJ QSA for Vitta 37 Construções SPE.',
 'official_contact_source','https://linktr.ee/rlconstrucoes_','shareholder_cnpj','12.229.457/0001-51'),
 now(),now()
from public.developers child,public.developers parent
where child.identity_key='cnpj:56147471000424' and parent.identity_key='cnpj:12229457000151'
on conflict(child_developer_id,parent_developer_id,relationship_type) do update set
 relationship_status='confirmed',confidence=95,evidence=excluded.evidence,updated_at=now();

insert into public.developer_relationships(child_developer_id,parent_developer_id,relationship_type,relationship_status,confidence,evidence,created_at,updated_at)
select child.id,parent.id,'BRANCH_OF','confirmed',98,
 jsonb_build_object('basis','CNPJ establishment record identifies Prestige Residence as a branch of Construart Construção e Incorporação Ltda.',
 'cnpj_branch','07.989.796/0004-49','cnpj_matrix','07.989.796/0001-04'),
 now(),now()
from public.developers child,public.developers parent
where child.identity_key='cnpj:07989796000449' and parent.identity_key='cnpj:07989796000104'
on conflict(child_developer_id,parent_developer_id,relationship_type) do update set
 relationship_status='confirmed',confidence=98,evidence=excluded.evidence,updated_at=now();

-- Canonical project records. Sales status is kept conservative unless a source explicitly reports open sales or named available units.
insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,construction_progress,address,neighborhood,city,state_code,total_towers,total_units,floors_per_tower,
 estimated_delivery_date,registry_number,verification_status,last_verified_at,primary_source_id,source_confidence,
 canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Mirante da Serra','mirantedaserra','residential',array['apartment'],'available',
 'under_construction',null,'Maria da Guia Pires Pina, 448, Dinamérica, Campina Grande, PB, Brazil','Dinamérica',
 'Campina Grande','PB',null,384,null,'2028-12-01','R-3-193407','partially_verified',now(),s.id,98,
 'campina-grande|mirantedaserra',false,
 jsonb_build_object('official_sales_status','Vendas Abertas','cehap_homologated_units',384,
  'cehap_alternative_address','Rua Argemiro Cândido do Nascimento, 551, Dinamérica, Campina Grande/PB',
  'delivery_estimate_source','broker_table_2026-12-06','publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:65355036000133'
join public.data_sources s on s.name='Colinas Engenharia - Mirante da Serra official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set
 developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=coalesce(public.developments.address,excluded.address),
 total_units=coalesce(public.developments.total_units,excluded.total_units),
 construction_stage=excluded.construction_stage,sales_status=excluded.sales_status,
 estimated_delivery_date=coalesce(public.developments.estimated_delivery_date,excluded.estimated_delivery_date),
 registry_number=coalesce(public.developments.registry_number,excluded.registry_number),
 verification_status='partially_verified',last_verified_at=now(),
 primary_source_id=excluded.primary_source_id,source_confidence=greatest(coalesce(public.developments.source_confidence,0),excluded.source_confidence),
 extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,construction_progress,address,neighborhood,city,state_code,total_units,verification_status,last_verified_at,
 primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'NÓZ','noz','residential',array['apartment','loft'],'unknown','under_construction',24.8,
 'Rua Aluísio Cunha Lima, 535, Catolé, Campina Grande, PB, Brazil','Catolé','Campina Grande','PB',90,
 'partially_verified',now(),s.id,98,'campina-grande|noz',false,
 jsonb_build_object('official_unit_mix',jsonb_build_object('apartments',45,'lofts',45),
  'advertised_area_range_m2',jsonb_build_array(26,60),'construction_progress_observed_percent',24.8,
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='brand:planta-transformacoes-urbanas'
join public.data_sources s on s.name='Planta Empreendimentos - NÓZ official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=coalesce(public.developments.address,excluded.address),total_units=coalesce(public.developments.total_units,excluded.total_units),
 construction_stage=excluded.construction_stage,construction_progress=excluded.construction_progress,
 verification_status='partially_verified',last_verified_at=now(),primary_source_id=excluded.primary_source_id,
 source_confidence=greatest(coalesce(public.developments.source_confidence,0),excluded.source_confidence),
 extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,total_towers,total_units,floors_per_tower,
 verification_status,last_verified_at,primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'ZUHAUS Club Residence','zuhausclubresidence','residential',array['apartment'],'unknown',
 'under_construction','Rua Jaime Barbosa da Silva, Catolé, Campina Grande, PB, Brazil','Catolé',
 'Campina Grande','PB',3,null,15,'partially_verified',now(),s.id,98,'campina-grande|zuhausclubresidence',false,
 jsonb_build_object('official_floorplan_count',7,'official_bedroom_range','2 a 3','parking_spaces_per_unit',2,
  'official_amenities_source','Ourovel official page','publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:09024568000117'
join public.data_sources s on s.name='Ourovel - ZUHAUS Club Residence official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=coalesce(public.developments.address,excluded.address),total_towers=coalesce(public.developments.total_towers,excluded.total_towers),
 floors_per_tower=coalesce(public.developments.floors_per_tower,excluded.floors_per_tower),
 verification_status='partially_verified',last_verified_at=now(),primary_source_id=excluded.primary_source_id,
 source_confidence=greatest(coalesce(public.developments.source_confidence,0),excluded.source_confidence),
 extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,total_towers,floors_per_tower,verification_status,last_verified_at,
 primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Residencial Leidson Farias','residencialleidsonfarias','residential',array['apartment'],'unknown',
 'launch','Avenida Marechal Floriano Peixoto, Jardim Tavares, Campina Grande, PB, Brazil','Jardim Tavares',
 'Campina Grande','PB',2,33,'partially_verified',now(),s.id,98,'campina-grande|residencialleidsonfarias',false,
 jsonb_build_object('official_towers',2,'official_floors_per_tower',33,'typical_floors',32,
  'apartments_per_typical_floor',2,'common_areas_claimed','mais de 20 itens de lazer e convivência',
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:09024568000117'
join public.data_sources s on s.name='Ourovel - Residencial Leidson Farias official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=coalesce(public.developments.address,excluded.address),total_towers=coalesce(public.developments.total_towers,excluded.total_towers),
 floors_per_tower=coalesce(public.developments.floors_per_tower,excluded.floors_per_tower),
 verification_status='partially_verified',last_verified_at=now(),primary_source_id=excluded.primary_source_id,
 source_confidence=greatest(coalesce(public.developments.source_confidence,0),excluded.source_confidence),
 extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,total_units,estimated_delivery_date,registry_number,
 verification_status,last_verified_at,primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Prestige Residence','prestigeresidence','residential',array['apartment'],'limited',
 'under_construction','Rua Acre, 650, Liberdade, Campina Grande, PB, Brazil','Liberdade',
 'Campina Grande','PB',21,'2027-03-01','R-6-70.839','partially_verified','2026-12-01T12:00:00-03'::timestamptz,
 null,90,'campina-grande|prestigeresidence',false,
 jsonb_build_object('broker_reported_available_units',3,'availability_observed_date','2026-12-01',
  'registry_number_status','reported_unverified','unit_table_source','Fabiano Porto 2026-12-01',
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:07989796000449'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=coalesce(public.developments.address,excluded.address),total_units=coalesce(public.developments.total_units,excluded.total_units),
 sales_status='limited',construction_stage='under_construction',
 estimated_delivery_date=coalesce(public.developments.estimated_delivery_date,excluded.estimated_delivery_date),
 registry_number=coalesce(public.developments.registry_number,excluded.registry_number),
 verification_status='partially_verified',last_verified_at=greatest(coalesce(public.developments.last_verified_at,excluded.last_verified_at),excluded.last_verified_at),
 source_confidence=greatest(coalesce(public.developments.source_confidence,0),excluded.source_confidence),
 extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

-- Vitta Sudoeste 21: update the developer relationship and retain current broker-reported price without claiming unit-specific stock.
update public.developments
set developer_id=(select id from public.developers where identity_key='cnpj:56147471000424'),
 sales_status='available',construction_stage='under_construction',
 estimated_delivery_date=coalesce(estimated_delivery_date,'2027-01-01'),
 verification_status='partially_verified',last_verified_at=now(),
 extra_attributes=extra_attributes||jsonb_build_object('current_broker_offer','A partir de R$ 175.000; oferta sujeita a confirmação',
  'availability_disclaimer','Corretor não confirma unidade específica disponível; estoque deve ser confirmado com RL Construções.'),
 updated_at=now()
where canonical_key='campina-grande|vittasudoeste21';

-- Alpha das Figueiras: official Alpha portfolio plus CEHAP homologation; no current inventory claim.
update public.developments
set developer_id=(select id from public.developers where identity_key='cnpj:15674200000105'),
 total_units=coalesce(total_units,144),construction_stage='launch',
 verification_status='partially_verified',last_verified_at=now(),
 extra_attributes=extra_attributes||jsonb_build_object('cehap_homologated_units',144,
  'sales_availability','not_confirmed','broker_reported_typology','2 quartos com suíte e varanda; 42 m²'),
 updated_at=now()
where canonical_key='campina-grande|alphadasfigueiras';

-- Unit typologies from official or broker project pages.
insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,area_min_m2,area_max_m2,
 bedrooms,suites,bathrooms,parking_spaces,availability_status,source_id,source_url,confidence,extra_attributes,updated_at)
select d.id,x.ref,x.name,x.area,x.area_min,x.area_max,x.bedrooms,x.suites,x.bathrooms,x.parking,'unknown',s.id,s.base_url,x.confidence,x.attrs,now()
from (values
 ('campina-grande|mirantedaserra','mirante:43.28','Apartamento 2 quartos com suíte - planta 43,28 m²',43.28::numeric,43.28::numeric,43.28::numeric,2,1,1::numeric,null::integer,85::numeric,'{"source":"broker_detail_2026-12-06"}'::jsonb,'Fabiano Porto - Mirante da Serra current pricing'),
 ('campina-grande|mirantedaserra','mirante:43.77','Apartamento 2 quartos com suíte - planta 43,77 m²',43.77,43.77,43.77,2,1,1,null,85,'{"source":"broker_detail_2026-12-06"}'::jsonb,'Fabiano Porto - Mirante da Serra current pricing'),
 ('campina-grande|noz','noz:residential-range','Apartamento/loft - faixa geral oficial',null,26,60,null,null,null,null,98,'{"official_mix":{"apartments":45,"lofts":45},"no_type_specific_area_split":true}'::jsonb,'Planta Empreendimentos - NÓZ official detail'),
 ('campina-grande|zuhausclubresidence','zuhaus:64.94','Apartamento - planta 64,94 m²',64.94,64.94,64.94,2,1,null,2,98,'{"block":"C"}'::jsonb,'Ourovel - ZUHAUS Club Residence official detail'),
 ('campina-grande|zuhausclubresidence','zuhaus:67.08','Apartamento - planta 67,08 m²',67.08,67.08,67.08,2,1,null,2,98,'{"block":"C"}'::jsonb,'Ourovel - ZUHAUS Club Residence official detail'),
 ('campina-grande|zuhausclubresidence','zuhaus:82.47','Apartamento - planta 82,47 m²',82.47,82.47,82.47,3,1,null,2,98,'{"block":"C"}'::jsonb,'Ourovel - ZUHAUS Club Residence official detail'),
 ('campina-grande|zuhausclubresidence','zuhaus:88.86','Apartamento - planta 88,86 m²',88.86,88.86,88.86,3,null,null,2,98,'{"block":"B","suite_count_not_inferred":true}'::jsonb,'Ourovel - ZUHAUS Club Residence official detail'),
 ('campina-grande|zuhausclubresidence','zuhaus:89.71','Apartamento - planta 89,71 m²',89.71,89.71,89.71,3,null,null,2,98,'{"block":"A","suite_count_not_inferred":true}'::jsonb,'Ourovel - ZUHAUS Club Residence official detail'),
 ('campina-grande|zuhausclubresidence','zuhaus:103.43','Apartamento - planta 103,43 m²',103.43,103.43,103.43,3,3,null,2,98,'{"block":"B"}'::jsonb,'Ourovel - ZUHAUS Club Residence official detail'),
 ('campina-grande|zuhausclubresidence','zuhaus:111.51','Apartamento - planta 111,51 m²',111.51,111.51,111.51,3,3,null,2,98,'{"block":"A"}'::jsonb,'Ourovel - ZUHAUS Club Residence official detail'),
 ('campina-grande|residencialleidsonfarias','leidson:136.95','Apartamento Torre A - 136,95 m²',136.95,136.95,136.95,3,3,null,3,98,'{"tower":"A"}'::jsonb,'Ourovel - Residencial Leidson Farias official detail'),
 ('campina-grande|residencialleidsonfarias','leidson:156.50','Apartamento Torre A - 156,50 m²',156.50,156.50,156.50,3,3,null,3,98,'{"tower":"A"}'::jsonb,'Ourovel - Residencial Leidson Farias official detail'),
 ('campina-grande|residencialleidsonfarias','leidson:164.54','Apartamento Torre B - 164,54 m²',164.54,164.54,164.54,3,3,null,3,98,'{"tower":"B"}'::jsonb,'Ourovel - Residencial Leidson Farias official detail'),
 ('campina-grande|residencialleidsonfarias','leidson:189.13','Apartamento Torre B - 189,13 m²',189.13,189.13,189.13,4,4,null,4,98,'{"tower":"B"}'::jsonb,'Ourovel - Residencial Leidson Farias official detail'),
 ('campina-grande|residencialleidsonfarias','leidson:305.05','Cobertura Torre A - 305,05 m²',305.05,305.05,305.05,4,4,null,5,98,'{"tower":"A","type":"penthouse"}'::jsonb,'Ourovel - Residencial Leidson Farias official detail'),
 ('campina-grande|residencialleidsonfarias','leidson:365.28','Cobertura Torre B - 365,28 m²',365.28,365.28,365.28,4,4,null,5,98,'{"tower":"B","type":"penthouse"}'::jsonb,'Ourovel - Residencial Leidson Farias official detail'),
 ('campina-grande|prestigeresidence','prestige:type-d','Apartamento Tipo D',36.75,36.75,36.75,1,0,1,1,90,'{"unit_codes":["104","204"],"source_table_date":"2026-12-01"}'::jsonb,'Fabiano Porto - Prestige Residence current unit table'),
 ('campina-grande|prestigeresidence','prestige:type-f','Apartamento Tipo F - suíte + quarto',55.24,55.24,55.24,2,1,1,1,90,'{"unit_codes":["106"],"source_table_date":"2026-12-01"}'::jsonb,'Fabiano Porto - Prestige Residence current unit table'),
 ('campina-grande|vittasudoeste21','vitta:typology-range','Apartamento 2 quartos - tipos A/B/C',null,45.43,48.82,2,null,1,null,90,'{"types":["A","B","C"],"areas_are_range_only":true,"availability_requires_direct_confirmation":true}'::jsonb,'Fabiano Porto - Catálogo de lançamentos Campina Grande'),
 ('campina-grande|alphadasfigueiras','alpha-figueiras:42m2','Apartamento 2 quartos com suíte e varanda',42,42,42,2,1,null,1,75,'{"source_note":"Broker listing; availability not confirmed"}'::jsonb,'Fabiano Porto - Catálogo de lançamentos Campina Grande')
) as x(canonical_key,ref,name,area,area_min,area_max,bedrooms,suites,bathrooms,parking,confidence,attrs,source_name)
join public.developments d on d.canonical_key=x.canonical_key
join public.data_sources s on s.name=x.source_name
on conflict(development_id,external_reference) do update set
 unit_type_name=excluded.unit_type_name,area_m2=excluded.area_m2,area_min_m2=excluded.area_min_m2,
 area_max_m2=excluded.area_max_m2,bedrooms=excluded.bedrooms,suites=excluded.suites,
 bathrooms=excluded.bathrooms,parking_spaces=excluded.parking_spaces,source_id=excluded.source_id,
 source_url=excluded.source_url,confidence=greatest(coalesce(public.development_unit_types.confidence,0),excluded.confidence),
 extra_attributes=excluded.extra_attributes,updated_at=now();

-- Individual unit inventory: the broker's 01/12/2026 table names three specific Prestige units.
insert into public.development_units(development_id,unit_code,floor_number,unit_type,bedrooms,suites,bathrooms,parking_spaces,
 private_area_m2,sale_status,asking_price,identity_key,source_updated_at,last_verified_at,attributes,created_at,updated_at)
select d.id,x.code,x.floor,x.type,x.bedrooms,x.suites,1,1,x.area,'available',x.price,
 'prestige:'||x.code,'2026-12-01T12:00:00-03'::timestamptz,'2026-12-01T12:00:00-03'::timestamptz,
 jsonb_build_object('source_url','https://fabianoportocorretor.com.br/lancamentos/prestige-residence-campina-grande',
  'source_table_date','2026-12-01','source_classification','broker_reported_available_unit','availability_requires_reconfirmation',true),
 now(),now()
from public.developments d
join (values
 ('104',1,'Tipo D',1,0,36.75::numeric,212231.25::numeric),
 ('204',2,'Tipo D',1,0,36.75::numeric,214331.25::numeric),
 ('106',1,'Tipo F',2,1,55.24::numeric,319011.00::numeric)
) as x(code,floor,type,bedrooms,suites,area,price) on true
where d.canonical_key='campina-grande|prestigeresidence'
on conflict(development_id,identity_key) do update set
 unit_code=excluded.unit_code,floor_number=excluded.floor_number,unit_type=excluded.unit_type,
 bedrooms=excluded.bedrooms,suites=excluded.suites,private_area_m2=excluded.private_area_m2,
 sale_status='available',asking_price=excluded.asking_price,source_updated_at=excluded.source_updated_at,
 last_verified_at=excluded.last_verified_at,attributes=excluded.attributes,updated_at=now();

-- Price observations: dates are source dates, not fabricated refresh dates.
insert into public.price_observations(development_id,unit_id,unit_type_id,price_type,amount,observed_at,source_id,source_url,confidence,metadata)
select d.id,u.id,null,'asking',u.asking_price,'2026-12-01T12:00:00-03'::timestamptz,s.id,s.base_url,90,
 jsonb_build_object('unit_code',u.unit_code,'source_table_date','2026-12-01','price_status','broker_reported_available_unit')
from public.developments d join public.development_units u on u.development_id=d.id
join public.data_sources s on s.name='Fabiano Porto - Prestige Residence current unit table'
where d.canonical_key='campina-grande|prestigeresidence'
and not exists(select 1 from public.price_observations p where p.unit_id=u.id and p.source_id=s.id and p.observed_at::date='2026-12-01');

insert into public.price_observations(development_id,price_type,amount,observed_at,source_id,source_url,confidence,metadata)
select d.id,'advertised_from',212240,'2026-12-06T12:00:00-03'::timestamptz,s.id,s.base_url,85,
 jsonb_build_object('source_table_date','2026-12-06','project','Mirante da Serra','availability_note','Unidades limitadas; confirmar estoque e elegibilidade de subsídios.')
from public.developments d join public.data_sources s on s.name='Fabiano Porto - Mirante da Serra current pricing'
where d.canonical_key='campina-grande|mirantedaserra'
and not exists(select 1 from public.price_observations p where p.development_id=d.id and p.source_id=s.id and p.observed_at::date='2026-12-06');

insert into public.price_observations(development_id,unit_type_id,price_type,amount,observed_at,source_id,source_url,confidence,metadata)
select d.id,ut.id,'advertised_from',x.amount,'2026-09-25T12:00:00-03'::timestamptz,s.id,s.base_url,75,
 jsonb_build_object('source_table_date','2026-09-25','historical_price',true,'price_type_description',x.label)
from public.developments d
join (values ('noz:residential-range','Loft a partir de',189099.62::numeric),
             ('noz:residential-range','Apartamento 2 quartos com suíte a partir de',333136.20::numeric)) x(ref,label,amount) on true
join public.development_unit_types ut on ut.development_id=d.id and ut.external_reference=x.ref
join public.data_sources s on s.name='Fabiano Porto - NÓZ current listing detail'
where d.canonical_key='campina-grande|noz'
and not exists(select 1 from public.price_observations p where p.development_id=d.id and p.source_id=s.id and p.amount=x.amount and p.observed_at::date='2026-09-25');

insert into public.price_observations(development_id,price_type,amount,observed_at,source_id,source_url,confidence,metadata)
select d.id,'advertised_from',175000,now(),s.id,s.base_url,90,
 jsonb_build_object('current_listing_page','https://fabianoportocorretor.com.br/lancamentos',
  'price_claim','A partir de R$ 175.000','availability_note','Oferta ativa no catálogo do corretor; não confirma unidade específica disponível.')
from public.developments d join public.data_sources s on s.name='Fabiano Porto - Catálogo de lançamentos Campina Grande'
where d.canonical_key='campina-grande|vittasudoeste21'
and not exists(select 1 from public.price_observations p where p.development_id=d.id and p.source_id=s.id and p.observed_at>now()-interval '1 day');

-- Availability observations are explicitly attributed to their source and observation date.
insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,'available',now(),s.id,s.base_url,95,
 jsonb_build_object('claim','Vendas Abertas','source_role','developer_official_site','unit_level_stock','not_provided')
from public.developments d join public.data_sources s on s.name='Colinas Engenharia - Mirante da Serra official detail'
where d.canonical_key='campina-grande|mirantedaserra'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at>now()-interval '1 day');

insert into public.availability_observations(development_id,unit_id,availability,observed_at,source_id,source_url,confidence,reported_quantity,metadata)
select d.id,u.id,'available','2026-12-01T12:00:00-03'::timestamptz,s.id,s.base_url,90,1,
 jsonb_build_object('unit_code',u.unit_code,'source_table_date','2026-12-01','source_classification','broker_reported','requires_reconfirmation',true)
from public.developments d join public.development_units u on u.development_id=d.id
join public.data_sources s on s.name='Fabiano Porto - Prestige Residence current unit table'
where d.canonical_key='campina-grande|prestigeresidence'
and not exists(select 1 from public.availability_observations a where a.unit_id=u.id and a.source_id=s.id and a.observed_at::date='2026-12-01');

insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,'unknown',now(),s.id,s.base_url,90,
 jsonb_build_object('claim','Broker lists current offer; no specific unit is declared available without direct confirmation.','project','Vitta Sudoeste 21')
from public.developments d join public.data_sources s on s.name='Fabiano Porto - Catálogo de lançamentos Campina Grande'
where d.canonical_key='campina-grande|vittasudoeste21'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at>now()-interval '1 day');

-- Current official project evidence.
insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,dev.id,'incorporation_registry',
 jsonb_build_object('registry_number','R-3-193407','registry_claimed_by_developer',true,
  'project_address','Maria da Guia Pires Pina, 448, Dinamérica, Campina Grande/PB',
  'sales_status','Vendas Abertas','construction_stage','under_construction'),
 s.base_url,98,now(),true
from public.data_sources s,public.developments d,public.developers dev
where s.name='Colinas Engenharia - Mirante da Serra official detail'
 and d.canonical_key='campina-grande|mirantedaserra' and dev.identity_key='cnpj:65355036000133'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='incorporation_registry' and e.is_current=true);

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,dev.id,'official_project_profile',
 jsonb_build_object('project','NÓZ','address','Rua Aluísio Cunha Lima, 535, Catolé, Campina Grande/PB',
  'construction_stage','under_construction','construction_progress_percent',24.8,'apartments',45,'lofts',45,
  'area_range_m2','26 a 60','sales_phone','(83) 99103-2141','sales_email','atendimento@plantaevoce.com'),
 s.base_url,98,now(),true
from public.data_sources s,public.developments d,public.developers dev
where s.name='Planta Empreendimentos - NÓZ official detail' and d.canonical_key='campina-grande|noz'
 and dev.identity_key='brand:planta-transformacoes-urbanas'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='official_project_profile' and e.is_current=true);

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,dev.id,'official_project_profile',
 jsonb_build_object('project','ZUHAUS Club Residence','towers',3,'floors_per_tower',15,
  'bedrooms','2 a 3','floorplan_areas_m2',jsonb_build_array(64.94,67.08,82.47,88.86,89.71,103.43,111.51),
  'address','Rua Jaime Barbosa da Silva, Catolé, Campina Grande/PB',
  'amenities',jsonb_build_array('Piscina','Street basket','Sala de jogos','Espaço kids','Playground','Terraço','Academia','Salão de festas','Lounge de eventos','Espaços gourmet','Fire place','Espaço churrasqueira')),
 s.base_url,98,now(),true
from public.data_sources s,public.developments d,public.developers dev
where s.name='Ourovel - ZUHAUS Club Residence official detail' and d.canonical_key='campina-grande|zuhausclubresidence'
 and dev.identity_key='cnpj:09024568000117'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='official_project_profile' and e.is_current=true);

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,dev.id,'official_project_profile',
 jsonb_build_object('project','Residencial Leidson Farias','towers',2,'floors_per_tower',33,
  'typologies_m2',jsonb_build_array(136.95,156.50,164.54,189.13,305.05,365.28),
  'address','Avenida Marechal Floriano Peixoto, Jardim Tavares, Campina Grande/PB',
  'amenities_claimed','Mais de 20 itens de lazer e convivência'),
 s.base_url,98,now(),true
from public.data_sources s,public.developments d,public.developers dev
where s.name='Ourovel - Residencial Leidson Farias official detail' and d.canonical_key='campina-grande|residencialleidsonfarias'
 and dev.identity_key='cnpj:09024568000117'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='official_project_profile' and e.is_current=true);

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,dev.id,'broker_unit_inventory',
 jsonb_build_object('table_date','2026-12-01','units_remaining',3,'unit_codes',jsonb_build_array('104','204','106'),
  'prices_brl',jsonb_build_array(212231.25,214331.25,319011),
  'registry_number_reported','R-6-70.839','registry_verification','reported_unverified',
  'delivery_estimate','2027-03','availability_requires_reconfirmation',true),
 s.base_url,90,'2026-12-01T12:00:00-03'::timestamptz,true
from public.data_sources s,public.developments d,public.developers dev
where s.name='Fabiano Porto - Prestige Residence current unit table' and d.canonical_key='campina-grande|prestigeresidence'
 and dev.identity_key='cnpj:07989796000449'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='broker_unit_inventory' and e.is_current=true);

-- Link all source candidates to the canonical project identity without upgrading sales availability or legal proof.
insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at)
select c.id,d.id,'confirmed','official_project_identity_and_address',95,c.source_id,
 jsonb_build_object('canonical_project',d.name,'source_name',s.name,'source_url',c.source_url,
  'identity_basis','official developer portfolio/detail page and/or corroborating broker listing',
  'limitations','Project identity only; inventory and unit availability follow their own observation records.'),
 now()
from public.discovery_candidates c
join public.data_sources s on s.id=c.source_id
join public.developments d on
 (d.canonical_key='campina-grande|mirantedaserra' and c.candidate_name ilike '%Mirante da Serra%')
 or (d.canonical_key='campina-grande|noz' and c.candidate_name ilike '%NÓZ%')
 or (d.canonical_key='campina-grande|zuhausclubresidence' and c.candidate_name ilike '%ZUHAUS%')
 or (d.canonical_key='campina-grande|residencialleidsonfarias' and c.candidate_name ilike '%Leidson Farias%')
 or (d.canonical_key='campina-grande|prestigeresidence' and c.candidate_name ilike '%Prestige Residence%')
where c.municipality_id=(select id from public.municipalities where ibge_code='2504009')
 and c.review_status<>'rejected'
on conflict(candidate_id) do update set development_id=excluded.development_id,match_status='confirmed',
 match_method=excluded.match_method,confidence=greatest(public.development_candidate_matches.confidence,excluded.confidence),
 source_id=excluded.source_id,evidence=excluded.evidence,verified_at=now(),updated_at=now()
where public.development_candidate_matches.match_status<>'confirmed'
 or public.development_candidate_matches.development_id=excluded.development_id;

update public.discovery_candidates c
set canonical_development_id=m.development_id,
 review_status=case when c.review_status='needs_validation' then 'accepted' else c.review_status end,
 last_seen_at=now(),
 reviewer_notes=coalesce(c.reviewer_notes,'')||' Identidade vinculada a cadastro canônico; disponibilidade de unidades é validada separadamente.'
from public.development_candidate_matches m
where m.candidate_id=c.id and m.match_status='confirmed'
 and m.development_id in (select id from public.developments where canonical_key in
 ('campina-grande|mirantedaserra','campina-grande|noz','campina-grande|zuhausclubresidence',
  'campina-grande|residencialleidsonfarias','campina-grande|prestigeresidence','campina-grande|vittasudoeste21',
  'campina-grande|alphadasfigueiras'));

-- Keep the CNPJ collector's next run eligible after adding the new legal entities.
update public.data_sources set last_success_at=null,last_attempt_at=null,updated_at=now()
where name='BrasilAPI - Consulta CNPJ (agregador público)';
