insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,construction_stage,address,neighborhood,postal_code,latitude,longitude,total_towers,total_units,floors_per_tower,estimated_delivery_date,launch_date,public_listing,verification_status,primary_source_id,source_confidence,canonical_key,description,extra_attributes)
select m.id,dv.id,'Life Jardim Tavares Residence','life jardim tavares residence','residential',array['apartment'],'limited','under_construction','Rua José Silvestre Soares, 783','Jardim Tavares','58402-056',-7.20726,-35.869455,2,72,4,'2028-05-31','2026-05-01',false,'partially_verified',s.id,75,'campina-grande|life-jardim-tavares-residence',
'Empreendimento residencial vertical da Plano Incorporações. Ficha técnica, configurações e estoque reportados no catálogo parceiro Yincorp/Órulo; confirmação direta de disponibilidade e documentação ainda pendente.',
jsonb_build_object('reported_stock_total',37,'stock_as_of','2026-12-10','apartments_per_floor',8,'reported_floorplan_count',2,'availability_note','Estoque e preços informados no catálogo; confirmar diretamente com a incorporadora.')
from public.municipalities m cross join public.developers dv cross join public.data_sources s
where m.ibge_code='2504009' and dv.cnpj='33.957.708/0001-94' and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
and not exists(select 1 from public.developments x where x.canonical_key='campina-grande|life-jardim-tavares-residence');

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,construction_stage,address,neighborhood,postal_code,latitude,longitude,total_towers,total_units,floors_per_tower,estimated_delivery_date,launch_date,public_listing,verification_status,primary_source_id,source_confidence,canonical_key,description,extra_attributes)
select m.id,dv.id,'Trend Residence','trend residence','residential',array['apartment'],'limited','under_construction','Rua Mário da Costa Agra, 56','Sandra Cavalcante','58410-710',-7.245428,-35.873095,1,180,18,'2027-12-31','2024-12-01',false,'partially_verified',s.id,75,'campina-grande|trend-residence',
'Empreendimento residencial vertical da Plano Incorporações. Catálogo parceiro informa duas configurações com preços e estoque, plantas e amenidades; confirmar diretamente a disponibilidade e os documentos.',
jsonb_build_object('reported_stock_total',92,'stock_as_of','2026-12-10','apartments_per_floor',10,'reported_floorplan_count',8,'amenity_count_reported',15,'availability_note','Estoque e preços informados no catálogo; confirmar diretamente com a incorporadora.')
from public.municipalities m cross join public.developers dv cross join public.data_sources s
where m.ibge_code='2504009' and dv.cnpj='33.957.708/0001-94' and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
and not exists(select 1 from public.developments x where x.canonical_key='campina-grande|trend-residence');

update public.developments set latitude=-7.248367,longitude=-35.900867,postal_code=null,sales_status='limited',
extra_attributes=extra_attributes||jsonb_build_object('reported_stock_total',175,'stock_as_of','2026-12-10','coordinates_source','Yincorp Google Maps link','postal_code_conflict','CEHAP 58411-073; Yincorp 58475-000')
where canonical_key='campina-grande|inspire-itarare-residence-i';

update public.developers set sales_email='comercial@planoincorporacoes.com.br',address='Design Mall, Rua Otacílio Nepomuceno, 600, Sala 56, Catolé, Campina Grande/PB'
where cnpj='33.957.708/0001-94';

update public.development_unit_types set parking_spaces=null,extra_attributes=extra_attributes||jsonb_build_object('parking_spaces','not_specified_by_source')
where external_reference='A1' and development_id=(select id from public.developments where canonical_key='campina-grande|inspire-itarare-residence-i');

insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,bedrooms,suites,bathrooms,parking_spaces,last_reported_price,reported_stock,stock_as_of,availability_status,source_id,source_url,confidence,extra_attributes)
select d.id,v.ref,v.type_name,v.area,v.bedrooms,v.suites,v.bathrooms,v.parking,v.price,v.stock,'2026-12-10T12:00:00Z'::timestamptz,v.availability,s.id,v.url,75,v.attributes
from public.developments d cross join public.data_sources s
cross join (values
('campina-grande|life-jardim-tavares-residence','B1','Garden · 41,94 m²',41.94,2,0,1::numeric,1,200000::numeric,3,'reported_available','https://www.yincorp.com.br/pb/campina-grande/empreendimento/life-jardim-tavares-residence--orulo-83737',jsonb_build_object('unit_reference_type','catalog_configuration_not_physical_unit')),
('campina-grande|life-jardim-tavares-residence','APT-41.25','Apartamento · 41,25 m²',41.25,2,null,null,null,null,null,'unknown','https://www.yincorp.com.br/pb/campina-grande/empreendimento/life-jardim-tavares-residence--orulo-83737',jsonb_build_object('floorplan_name','Planta 01 - 2 dorm 41,25m²','unit_reference_type','catalog_floorplan_not_physical_unit')),
('campina-grande|trend-residence','107','Apartamento · 47,07 m² · 1 suíte',47.07,2,1,1,1,274834::numeric,82,'reported_available','https://www.yincorp.com.br/pb/campina-grande/empreendimento/trend-residence--orulo-83699',jsonb_build_object('unit_reference_type','catalog_configuration_not_physical_unit')),
('campina-grande|trend-residence','601','Apartamento · 50,14 m² · 2 suítes',50.14,2,2,2,1,306784::numeric,10,'reported_available','https://www.yincorp.com.br/pb/campina-grande/empreendimento/trend-residence--orulo-83699',jsonb_build_object('unit_reference_type','catalog_configuration_not_physical_unit'))
) v(canonical_key,ref,type_name,area,bedrooms,suites,bathrooms,parking,price,stock,availability,url,attributes)
where d.canonical_key=v.canonical_key and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
on conflict(development_id,external_reference) do update set unit_type_name=excluded.unit_type_name,area_m2=excluded.area_m2,bedrooms=excluded.bedrooms,suites=excluded.suites,bathrooms=excluded.bathrooms,parking_spaces=excluded.parking_spaces,last_reported_price=excluded.last_reported_price,reported_stock=excluded.reported_stock,stock_as_of=excluded.stock_as_of,availability_status=excluded.availability_status,source_id=excluded.source_id,source_url=excluded.source_url,confidence=excluded.confidence,extra_attributes=excluded.extra_attributes,updated_at=now();

update public.price_observations po set unit_type_id=ut.id
from public.development_unit_types ut
where po.development_id=ut.development_id and po.amount=ut.last_reported_price and po.source_id=ut.source_id and po.unit_type_id is null;

insert into public.price_observations(development_id,unit_type_id,price_type,amount,currency,observed_at,source_id,source_url,confidence)
select ut.development_id,ut.id,'advertised_from',ut.last_reported_price,'BRL','2026-12-10T12:00:00Z'::timestamptz,ut.source_id,ut.source_url,75
from public.development_unit_types ut
where ut.last_reported_price is not null and ut.development_id in (select id from public.developments where canonical_key in ('campina-grande|life-jardim-tavares-residence','campina-grande|trend-residence'))
and not exists(select 1 from public.price_observations po where po.unit_type_id=ut.id and po.amount=ut.last_reported_price and po.source_id=ut.source_id);

insert into public.availability_observations(development_id,unit_type_id,availability,reported_quantity,observed_at,source_id,source_url,confidence)
select ut.development_id,ut.id,'available',ut.reported_stock,ut.stock_as_of,ut.source_id,ut.source_url,75
from public.development_unit_types ut
where ut.reported_stock is not null and ut.development_id in (select id from public.developments where canonical_key in ('campina-grande|life-jardim-tavares-residence','campina-grande|trend-residence'))
and not exists(select 1 from public.availability_observations a where a.unit_type_id=ut.id and a.source_id=ut.source_id and a.observed_at=ut.stock_as_of);

