insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select v.name,'developer_official_site',v.url,'public_web',v.notes,true,'weekly',v.reliability,v.config::jsonb
from (values
('Wanderley Construções - Site oficial','https://wanderleyconstrucoes.com.br/','Portfólio institucional e imóveis novos anunciados para venda.',85,'{"developer":"Wanderley Construções"}'),
('MH Incorporadora - Site oficial','https://mhincorporadora.com.br/','Portfólio institucional Diamond Residence e Mirante Golden Residence.',85,'{"developer":"MH Incorporadora"}'),
('Colinas Engenharia - Empreendimentos','https://colinasengenharia.com.br/empreendimentos/','Portfólio institucional, vendas abertas, estágios e registros de incorporação.',95,'{"developer":"Colinas Engenharia"}'),
('Fronteira Engenharia - Portfólio','https://fronteiraengenharia.com.br/2025/','Portfólio institucional de empreendimentos residenciais e comerciais.',90,'{"developer":"Fronteira Engenharia"}'),
('JAR Construções - Empreendimentos','https://jarconstrucoes.com.br/empreendimentos','Portfólio institucional de empreendimentos em Campina Grande.',90,'{"developer":"JAR Construções"}'),
('Convive Construtora - Nexus','https://sejaconvive.com.br/empreendimentos/nexus','Página oficial do produto Nexus em Campina Grande.',90,'{"developer":"Convive Construtora"}'),
('Dijuan Construtora - Site oficial','https://dijuanconstrutora.com.br/','Portfólio institucional, incluindo San Gardeno Residence.',85,'{"developer":"Dijuan Construções"}'),
('Paraíba Construções - Portfólio','https://www.paraibaconstrucoes.com/home','Portfólio institucional de lançamentos e empreendimentos residenciais.',85,'{"developer":"Paraíba Construções"}'),
('Cipresa Empreendimentos - Site oficial','https://cipresa.com.br/','Perfil institucional e contato do incorporador; portfólio atual a descobrir.',80,'{"developer":"Cipresa Empreendimentos"}'),
('RL Construções - Perfil oficial de empreendimentos','https://linktr.ee/rlconstrucoes_','Perfil de canais oficiais e projetos divulgados pela RL Construções.',70,'{"developer":"RL Construções","social_profile":true}')
) v(name,url,notes,reliability,config)
where not exists(select 1 from public.data_sources s where s.name=v.name);

