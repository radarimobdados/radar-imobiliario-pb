alter table public.development_unit_types add column if not exists area_min_m2 numeric;
alter table public.development_unit_types add column if not exists area_max_m2 numeric;
alter table public.development_unit_types drop constraint if exists development_unit_types_area_range_check;
alter table public.development_unit_types add constraint development_unit_types_area_range_check check(area_min_m2 is null or area_max_m2 is null or area_min_m2<=area_max_m2);
alter table public.price_observations add column if not exists metadata jsonb not null default '{}'::jsonb;

alter table public.developer_relationships drop constraint if exists developer_relationships_relationship_type_check;
alter table public.developer_relationships add constraint developer_relationships_relationship_type_check check(relationship_type in ('SPE_OF','BRANCH_OF','SAME_LEGAL_ENTITY','BRAND_OF','SHARED_REGISTERED_CONTACT','CONSTRUCTED_BY'));

do $$
declare
 v_source_id uuid;v_dev_id uuid;v_spe_id uuid;v_alpha_id uuid;v_municipality_id uuid;v_candidate_id uuid;
 v_studio_id uuid;v_2q_id uuid;v_3q_id uuid;v_garden_id uuid;v_store_id uuid;
 v_pool_amenity_id uuid;v_lounge_amenity_id uuid;v_payload jsonb;
