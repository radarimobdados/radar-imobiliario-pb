insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Plano Incorporações - Site oficial','developer_official_site','https://planoincorporacoes.com.br/empreendimentos/','public_web','Fonte primária da incorporadora para catálogo, estágio e especificações declaradas; estoque e preços precisam de confirmação datada.',true,'weekly',90,'{"developer":"Plano Incorporações","city":"Campina Grande"}'::jsonb
where not exists(select 1 from public.data_sources where name='Plano Incorporações - Site oficial');

insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Yincorp/Órulo - Catálogo de empreendimentos','partner_catalog','https://www.yincorp.com.br/pb/campina-grande','public_web','Catálogo parceiro que declara receber informações das incorporadoras; usar como evidência secundária para ficha técnica, tipologias, fotos e preços, não como confirmação de estoque em tempo real.',true,'weekly',75,'{"city":"Campina Grande","provider":"Yincorp/Órulo"}'::jsonb
where not exists(select 1 from public.data_sources where name='Yincorp/Órulo - Catálogo de empreendimentos');

update public.developers set website_url='https://planoincorporacoes.com.br/',sales_phone='(83) 98687-5255',sales_whatsapp='(83) 98687-5255',notes=coalesce(notes,'')||' Contato comercial e site confirmados no site oficial da incorporadora.'
where cnpj='33.957.708/0001-94' and (website_url is null or sales_phone is null);

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,construction_stage,address,neighborhood,city,state_code,total_towers,total_units,floors_per_tower,estimated_delivery_date,launch_date,public_listing,verification_status,last_verified_at,primary_source_id,source_confidence,canonical_key,description,extra_attributes)
select m.id,d.id,'Inspire Itararé Residence I','inspire itarare residence i','residential',array['apartment'],'unknown','under_construction','Rua José Maria Filho, 1069','Jardim Itararé','Campina Grande','PB',2,256,15,'2029-04-30','2026-04-01',false,'partially_verified',now(),s.id,95,'campina-grande|inspire-itarare-residence-i',
'Empreendimento da Plano Incorporações. Ficha técnica consolidada a partir do site oficial da incorporadora, homologação CEHAP e catálogo parceiro; disponibilidade e registro de incorporação ainda exigem confirmação documental.',
jsonb_build_object('reported_stock',175,'reported_stock_as_of','2026-11-25','reported_stock_source','Yincorp/Órulo','unit_configurations',jsonb_build_array(jsonb_build_object('reference','A1','area_m2',42.07,'bedrooms',2,'bathrooms',1,'parking_spaces',0,'reported_price_brl',219500,'reported_stock',89),jsonb_build_object('reference','B802','area_m2',42.07,'bedrooms',2,'bathrooms',1,'parking_spaces',1,'reported_price_brl',229000,'reported_stock',86)),'legal_registry_status','not_informed_by_incorporator','postal_code_conflict','CEHAP and Yincorp pages show different postal codes; address retained without CEP')
from public.municipalities m cross join public.developers d cross join public.data_sources s
where m.ibge_code='2504009' and d.cnpj='33.957.708/0001-94' and s.name='Plano Incorporações - Site oficial'
and not exists(select 1 from public.developments x where x.canonical_key='campina-grande|inspire-itarare-residence-i');

update public.discovery_candidates c set review_status='accepted',canonical_development_id=d.id,reviewer_notes='Identidade confirmada pelo site oficial da Plano Incorporações e homologação CEHAP. Estoque e documentação registral continuam sujeitos a confirmação.'
from public.developments d
where c.candidate_name ilike 'Inspire Itararé Residence I' and d.canonical_key='campina-grande|inspire-itarare-residence-i' and c.canonical_development_id is null;

insert into public.price_observations(development_id,price_type,amount,currency,observed_at,source_id,source_url,confidence)
select d.id,'advertised_from',v.amount,'BRL','2026-11-25T12:00:00Z'::timestamptz,s.id,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',75
from public.developments d cross join public.data_sources s cross join (values(219500::numeric),(229000::numeric)) v(amount)
where d.canonical_key='campina-grande|inspire-itarare-residence-i' and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
and not exists(select 1 from public.price_observations po where po.development_id=d.id and po.amount=v.amount and po.price_type='advertised_from' and po.source_id=s.id);

insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence)
select d.id,'unknown','2026-11-25T12:00:00Z'::timestamptz,s.id,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',65
from public.developments d cross join public.data_sources s
where d.canonical_key='campina-grande|inspire-itarare-residence-i' and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at='2026-11-25T12:00:00Z'::timestamptz);

insert into public.development_amenities(development_id,amenity_id,status,details)
select d.id,a.id,'included',a.name
from public.developments d cross join public.amenity_catalog a
where d.canonical_key='campina-grande|inspire-itarare-residence-i'
and a.normalized_name in ('academia','churrasqueira','coworking','elevador','espaco_gourmet','pet_place','piscina','playground','quadra','salao_festas')
on conflict(development_id,amenity_id) do nothing;

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,source_url,review_status,confidence,raw_claims)
select m.id,s.id,x.ext,x.nm,'Plano Incorporações',x.stage,'https://planoincorporacoes.com.br/empreendimentos/','needs_validation',85,x.claims
from public.municipalities m cross join public.data_sources s
cross join (values
('inspire-ii','Inspire II','pre_launch',jsonb_build_object('area_m2',42.07,'bedrooms',2)),
('eleve-park-home','Eleve Park Home','pre_launch',jsonb_build_object('area_m2',62.42,'bedrooms',3)),
('life-residence','Life Residence','under_construction',jsonb_build_object('area_m2',41.25,'bedrooms',2)),
('sunflower-bodocongo','Sunflower Bodocongó','completed',jsonb_build_object('area_m2',41.52,'bedrooms',2,'stock','unknown')),
('recanto-da-palmeira','Recanto da Palmeira','completed',jsonb_build_object('bedrooms',2,'apartment_types',4,'stock','unknown')),
('harmony-residence','Harmony Residence','completed',jsonb_build_object('area_range_m2','47.25 a 54.80','bedrooms',2,'suites','with or without','stock','unknown')),
('uniq-residence','UNIQ Residence','under_construction',jsonb_build_object('area_m2',45,'bedrooms',2))
) as x(ext,nm,stage,claims)
where m.ibge_code='2504009' and s.name='Plano Incorporações - Site oficial'
and not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_key=x.ext);

insert into public.source_records(source_id,external_id,entity_type,canonical_development_id,source_url,payload,payload_hash)
select s.id,'inspire-itarare-residence-i','development',d.id,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',
jsonb_build_object('total_units',256,'towers',2,'floors_per_tower',15,'area_m2',42.07,'bedrooms',2,'estimated_delivery','2029-04-30','reported_stock',175,'configurations',jsonb_build_array(jsonb_build_object('ref','A1','price',219500,'stock',89),jsonb_build_object('ref','B802','price',229000,'stock',86))),
md5('inspire-itarare-yincorp-2026-11-25')
from public.data_sources s cross join public.developments d
where s.name='Yincorp/Órulo - Catálogo de empreendimentos' and d.canonical_key='campina-grande|inspire-itarare-residence-i'
and not exists(select 1 from public.source_records sr where sr.source_id=s.id and sr.external_id='inspire-itarare-residence-i');