insert into public.developers(legal_name,trade_name,identity_key,website_url,sales_phone,sales_whatsapp,sales_email,address,notes)
select v.legal_name,v.trade_name,v.identity_key,v.website,v.phone,v.whatsapp,v.email,v.address,v.notes
from (values
('Wanderley Construções (nome comercial)','Wanderley Construções','brand:wanderley-construcoes','https://wanderleyconstrucoes.com.br/','(83) 3066-1415',null,null,'Rua Dr. João Honório de Melo, 86, José Pinheiro, Campina Grande/PB','Contato de diretório; confirmar canais comerciais e CNPJ da SPE por projeto.'),
('MH Construtora e Incorporadora LTDA','MH Incorporadora','brand:mh-incorporadora','https://mhincorporadora.com.br/','(83) 99146-2146',null,null,'Rua José Bernardino, 97, Sala 1010, Vila Cabral, Campina Grande/PB','CNPJ e SPEs dos empreendimentos ainda precisam ser vinculados por projeto.'),
('Colinas Engenharia LTDA','Colinas Engenharia','brand:colinas-engenharia','https://colinasengenharia.com.br/','(83) 2157-9038',null,'comercial@colinasengenharia.com','Av. Marechal Floriano Peixoto, 1450, Santo Antônio, Campina Grande/PB','Contato do site institucional; vincular SPE/CNPJ por empreendimento.'),
('Fronteira Engenharia (nome comercial)','Fronteira Engenharia','brand:fronteira-engenharia','https://fronteiraengenharia.com.br/2025/','(83) 3321-3793',null,'fronteiraengenharia@hotmail.com','Rua Benjamin Constant, 170, Mundo Plaza Empresarial, Sala 2201, Campina Grande/PB','CNPJ da incorporadora/SPE a confirmar por empreendimento.'),
('JAR Construções (nome comercial)','JAR Construções','brand:jar-construcoes','https://jarconstrucoes.com.br/','(83) 3182-1100','(83) 99118-9925',null,'Rua José Adnoste Roberto, 1001, Catolé, Campina Grande/PB','Contato institucional; confirmar razão social/CNPJ de cada SPE.'),
('Convive Construções e Empreendimentos LTDA','Convive Construtora','brand:convive-construtora','https://sejaconvive.com.br/','(83) 99158-2968',null,null,'Link Corporate, Rua Olegário Mariano, 205, Lojas 04 e 05, Catolé, Campina Grande/PB','CNPJ e SPEs dos empreendimentos precisam ser confirmados.'),
('Dijuan Construções e Incorporações LTDA','Dijuan Construtora','brand:dijuan-construtora','https://dijuanconstrutora.com.br/','(83) 98103-3696','(83) 99972-0292','dijuanconstrutora@gmail.com','Rua Afonso Campos, 76, Centro, Campina Grande/PB','Contato institucional; confirmar CNPJ/SPE por projeto.'),
('Paraíba Construções e Empreendimentos Imobiliários LTDA','Paraíba Construções','brand:paraiba-construcoes','https://www.paraibaconstrucoes.com/','(83) 98156-6190',null,null,'Rua João da Silva Pimentel, 142, Centro, Campina Grande/PB','Contato de diretório empresarial; confirmar CNPJ/SPE por projeto.'),
('Cipresa Empreendimentos LTDA','Cipresa Empreendimentos','brand:cipresa','https://cipresa.com.br/','(83) 3337-1569',null,'comercial@cipresa.com.br','Rua Basílio Araújo, 600, Catolé, Campina Grande/PB','Contato do site institucional; estoque de empreendimentos não confirmado.'),
('RL Construção LTDA','RL Construções','brand:rl-construcoes','https://linktr.ee/rlconstrucoes_','(83) 98138-7070',null,null,'Rua Quebra Quilos, 47, Centro, Campina Grande/PB','Perfil de divulgação de projetos; confirmar CNPJ e SPE por empreendimento.')
) v(legal_name,trade_name,identity_key,website,phone,whatsapp,email,address,notes)
where not exists(select 1 from public.developers d where d.identity_key=v.identity_key);

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,source_url,review_status,confidence,raw_claims,reviewer_notes)
select m.id,s.id,x.ext,x.nm,x.proposed_dev,x.stage,s.base_url,'needs_validation',x.confidence,x.claims,
'Pista de fonte pública; estoque novo disponível e documentação ainda não foram confirmados.'
from public.municipalities m
cross join lateral (values
('Wanderley Construções - Site oficial','lets-bela-vista','Let''s Bela Vista','Wanderley Construções','launch',80,jsonb_build_object('bedrooms',2,'parking_spaces',1,'listing_status','launch','sales_stock','not_confirmed')),
('Wanderley Construções - Site oficial','celebra-liberdade','Celebra Liberdade','Wanderley Construções','launch',80,jsonb_build_object('bedrooms',2,'parking_spaces',1,'listing_status','launch','sales_stock','not_confirmed')),
('Wanderley Construções - Site oficial','lets-catole','Let''s Catolé','Wanderley Construções','launch',80,jsonb_build_object('bedrooms',2,'parking_spaces',1,'listing_status','launch','sales_stock','not_confirmed')),
('MH Incorporadora - Site oficial','diamond-residence','Diamond Residence','MH Incorporadora','unknown',75,jsonb_build_object('portfolio_page','official','sales_stock','not_confirmed')),
('MH Incorporadora - Site oficial','mirante-golden-residence','Mirante Golden Residence','MH Incorporadora','unknown',75,jsonb_build_object('portfolio_page','official','sales_stock','not_confirmed')),
('Colinas Engenharia - Empreendimentos','mirante-da-serra-official','Mirante da Serra','Colinas Engenharia','launch',90,jsonb_build_object('neighborhood','Dinamérica','registration','R-3-193407','sales_status','Vendas Abertas')),
('Colinas Engenharia - Empreendimentos','vista-campina','Vista Campina','Colinas Engenharia','under_construction',90,jsonb_build_object('neighborhood','Santa Rosa','registration','R-2-191906','bedrooms',2,'suites',1,'amenities',jsonb_build_array('varanda gourmet','piscina aquecida'),'sales_status','Vendas Abertas')),
('Colinas Engenharia - Empreendimentos','vista-borborema','Vista Borborema','Colinas Engenharia','under_construction',90,jsonb_build_object('neighborhood','Dinamérica','registration','R-3-184265','bedrooms','2 e 3','amenities',jsonb_build_array('varanda gourmet','quadra beach tennis'),'sales_status','Vendas Abertas')),
('Colinas Engenharia - Empreendimentos','jardins-dos-alecrins','Jardins dos Alecrins','Colinas Engenharia','under_construction',90,jsonb_build_object('neighborhood','Três Irmãs','registration','R-3-175570','bedrooms',2,'suites',1,'amenities',jsonb_build_array('lazer completo'),'sales_status','Vendas Abertas')),
('Colinas Engenharia - Empreendimentos','jardins-dos-jacarandas','Jardins dos Jacarandás','Colinas Engenharia','under_construction',90,jsonb_build_object('neighborhood','Portal Sudoeste','registration','R-3-175569','bedrooms',2,'amenities',jsonb_build_array('varanda','terraço','lazer completo'),'sales_status','Vendas Abertas')),
('Colinas Engenharia - Empreendimentos','jardins-das-lavandas','Jardins das Lavandas','Colinas Engenharia','launch',90,jsonb_build_object('neighborhood','Bento','registration','R-2-188504','bedrooms',2,'amenities',jsonb_build_array('varanda','lazer'),'sales_status','Lançamento')),
('Fronteira Engenharia - Portfólio','paraiso-eco-resort','Paraíso Eco Resort','Fronteira Engenharia','completed',85,jsonb_build_object('neighborhood','Mirante','property_type','residential_condominium','amenities',jsonb_build_array('parque aquático','fazendinha','capela','brinquedoteca','salão de eventos','campo de futebol','quadra de tênis','pista de cooper','ciclovia','spa'),'unit_types',jsonb_build_array('70,46m²','80,20m²','90,10m²','117,70m²','135,51m²','185,43m²','205,21m²'),'sales_stock','not_confirmed')),
('Fronteira Engenharia - Portfólio','solar-veronese','Solar Veronese','Fronteira Engenharia','completed',80,jsonb_build_object('portfolio_section','imóveis disponíveis prontos para morar','sales_stock','not_confirmed')),
('Fronteira Engenharia - Portfólio','mundo-plaza-residencial','Mundo Plaza Residencial','Fronteira Engenharia','completed',80,jsonb_build_object('neighborhood','Açude Velho','portfolio_section','imóveis disponíveis prontos para morar','sales_stock','not_confirmed')),
('JAR Construções - Empreendimentos','absolute-residence','Absolute Residence','JAR Construções','completed',90,jsonb_build_object('neighborhood','Mirante','total_units',58,'floors',35,'apartments_per_floor',2,'registration','R-3-86304','unit_area_range_m2',jsonb_build_array(112.84,258.81),'bedrooms','3 e 4','parking_spaces','até 4','sales_stock','not_confirmed')),
('JAR Construções - Empreendimentos','infinity-club-residence','Infinity Club Residence','JAR Construções','unknown',85,jsonb_build_object('neighborhood','Mirante','unit_area_range_m2',jsonb_build_array(94.32,250.56),'bedrooms','3 e 4','sales_stock','not_confirmed')),
('JAR Construções - Empreendimentos','jardim-das-orquideas','Jardim das Orquídeas','JAR Construções','unknown',85,jsonb_build_object('neighborhood','Cruzeiro','unit_area_range_m2',jsonb_build_array(57.67,72.02),'bedrooms','2 e 3','sales_stock','not_confirmed')),
('JAR Construções - Empreendimentos','houses-centenario','Houses Centenário','JAR Construções','unknown',85,jsonb_build_object('neighborhood','Centenário','unit_area_m2',101.52,'units',14,'suites',3,'sales_stock','not_confirmed')),
('Convive Construtora - Nexus','nexus','Nexus','Convive Construtora','launch',85,jsonb_build_object('product_line','Nexus','bedrooms','2 ou 3','amenities_count',30,'amenities',jsonb_build_array('rooftop mirante','área gourmet','piscina adulto e infantil','salão de festas','academia','spa','sala de podcast'),'sales_stock','not_confirmed')),
('Dijuan Construtora - Site oficial','san-gardeno-residence','San Gardeno Residence','Dijuan Construtora','completed',80,jsonb_build_object('delivery_year',2025,'sales_stock','not_confirmed')),
('Paraíba Construções - Portfólio','residencial-monte-nevado','Residencial Monte Nevado','Paraíba Construções','completed',75,jsonb_build_object('portfolio_page','official','sales_stock','not_confirmed')),
('Paraíba Construções - Portfólio','jardim-mangueria','Jardim Mangueria','Paraíba Construções','pre_launch',80,jsonb_build_object('portfolio_status','novo conceito chegando','sales_stock','not_confirmed')),
('Paraíba Construções - Portfólio','veredas','Veredas','Paraíba Construções','pre_launch',80,jsonb_build_object('portfolio_status','em breve','sales_stock','not_confirmed')),
('Paraíba Construções - Portfólio','lux-residence-club','Lux Residence Club','Paraíba Construções','completed',80,jsonb_build_object('portfolio_page','official','sales_stock','not_confirmed')),
('RL Construções - Perfil oficial de empreendimentos','novo-jardim-dos-bosques','Novo Jardim dos Bosques','RL Construções','unknown',75,jsonb_build_object('official_social_profile',true,'sales_stock','not_confirmed')),
('RL Construções - Perfil oficial de empreendimentos','dreams-itarare','Dreams Itararé','RL Construções','unknown',75,jsonb_build_object('official_social_profile',true,'sales_stock','not_confirmed')),
('RL Construções - Perfil oficial de empreendimentos','vitta-37','Vitta 37','RL Construções','unknown',75,jsonb_build_object('official_social_profile',true,'sales_stock','not_confirmed'))
) as x(source_name,ext,nm,proposed_dev,stage,confidence,claims)
join public.data_sources s on s.name=x.source_name
where m.ibge_code='2504009'
and not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_key=x.ext);

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,source_url,review_status,confidence,raw_claims,reviewer_notes)
select m.id,s.id,x.ext,x.nm,x.company,'unknown',s.base_url,'needs_validation',25,
jsonb_build_object('cnpj',x.cnpj,'company_name',x.company,'registration_date',x.registered,'cnae','4110-7/00','city','Campina Grande','state','PB','source_type','secondary_business_directory','sales_stock','not_confirmed','not_proof_of_stock',true),
'Registro empresarial secundário usado apenas como pista de empreendimento/SPE. Não comprova obra, incorporação registrada nem unidades à venda.'
from public.municipalities m cross join public.data_sources s
cross join (values
('residencial-solar-dos-bosques','Residencial Solar dos Bosques','VIVAT CONSTRUCOES E ENGENHARIA LTDA','37.661.797/0005-01','2026-11-11'),
('viva-bela-vista-residence','Viva Bela Vista Residence','VIVA BELA VISTA EMPREENDIMENTOS IMOBILIARIOS SPE LTDA','66.775.742/0002-88','2026-11-05'),
('residencial-go-bela-vista','Residencial Go Bela Vista','GO BELA VISTA EMPREENDIMENTOS IMOBILIARIOS SPE LTDA','62.648.594/0002-80','2026-11-05'),
('viva-bellagio-residence','Viva Bellagio Residence','VIVA BELLAGIO EMPREENDIMENTOS IMOBILIARIOS SPE LTDA','61.700.433/0002-25','2026-11-05'),
('lets-bela-vista-cnpj','Residencial Let''s Bela Vista','LET''S BELA VISTA EMPREENDIMENTOS IMOBILIARIOS SPE LTDA','59.106.584/0002-08','2026-11-05'),
('w-smart-parque','W Smart Parque','W SMART W1 EMPREENDIMENTOS IMOBILIARIOS SPE LTDA','47.219.971/0002-71','2026-11-05'),
('inspire-itarare-residence-ii','Inspire Itararé Residence II','PLANO INCORPORACOES LTDA','33.957.708/0011-66','2026-11-05'),
('paradise-residence','Paradise Residence','DUTRA CONSTRUCOES E EMPREENDIMENTOS LTDA','14.793.179/0011-68','2026-10-16'),
('residencial-nossa-senhora-merces','Residencial Nossa Senhora das Mercês','DOME CONSTRUCOES LTDA','59.781.854/0004-48','2026-10-06'),
('residencial-novo-bosque-xv','Residencial Novo Bosque XV','CONSTRUTORA MNB LTDA','39.556.222/0011-00','2026-10-02'),
('residencial-vibe-02','Condomínio Residencial Vibe 02','VIBE 02 AM LMF CONSTRUCOES SPE LTDA','59.682.696/0002-07','2026-09-24'),
('residencial-executar-xxii','Residencial Executar XXII','EXECUTAR CONSTRUCOES E ENGENHARIA LTDA','18.805.373/0020-68','2026-09-21'),
('residencial-mirante-dos-bosques-2','Residencial Mirante dos Bosques 2','CONSTRUTORA SANTA SOFIA CSS LTDA CG MIRANTE 2 SCP','64.521.957/0002-47','2026-09-18'),
('reserva-do-vale-unita','Reserva do Vale Unita','RESERVA DO VALE UNITA INCORPORACOES SPE LTDA','69.154.944/0001-10','2026-09-16'),
('residencial-porto-fino-657','Residencial Porto Fino 657','GHM CONSTRUCAO SPE LTDA','57.247.006/0006-90','2026-09-10'),
('residencial-bento-la-vie','Condomínio Residencial Bento La Vie','BENTO LA VIE AM LMF CONSTRUCOES SPE LTDA','66.604.640/0002-08','2026-09-04'),
('village-presidente-medici','Village Presidente Médici','CONSTRUTORA CAVALCANTE E JACOME LTDA','04.606.484/0007-63','2026-09-03'),
('residencial-skyline','Residencial Skyline','SMART E ADVICE CONSTRUCAO, INCORPORACAO SPE LTDA','63.450.735/0002-18','2026-08-26'),
('residencial-vista-campina-cnpj','Residencial Vista Campina','COLINAS ENGENHARIA LTDA','26.520.500/0009-03','2026-08-26'),
('residencial-jardins-das-azaleias','Residencial Jardins das Azaleias','COLINAS ENGENHARIA LTDA','26.520.500/0008-14','2026-08-26'),
('residencial-jardins-das-lavandas','Residencial Jardins das Lavandas','COLINAS ENGENHARIA LTDA','26.520.500/0007-33','2026-08-26'),
('residencial-mirante-do-vale','Residencial Mirante do Vale','MIRANTE DO VALE EMPREENDIMENTOS IMOBILIARIOS SPE LTDA','64.464.606/0002-41','2026-08-06'),
('concept-garden-cnpj','Condomínio Misto Residencial e Comercial Concept Garden','CONCEPT GARDEN INCORPORACAO SPE LTDA','57.412.091/0002-70','2026-07-29'),
('residencial-sandra-freire','Residencial Sandra Freire','TERRA CONSTRUTORA E INCORPORADORA LTDA','19.447.156/0013-87','2026-07-29')
) x(ext,nm,company,cnpj,registered)
where m.ibge_code='2504009' and s.name='CNPJDato - CNAE 4110-7/00 Campina Grande'
and not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_key=x.ext);