begin
 select id into v_spe_id from public.developers where trade_name='Concept Garden SPE' limit 1;
 select id into v_alpha_id from public.developers where trade_name='Alpha Construções' limit 1;
 select id into v_municipality_id from public.municipalities where ibge_code='2504009' limit 1;
 select sr.candidate_id into v_candidate_id from public.source_records sr join public.data_sources ds on ds.id=sr.source_id
 where ds.base_url='https://portal.kenlo.com.br/empreendimento/' and sr.external_id='kenlo-detail:23139625-FAJN' limit 1;
 if v_spe_id is null or v_alpha_id is null or v_municipality_id is null or v_candidate_id is null then
  raise exception 'Required Concept Garden developer, municipality or candidate reference is missing';
 end if;
 select id into v_source_id from public.data_sources where base_url='https://conceptgarden.com.br/' limit 1;
 if v_source_id is null then
  insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration,last_success_at,last_attempt_at)
  values('Concept Garden - Site oficial do empreendimento','development_official_site','https://conceptgarden.com.br/','public_web',
   'Site oficial do Concept Garden em Campina Grande-PB; publica status de obra, plantas, áreas, renderizações, endereço, registro de incorporação e histórico de preço. Não publica estoque atual por unidade.',
   true,'weekly',95,jsonb_build_object('collector','radar-conceptgarden-collector','official_site',true,'municipality_ibge','2504009','project_name','Concept Garden'),now(),now())
  returning id into v_source_id;
 else
  update public.data_sources set name='Concept Garden - Site oficial do empreendimento',source_type='development_official_site',
   enabled=true,collection_frequency='weekly',reliability_score=95,
   coverage_notes='Site oficial do Concept Garden em Campina Grande-PB; publica status de obra, plantas, áreas, renderizações, endereço, registro de incorporação e histórico de preço. Não publica estoque atual por unidade.',
   configuration=coalesce(configuration,'{}'::jsonb)||jsonb_build_object('collector','radar-conceptgarden-collector','official_site',true,'municipality_ibge','2504009','project_name','Concept Garden'),
   last_success_at=now(),last_attempt_at=now(),updated_at=now() where id=v_source_id;
 end if;
 select id into v_dev_id from public.developments where canonical_key='conceptgarden|campina-grande-pb|rua-adolfo-jose-de-amaral-22' limit 1;
 if v_dev_id is null then
  insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,construction_stage,address,neighborhood,city,state_code,registry_number,description,public_listing,verification_status,last_verified_at,primary_source_id,source_confidence,canonical_key,extra_attributes)
  values(v_municipality_id,v_spe_id,'Concept Garden','concept garden','mixed_use',array['studio','apartment','garden_apartment','commercial_unit'],
   'unknown','under_construction','Rua Adolfo José de Amaral, 22, Catolé, Campina Grande, PB, Brazil','Catolé','Campina Grande','PB','R12-13.965',
   'Empreendimento de uso misto com studios, apartamentos de 2 e 3 quartos, unidades garden e lojas. O site oficial informa obras iniciadas.',
   false,'partially_verified',now(),v_source_id,95,'conceptgarden|campina-grande-pb|rua-adolfo-jose-de-amaral-22',
   jsonb_build_object('official_site_url','https://conceptgarden.com.br/','official_status_claim','CAMPINA GRANDE OBRAS INICIADAS',
    'official_sales_signal','Simule sua unidade','current_stock_confirmed',false,'current_price_confirmed',false,
    'official_address_claim','Rua Adolfo José de Amaral, Nº22 - Catolé - Campina Grande/PB',
    'address_conflict_with_broker_listing',jsonb_build_object('broker_claim','Rua Adolfo José Amaral - Itararé - Campina Grande - PB','official_claim','Rua Adolfo José de Amaral, 22 - Catolé - Campina Grande/PB','resolution','Preservar endereço oficial no registro canônico e manter alegação divergente do anúncio como evidência.'),
    'official_registry_claim','R12-13.965','official_developer_brand','Alpha Construções',
    'official_disclaimer','Imagens e perspectivas são ilustrativas; entrega conforme memorial descritivo.','site_capture_date','2026-12-13')) returning id into v_dev_id;
 else
  update public.developments set developer_id=v_spe_id,name='Concept Garden',normalized_name='concept garden',development_type='mixed_use',
   property_types=array['studio','apartment','garden_apartment','commercial_unit'],sales_status='unknown',construction_stage='under_construction',
   address='Rua Adolfo José de Amaral, 22, Catolé, Campina Grande, PB, Brazil',neighborhood='Catolé',registry_number='R12-13.965',
   public_listing=false,verification_status='partially_verified',last_verified_at=now(),primary_source_id=v_source_id,source_confidence=95,
   extra_attributes=coalesce(extra_attributes,'{}'::jsonb)||jsonb_build_object('official_site_url','https://conceptgarden.com.br/','official_status_claim','CAMPINA GRANDE OBRAS INICIADAS',
    'official_sales_signal','Simule sua unidade','current_stock_confirmed',false,'current_price_confirmed',false,
    'official_address_claim','Rua Adolfo José de Amaral, Nº22 - Catolé - Campina Grande/PB',
    'address_conflict_with_broker_listing',jsonb_build_object('broker_claim','Rua Adolfo José Amaral - Itararé - Campina Grande - PB','official_claim','Rua Adolfo José de Amaral, 22 - Catolé - Campina Grande/PB','resolution','Preservar endereço oficial no registro canônico e manter alegação divergente do anúncio como evidência.'),
    'official_registry_claim','R12-13.965','official_developer_brand','Alpha Construções',
    'official_disclaimer','Imagens e perspectivas são ilustrativas; entrega conforme memorial descritivo.','site_capture_date','2026-12-13'),updated_at=now()
  where id=v_dev_id;
 end if;

 insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,area_min_m2,area_max_m2,bedrooms,currency,availability_status,floorplan_url,source_id,source_url,confidence,extra_attributes)
 values
 (v_dev_id,'conceptgarden:official:studio-1q','Studio - 1 quarto',null,25.30,28.80,1,'BRL','unknown','https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-1-QUARTO.png',v_source_id,'https://conceptgarden.com.br/',95,jsonb_build_object('unit_category','studio','official_area_range_m2','25.3 a 28.8','source_claim','1 quarto / studios')),
 (v_dev_id,'conceptgarden:official:apto-2q','Apartamento padrão - 2 quartos',null,53.83,59.25,2,'BRL','unknown','https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-2-QUARTOS.png',v_source_id,'https://conceptgarden.com.br/',95,jsonb_build_object('unit_category','apartment','official_area_range_m2','53.83 a 59.25','source_claim','2 quartos / padrão')),
 (v_dev_id,'conceptgarden:official:apto-3q','Apartamento padrão - 3 quartos',65,65,65,3,'BRL','unknown','https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-3-QUARTOS.png',v_source_id,'https://conceptgarden.com.br/',95,jsonb_build_object('unit_category','apartment','official_area_m2',65,'source_claim','3 quartos / padrão')),
 (v_dev_id,'conceptgarden:official:garden-2q','Apartamento Garden - 2 quartos com Gourmet/Jacuzzi',null,72.50,107.06,2,'BRL','unknown','https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_PLANTA-PAV.-GARDENS.png',v_source_id,'https://conceptgarden.com.br/',95,jsonb_build_object('unit_category','garden_apartment','official_area_range_m2','72.5 a 107.06','private_features_claim',jsonb_build_array('Gourmet','Jacuzzi'))),
 (v_dev_id,'conceptgarden:official:commercial-store','Loja comercial',36,36,36,null,'BRL','unknown','https://conceptgarden.com.br/wp-content/uploads/2026/07/Planta-Loja.png',v_source_id,'https://conceptgarden.com.br/',95,jsonb_build_object('unit_category','commercial_unit','official_area_m2',36,'source_claim','Lojas / padrão'))
 on conflict(development_id,external_reference) do update set unit_type_name=excluded.unit_type_name,area_m2=excluded.area_m2,
  area_min_m2=excluded.area_min_m2,area_max_m2=excluded.area_max_m2,bedrooms=excluded.bedrooms,floorplan_url=excluded.floorplan_url,
  source_id=excluded.source_id,source_url=excluded.source_url,confidence=excluded.confidence,extra_attributes=excluded.extra_attributes,updated_at=now();

 select id into v_3q_id from public.development_unit_types where development_id=v_dev_id and external_reference='conceptgarden:official:apto-3q';
 insert into public.media_assets(development_id,media_type,title,description,source_url,source_id,is_primary,captured_at,content_hash,metadata)
 values
 (v_dev_id,'render','Render externo do Concept Garden','Imagem oficial ilustrativa do empreendimento; confirmar memorial e versão vigente.','https://conceptgarden.com.br/wp-content/uploads/2026/06/32-CONCEPT-GARDEN-Video-conceito-scaled.jpeg',v_source_id,true,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/06/32-CONCEPT-GARDEN-Video-conceito-scaled.jpeg'),jsonb_build_object('official_site',true,'illustrative',true,'asset_role','exterior_render')),
 (v_dev_id,'render','Cobertura e piscina','Imagem oficial da cobertura/piscina; imagem ilustrativa.','https://conceptgarden.com.br/wp-content/uploads/2026/07/Imagem-Site-Nova-Viver-bem.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/07/Imagem-Site-Nova-Viver-bem.png'),jsonb_build_object('official_site',true,'illustrative',true,'asset_role','pool_roof_render')),
 (v_dev_id,'render','Lounge de recepção térreo','Render oficial identificado como Lounge Recepção Térreo; confirmar memorial.','https://conceptgarden.com.br/wp-content/uploads/2026/06/01.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/06/01.png'),jsonb_build_object('official_site',true,'illustrative',true,'asset_role','lounge_render')),
 (v_dev_id,'floor_plan','Planta - Studio 1 quarto','Planta oficial do studio de 1 quarto.','https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-1-QUARTO.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-1-QUARTO.png'),jsonb_build_object('official_site',true,'unit_type_reference','conceptgarden:official:studio-1q')),
 (v_dev_id,'floor_plan','Planta - Apartamento 2 quartos','Planta oficial do apartamento padrão de 2 quartos.','https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-2-QUARTOS.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-2-QUARTOS.png'),jsonb_build_object('official_site',true,'unit_type_reference','conceptgarden:official:apto-2q')),
 (v_dev_id,'floor_plan','Planta - Apartamento 3 quartos','Planta oficial do apartamento padrão de 3 quartos.','https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-3-QUARTOS.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_APROX.-APTO-3-QUARTOS.png'),jsonb_build_object('official_site',true,'unit_type_reference','conceptgarden:official:apto-3q')),
 (v_dev_id,'floor_plan','Planta - Garden 2 quartos','Planta oficial da unidade Garden de 2 quartos.','https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_PLANTA-PAV.-GARDENS.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/06/CR_24_PLANTA-PAV.-GARDENS.png'),jsonb_build_object('official_site',true,'unit_type_reference','conceptgarden:official:garden-2q')),
 (v_dev_id,'floor_plan','Planta - Loja comercial','Planta oficial da loja comercial.','https://conceptgarden.com.br/wp-content/uploads/2026/07/Planta-Loja.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/07/Planta-Loja.png'),jsonb_build_object('official_site',true,'unit_type_reference','conceptgarden:official:commercial-store')),
 (v_dev_id,'render','Interior de apartamento 2 quartos','Imagem oficial ilustrativa de ambiente do apartamento de 2 quartos.','https://conceptgarden.com.br/wp-content/uploads/2026/06/RESIDENCIAS-01.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/06/RESIDENCIAS-01.png'),jsonb_build_object('official_site',true,'illustrative',true,'unit_type_reference','conceptgarden:official:apto-2q')),
 (v_dev_id,'render','Interior de apartamento Garden','Imagem oficial ilustrativa de ambiente Garden.','https://conceptgarden.com.br/wp-content/uploads/2026/06/RESIDENCIAS-06.png',v_source_id,false,now(),md5('https://conceptgarden.com.br/wp-content/uploads/2026/06/RESIDENCIAS-06.png'),jsonb_build_object('official_site',true,'illustrative',true,'unit_type_reference','conceptgarden:official:garden-2q'))
 on conflict(source_url) do update set development_id=excluded.development_id,media_type=excluded.media_type,title=excluded.title,
  description=excluded.description,source_id=excluded.source_id,is_primary=public.media_assets.is_primary or excluded.is_primary,
  captured_at=excluded.captured_at,content_hash=excluded.content_hash,metadata=excluded.metadata;

 insert into public.amenity_catalog(name,normalized_name,category) values('Piscina','piscina','leisure'),('Lounge de recepção','lounge_recepcao','leisure')
 on conflict(normalized_name) do nothing;
 select id into v_pool_amenity_id from public.amenity_catalog where normalized_name='piscina' limit 1;
 select id into v_lounge_amenity_id from public.amenity_catalog where normalized_name='lounge_recepcao' limit 1;
 update public.evidence_records set is_current=false where development_id=v_dev_id and source_id=v_source_id
 and field_name in ('official_address','official_registry_number','official_construction_stage','official_unit_typologies','official_price_history_unit104','official_developer_brand','official_amenity_pool','official_amenity_lounge');
 insert into public.evidence_records(source_id,development_id,candidate_id,developer_id,field_name,field_value,source_url,observed_at,confidence,is_current)
 values
 (v_source_id,v_dev_id,v_candidate_id,v_spe_id,'official_address',jsonb_build_object('street','Rua Adolfo José de Amaral','number','22','neighborhood','Catolé','city','Campina Grande','state','PB','country','Brazil'),'https://conceptgarden.com.br/',now(),98,true),
 (v_source_id,v_dev_id,v_candidate_id,v_spe_id,'official_registry_number',jsonb_build_object('registry_number','R12-13.965'),'https://conceptgarden.com.br/',now(),98,true),
 (v_source_id,v_dev_id,v_candidate_id,v_spe_id,'official_construction_stage',jsonb_build_object('stage','under_construction','source_text','CAMPINA GRANDE OBRAS INICIADAS'),'https://conceptgarden.com.br/',now(),98,true),
 (v_source_id,v_dev_id,v_candidate_id,v_spe_id,'official_unit_typologies',jsonb_build_array(jsonb_build_object('type','Studio 1 quarto','area_min_m2',25.3,'area_max_m2',28.8),jsonb_build_object('type','Apartamento 2 quartos padrão','area_min_m2',53.83,'area_max_m2',59.25),jsonb_build_object('type','Apartamento 3 quartos padrão','area_m2',65),jsonb_build_object('type','Garden 2 quartos','area_min_m2',72.5,'area_max_m2',107.06,'features',jsonb_build_array('Gourmet','Jacuzzi')),jsonb_build_object('type','Loja comercial','area_m2',36)),'https://conceptgarden.com.br/',now(),98,true),
 (v_source_id,v_dev_id,v_candidate_id,v_spe_id,'official_price_history_unit104',jsonb_build_array(jsonb_build_object('period','2025-07','amount',412633),jsonb_build_object('period','2025-09','amount',420886),jsonb_build_object('period','2025-10','amount',425095),jsonb_build_object('period','2026-04','amount',456000)),'https://conceptgarden.com.br/',now(),95,true),
 (v_source_id,v_dev_id,v_candidate_id,v_spe_id,'official_developer_brand',jsonb_build_object('brand','Alpha Construções','site_claim','Há 19 anos; +60 mil m² construídos; 800+ sonhos entregues em 6 cidades da Paraíba.'),'https://conceptgarden.com.br/',now(),95,true),
 (v_source_id,v_dev_id,v_candidate_id,v_spe_id,'official_amenity_pool',jsonb_build_object('amenity','Piscina','evidence','Imagem oficial intitulada Cobertura e piscina; confirmar memorial descritivo.'),'https://conceptgarden.com.br/',now(),90,true),
 (v_source_id,v_dev_id,v_candidate_id,v_spe_id,'official_amenity_lounge',jsonb_build_object('amenity','Lounge de recepção térreo','evidence','Render oficial com identificação Lounge Recepção Térreo; confirmar memorial descritivo.'),'https://conceptgarden.com.br/',now(),90,true);
 insert into public.development_amenities(development_id,amenity_id,status,details,source_evidence_id)
 select v_dev_id,v_pool_amenity_id,'unknown','Piscina na cobertura apresentada em render oficial; confirmar inclusão no memorial descritivo.',
  (select id from public.evidence_records where development_id=v_dev_id and source_id=v_source_id and field_name='official_amenity_pool' and is_current=true order by observed_at desc limit 1)
 where v_pool_amenity_id is not null
 on conflict(development_id,amenity_id) do update set status='unknown',details=excluded.details,source_evidence_id=excluded.source_evidence_id;
 insert into public.development_amenities(development_id,amenity_id,status,details,source_evidence_id)
 select v_dev_id,v_lounge_amenity_id,'unknown','Lounge de recepção térreo identificado em render oficial; confirmar inclusão no memorial descritivo.',
  (select id from public.evidence_records where development_id=v_dev_id and source_id=v_source_id and field_name='official_amenity_lounge' and is_current=true order by observed_at desc limit 1)
 where v_lounge_amenity_id is not null
 on conflict(development_id,amenity_id) do update set status='unknown',details=excluded.details,source_evidence_id=excluded.source_evidence_id;

 insert into public.price_observations(development_id,unit_type_id,price_type,amount,currency,observed_at,source_id,source_url,confidence,metadata)
 select v_dev_id,v_3q_id,'asking',x.amount,'BRL',x.period::date::timestamptz,v_source_id,'https://conceptgarden.com.br/',95,
  jsonb_build_object('unit_label','3Q Unidade 104','published_period',to_char(x.period::date,'YYYY-MM'),'period_precision','month','historical',true,'not_current_quote',true,'source_context','Painel histórico de preço no site oficial.')
 from (values ('2025-07-01',412633::numeric),('2025-09-01',420886::numeric),('2025-10-01',425095::numeric),('2026-04-01',456000::numeric)) as x(period,amount)
 where not exists(select 1 from public.price_observations po where po.development_id=v_dev_id and po.unit_type_id=v_3q_id and po.source_id=v_source_id and po.amount=x.amount and po.observed_at=x.period::date::timestamptz);

 v_payload:=jsonb_build_object('project_name','Concept Garden','official_site_url','https://conceptgarden.com.br/','municipality','Campina Grande','state','PB',
  'construction_status_claim','CAMPINA GRANDE OBRAS INICIADAS','sales_cta','Simule sua unidade',
  'official_address',jsonb_build_object('street','Rua Adolfo José de Amaral','number','22','neighborhood','Catolé','city','Campina Grande','state','PB'),
  'registry_number','R12-13.965','developer_brand','Alpha Construções',
  'unit_types',jsonb_build_array(jsonb_build_object('name','Studio 1 quarto','area_min_m2',25.3,'area_max_m2',28.8),jsonb_build_object('name','Apartamento 2 quartos padrão','area_min_m2',53.83,'area_max_m2',59.25),jsonb_build_object('name','Apartamento 3 quartos padrão','area_m2',65),jsonb_build_object('name','Garden 2 quartos','area_min_m2',72.5,'area_max_m2',107.06,'features',jsonb_build_array('Gourmet','Jacuzzi')),jsonb_build_object('name','Loja comercial','area_m2',36)),
  'historical_price_panel',jsonb_build_array(jsonb_build_object('period','2025-07','amount',412633),jsonb_build_object('period','2025-09','amount',420886),jsonb_build_object('period','2025-10','amount',425095),jsonb_build_object('period','2026-04','amount',456000)),
  'official_media_count',10,'media_disclaimer','Imagens e perspectivas são ilustrativas; entrega conforme memorial descritivo.',
  'availability_status','not_published','address_conflict_with_broker_listing',true,'captured_at',now());
 insert into public.source_records(source_id,external_id,entity_type,canonical_development_id,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at,candidate_id,developer_id)
 values(v_source_id,'conceptgarden:official-site:homepage','development',v_dev_id,'https://conceptgarden.com.br/',v_payload,md5(v_payload::text),now(),now(),now(),v_candidate_id,v_spe_id)
 on conflict(source_id,external_id) do update set canonical_development_id=excluded.canonical_development_id,source_url=excluded.source_url,
  payload=excluded.payload,payload_hash=excluded.payload_hash,last_seen_at=now(),last_changed_at=case when public.source_records.payload_hash is distinct from excluded.payload_hash then now() else public.source_records.last_changed_at end,
  candidate_id=excluded.candidate_id,developer_id=excluded.developer_id;

 insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at,updated_at)
 values(v_candidate_id,v_dev_id,'confirmed','official_site_project_name_and_street_match_neighborhood_conflict',90,v_source_id,
  jsonb_build_object('listing_id','23139625-FAJN','candidate_address','Rua Adolfo José Amaral - Itararé - Campina Grande - PB',
   'official_address','Rua Adolfo José de Amaral, 22 - Catolé - Campina Grande/PB','street_match',true,'neighborhood_conflict',true,
   'rationale','Correspondência de nome e logradouro com fonte oficial do empreendimento; bairro oficial prevalece no registro canônico, divergência do anúncio preservada.'),now(),now())
 on conflict(candidate_id) do update set development_id=excluded.development_id,match_status='confirmed',match_method=excluded.match_method,
  confidence=excluded.confidence,source_id=excluded.source_id,evidence=excluded.evidence,verified_at=now(),updated_at=now();
 update public.discovery_candidates set review_status='accepted',proposed_developer_id=v_spe_id,proposed_developer='Concept Garden SPE',
  raw_claims=coalesce(raw_claims,'{}'::jsonb)||jsonb_build_object('matched_development_id',v_dev_id,'official_site_match',true,
   'address_conflict','Anúncio Kenlo informa Itararé; site oficial informa Catolé. Endereço canônico segue site oficial.','candidate_match_confidence',90)
 where id=v_candidate_id;
 update public.development_candidate_clusters set canonical_development_id=v_dev_id,cluster_status='confirmed',confidence=90,
  evidence=coalesce(evidence,'{}'::jsonb)||jsonb_build_object('official_site_match',true,'official_address','Rua Adolfo José de Amaral, 22 - Catolé - Campina Grande/PB','address_conflict_with_listing',true),updated_at=now()
 where cluster_key='conceptgarden|adolfojoseamaral';
 insert into public.developer_relationships(child_developer_id,parent_developer_id,relationship_type,relationship_status,confidence,evidence,updated_at)
 values(v_spe_id,v_alpha_id,'CONSTRUCTED_BY','confirmed',95,
  jsonb_build_object('source_url','https://conceptgarden.com.br/','evidence','Site oficial do empreendimento apresenta a identidade institucional da Alpha Construções e informa histórico de obras entregues.','relationship_scope','construtora responsável; não significa que Alpha seja titular da SPE.'),now())
 on conflict(child_developer_id,parent_developer_id,relationship_type) do update set relationship_status='confirmed',confidence=excluded.confidence,evidence=excluded.evidence,updated_at=now();
 insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
 values('weekly_conceptgarden_refresh','5 7 * * 1','America/Fortaleza',true,jsonb_build_object('purpose','Refresh the official Concept Garden page: stage, legal registration, typologies, price history, plans and media.','function','radar-conceptgarden-collector'))
 on conflict(name) do update set cron_expression=excluded.cron_expression,timezone=excluded.timezone,enabled=true,config=excluded.config,updated_at=now();