insert into public.availability_observations(development_id,availability,reported_quantity,observed_at,source_id,source_url,confidence)
select d.id,'available',v.stock,'2026-12-10T12:00:00Z'::timestamptz,s.id,v.url,75
from public.developments d cross join public.data_sources s
cross join (values
('campina-grande|life-jardim-tavares-residence',37,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/life-jardim-tavares-residence--orulo-83737'),
('campina-grande|trend-residence',92,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/trend-residence--orulo-83699'),
('campina-grande|inspire-itarare-residence-i',175,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733')
) v(canonical_key,stock,url)
where d.canonical_key=v.canonical_key and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.unit_type_id is null and a.source_id=s.id and a.observed_at='2026-12-10T12:00:00Z'::timestamptz);

insert into public.source_records(source_id,external_id,entity_type,canonical_development_id,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at)
select s.id,v.ext,'development',d.id,v.url,v.payload,md5(v.payload::text),'2026-12-10T12:00:00Z'::timestamptz,'2026-12-10T12:00:00Z'::timestamptz,'2026-12-10T12:00:00Z'::timestamptz
from public.data_sources s cross join public.developments d
cross join (values
('life-jardim-tavares-residence','campina-grande|life-jardim-tavares-residence','https://www.yincorp.com.br/pb/campina-grande/empreendimento/life-jardim-tavares-residence--orulo-83737',jsonb_build_object('address','Rua José Silvestre Soares, 783','neighborhood','Jardim Tavares','coordinates',jsonb_build_object('lat',-7.20726,'lon',-35.869455),'total_units',72,'towers',2,'floors_per_tower',4,'apartments_per_floor',8,'launch_date','2026-05-01','delivery','2028-05-31','reported_stock',37,'unit_types',jsonb_build_array(jsonb_build_object('ref','B1','area_m2',41.94,'bedrooms',2,'bathrooms',1,'parking',1,'price',200000,'stock',3),jsonb_build_object('ref','APT-41.25','area_m2',41.25,'bedrooms',2)),'amenities',jsonb_build_array(jsonb_build_object('slug','academia','label','Academia','category','fitness'),jsonb_build_object('slug','academia_externa','label','Academia externa','category','fitness'),jsonb_build_object('slug','espaco_gourmet','label','Espaço gourmet','category','leisure'),jsonb_build_object('slug','espaco_gourmet_externo','label','Espaço gourmet externo','category','leisure'),jsonb_build_object('slug','pet_place','label','Pet place','category','pets'),jsonb_build_object('slug','piscina_adulto','label','Piscina adulto','category','leisure'),jsonb_build_object('slug','playground','label','Playground','category','children'),jsonb_build_object('slug','seguranca','label','Segurança','category','security'),jsonb_build_object('slug','brinquedoteca','label','Brinquedoteca','category','children'),jsonb_build_object('slug','churrasqueira_condominial','label','Churrasqueira condominial','category','leisure'),jsonb_build_object('slug','deck_molhado','label','Deck molhado','category','leisure'),jsonb_build_object('slug','elevador_social','label','Elevador social','category','services'),jsonb_build_object('slug','lavanderia','label','Lavanderia','category','services'),jsonb_build_object('slug','portaria','label','Portaria','category','security'),jsonb_build_object('slug','solarium','label','Solarium','category','leisure'),jsonb_build_object('slug','piscina_infantil','label','Piscina infantil','category','leisure')))),
('trend-residence','campina-grande|trend-residence','https://www.yincorp.com.br/pb/campina-grande/empreendimento/trend-residence--orulo-83699',jsonb_build_object('address','Rua Mário da Costa Agra, 56','neighborhood','Sandra Cavalcante','coordinates',jsonb_build_object('lat',-7.245428,'lon',-35.873095),'total_units',180,'towers',1,'floors_per_tower',18,'apartments_per_floor',10,'launch_date','2024-12-01','delivery','2027-12-31','reported_stock',92,'unit_types',jsonb_build_array(jsonb_build_object('ref','107','area_m2',47.07,'bedrooms',2,'suites',1,'bathrooms',1,'parking',1,'price',274834,'stock',82),jsonb_build_object('ref','601','area_m2',50.14,'bedrooms',2,'suites',2,'bathrooms',2,'parking',1,'price',306784,'stock',10)),'amenities',jsonb_build_array(jsonb_build_object('slug','academia','label','Academia','category','fitness'),jsonb_build_object('slug','brinquedoteca','label','Brinquedoteca','category','children'),jsonb_build_object('slug','churrasqueira_condominial','label','Churrasqueira condominial','category','leisure'),jsonb_build_object('slug','coworking','label','Coworking','category','services'),jsonb_build_object('slug','elevador_social','label','Elevador social','category','services'),jsonb_build_object('slug','espaco_gourmet','label','Espaço gourmet','category','leisure'),jsonb_build_object('slug','espaco_gourmet_externo','label','Espaço gourmet externo','category','leisure'),jsonb_build_object('slug','lavanderia','label','Lavanderia','category','services'),jsonb_build_object('slug','lounge','label','Lounge','category','leisure'),jsonb_build_object('slug','market','label','Market','category','convenience'),jsonb_build_object('slug','piscina_adulto','label','Piscina adulto','category','leisure'),jsonb_build_object('slug','portaria','label','Portaria','category','security'),jsonb_build_object('slug','salao_festas','label','Salão de festas','category','leisure'),jsonb_build_object('slug','seguranca','label','Segurança','category','security'),jsonb_build_object('slug','terraco','label','Terraço','category','outdoor')))),
('inspire-itarare-residence-i-full','campina-grande|inspire-itarare-residence-i','https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',jsonb_build_object('coordinates',jsonb_build_object('lat',-7.248367,'lon',-35.900867),'total_units',256,'reported_stock',175,'towers',2,'floors_per_tower',15,'apartments_per_floor',8,'area_m2',42.07,'bedrooms',2,'bathrooms',1,'parking',1,'delivery','2029-04-30','launch_date','2026-04-01','unit_types',jsonb_build_array(jsonb_build_object('ref','B802','price',229000,'stock',86),jsonb_build_object('ref','A1','price',219500,'stock',89))))
) v(ext,canonical_key,url,payload)
where s.name='Yincorp/Órulo - Catálogo de empreendimentos' and d.canonical_key=v.canonical_key
and not exists(select 1 from public.source_records sr where sr.source_id=s.id and sr.external_id=v.ext);

insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select sr.source_id,sr.canonical_development_id,kv.key,kv.value,sr.source_url,75,'2026-12-10T12:00:00Z'::timestamptz,true
from public.source_records sr cross join lateral jsonb_each(sr.payload - 'amenities' - 'unit_types') kv
where sr.entity_type='development' and sr.external_id in ('life-jardim-tavares-residence','trend-residence','inspire-itarare-residence-i-full')
and not exists(select 1 from public.evidence_records e where e.development_id=sr.canonical_development_id and e.field_name=kv.key and e.source_id=sr.source_id and e.is_current=true);

insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select sr.source_id,sr.canonical_development_id,'amenity',a.value,sr.source_url,75,'2026-12-10T12:00:00Z'::timestamptz,true
from public.source_records sr cross join lateral jsonb_array_elements(coalesce(sr.payload->'amenities','[]'::jsonb)) a
where sr.external_id in ('life-jardim-tavares-residence','trend-residence','inspire-itarare-residence-i-full')
and not exists(select 1 from public.evidence_records e where e.development_id=sr.canonical_development_id and e.field_name='amenity' and e.field_value->>'slug'=a.value->>'slug' and e.source_id=sr.source_id and e.is_current=true);

insert into public.amenity_catalog(category,name,normalized_name)
select distinct a.value->>'category',a.value->>'label',a.value->>'slug'
from public.source_records sr cross join lateral jsonb_array_elements(coalesce(sr.payload->'amenities','[]'::jsonb)) a
where sr.external_id in ('life-jardim-tavares-residence','trend-residence','inspire-itarare-residence-i-full')
and not exists(select 1 from public.amenity_catalog c where c.normalized_name=a.value->>'slug');

insert into public.development_amenities(development_id,amenity_id,status,details,source_evidence_id)
select e.development_id,c.id,'included',e.field_value->>'label',e.id
from public.evidence_records e join public.amenity_catalog c on c.normalized_name=e.field_value->>'slug'
where e.field_name='amenity' and e.development_id in (select id from public.developments where canonical_key in ('campina-grande|life-jardim-tavares-residence','campina-grande|trend-residence','campina-grande|inspire-itarare-residence-i'))
and e.source_id=(select id from public.data_sources where name='Yincorp/Órulo - Catálogo de empreendimentos')
on conflict(development_id,amenity_id) do update set status='included',details=excluded.details,source_evidence_id=excluded.source_evidence_id;

insert into public.media_assets(development_id,media_type,title,description,source_url,is_primary,source_id,captured_at,metadata)
select d.id,v.media_type,v.title,v.description,v.url,v.is_primary,s.id,'2026-12-10T12:00:00Z'::timestamptz,jsonb_build_object('provider','Yincorp/Órulo','rights_note','External image URL retained as source reference; redistribution rights not assumed.')
from public.developments d cross join public.data_sources s
cross join (values
('campina-grande|life-jardim-tavares-residence','photo','Life Jardim Tavares Residence - fachada','Imagem de divulgação do empreendimento','https://static.orulo.com.br/images/properties/large/0qs3j2mfqnpm9lt0xri280fj82st.jpg',true),
('campina-grande|life-jardim-tavares-residence','floor_plan','Life Jardim Tavares Residence - planta 41,25 m²','Planta ilustrativa de 2 dormitórios','https://static.orulo.com.br/images/properties/xlarge/o3t6shitpe9kr1fyxu2g5awayckq.png',false),
('campina-grande|trend-residence','photo','Trend Residence - fachada','Imagem de divulgação do empreendimento','https://static.orulo.com.br/images/properties/large/vcp0v3huuesf12r1upexnt040onk.jpg',true),
('campina-grande|trend-residence','floor_plan','Trend Residence - planta 47,07 m²','Planta ilustrativa de 2 dormitórios e 1 suíte','https://static.orulo.com.br/images/properties/xlarge/dr0ikppvthfnfix9wyw2n8ji8c3v.png',false),
('campina-grande|inspire-itarare-residence-i','photo','Inspire Itararé Residence - fachada','Imagem de divulgação do empreendimento','https://static.orulo.com.br/images/properties/large/aiuw7cvsngduwhj88tq8yz2tn23y.jpg',true),
('campina-grande|inspire-itarare-residence-i','floor_plan','Inspire Itararé Residence - planta 42,07 m²','Planta ilustrativa de 2 dormitórios','https://static.orulo.com.br/images/properties/xlarge/m8adf342dif9cp4xv4zkmajhk9ba.png',false)
) v(canonical_key,media_type,title,description,url,is_primary)
where d.canonical_key=v.canonical_key and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
and not exists(select 1 from public.media_assets m where m.development_id=d.id and m.source_url=v.url);

update public.discovery_candidates c set review_status='accepted',canonical_development_id=d.id,reviewer_notes='Empreendimento confirmado pelo portfólio da incorporadora e ficha técnica do catálogo parceiro. Estoque e preços são reportados pelo catálogo e exigem reconfirmação antes de oferta.'
from public.developments d
where d.canonical_key='campina-grande|life-jardim-tavares-residence' and c.candidate_name in ('Life','Life Residence','Life Jardim Tavares Residence') and c.canonical_development_id is null;

update public.discovery_candidates c set review_status='accepted',canonical_development_id=d.id,reviewer_notes='Empreendimento confirmado pelo portfólio da incorporadora e ficha técnica do catálogo parceiro. Estoque e preços são reportados pelo catálogo e exigem reconfirmação antes de oferta.'
from public.developments d
where d.canonical_key='campina-grande|trend-residence' and c.candidate_name ilike 'Trend Residence' and c.canonical_development_id is null;