insert into public.source_records(source_id,external_id,entity_type,candidate_id,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at)
select c.source_id,'candidate:'||c.external_key,'development_candidate',c.id,c.source_url,
jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'claimed_stage',c.claimed_stage,'raw_claims',c.raw_claims),
md5(jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'claimed_stage',c.claimed_stage,'raw_claims',c.raw_claims)::text),now(),now(),now()
from public.discovery_candidates c join public.data_sources s on s.id=c.source_id
where s.name in ('Wanderley Construções - Site oficial','MH Incorporadora - Site oficial','Colinas Engenharia - Empreendimentos','Fronteira Engenharia - Portfólio','JAR Construções - Empreendimentos','Convive Construtora - Nexus','Dijuan Construtora - Site oficial','Paraíba Construções - Portfólio','Cipresa Empreendimentos - Site oficial','RL Construções - Perfil oficial de empreendimentos','CNPJDato - CNAE 4110-7/00 Campina Grande')
and not exists(select 1 from public.source_records sr where sr.source_id=c.source_id and sr.external_id='candidate:'||c.external_key);

insert into public.evidence_records(source_id,candidate_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select c.source_id,c.id,'discovery_candidate',
jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'claimed_stage',c.claimed_stage,'raw_claims',c.raw_claims),
c.source_url,coalesce(c.confidence,25),now(),true
from public.discovery_candidates c join public.data_sources s on s.id=c.source_id
where s.name in ('Wanderley Construções - Site oficial','MH Incorporadora - Site oficial','Colinas Engenharia - Empreendimentos','Fronteira Engenharia - Portfólio','JAR Construções - Empreendimentos','Convive Construtora - Nexus','Dijuan Construtora - Site oficial','Paraíba Construções - Portfólio','Cipresa Empreendimentos - Site oficial','RL Construções - Perfil oficial de empreendimentos','CNPJDato - CNAE 4110-7/00 Campina Grande')
and not exists(select 1 from public.evidence_records e where e.candidate_id=c.id and e.field_name='discovery_candidate' and e.is_current=true);