end $$;

create or replace view public.developer_contact_directory with (security_invoker=true) as
select d.id developer_id,d.trade_name,d.legal_name,d.cnpj,d.website_url,
 p.id parent_developer_id,p.trade_name parent_developer_name,
 coalesce(nullif(d.sales_phone,''),nullif(p.sales_phone,''),nullif(d.registered_phone,''),nullif(p.registered_phone,'')) contact_phone,
 coalesce(nullif(d.sales_whatsapp,''),nullif(p.sales_whatsapp,'')) contact_whatsapp,
 coalesce(nullif(d.sales_email,''),nullif(p.sales_email,''),nullif(d.registered_email,''),nullif(p.registered_email,'')) contact_email,
 coalesce(d.website_url,p.website_url) contact_url,
 case when nullif(d.sales_phone,'') is not null or nullif(d.sales_whatsapp,'') is not null or nullif(d.sales_email,'') is not null then 'direct_sales'
  when nullif(p.sales_phone,'') is not null or nullif(p.sales_whatsapp,'') is not null or nullif(p.sales_email,'') is not null then 'related_company_sales'
  when nullif(d.registered_phone,'') is not null or nullif(d.registered_email,'') is not null or nullif(p.registered_phone,'') is not null or nullif(p.registered_email,'') is not null then 'registered_company_contact'
  else 'not_available' end contact_type,
 case when nullif(d.sales_phone,'') is not null or nullif(d.sales_whatsapp,'') is not null or nullif(d.sales_email,'') is not null then 'Contato comercial cadastrado diretamente para esta empresa.'
  when p.relationship_type='CONSTRUCTED_BY' and (nullif(p.sales_phone,'') is not null or nullif(p.sales_whatsapp,'') is not null or nullif(p.sales_email,'') is not null) then 'Contato comercial público da construtora responsável; confirmar se é o canal direto de vendas do empreendimento.'
  when nullif(p.sales_phone,'') is not null or nullif(p.sales_whatsapp,'') is not null or nullif(p.sales_email,'') is not null then 'Contato comercial público da empresa relacionada; confirmar o canal responsável pelo empreendimento.'
  when nullif(d.registered_phone,'') is not null or nullif(d.registered_email,'') is not null or nullif(p.registered_phone,'') is not null or nullif(p.registered_email,'') is not null then 'Contato cadastral de CNPJ; não confirmado como canal comercial.'
  else 'Contato comercial público ainda não localizado.' end contact_note,
 p.relationship_type parent_relationship_type
from public.developers d
left join lateral (
 select parent.*,r.relationship_type from public.developer_relationships r join public.developers parent on parent.id=r.parent_developer_id
 where r.child_developer_id=d.id and r.relationship_status='confirmed'
 order by r.confidence desc limit 1
) p on true;
revoke all on public.developer_contact_directory from public,anon,authenticated;
grant select on public.developer_contact_directory to service_role;
