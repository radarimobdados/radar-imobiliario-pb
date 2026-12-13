-- Enrich Plano Incorporações developments with first-party product evidence.
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select v.name,'developer_official_site',v.url,'public_web',v.notes,true,'weekly',95,'{"developer":"Plano Incorporações"}'::jsonb
from (values
 ('Plano - Página oficial Life','https://planoincorporacoes.com.br/empreendimento/life/','Página oficial individual do Life Residence.'),
 ('Plano - Página oficial Trend Residence','https://planoincorporacoes.com.br/empreendimento/trend-residence/','Página oficial individual do Trend Residence.'),
 ('Plano - Página oficial Inspire II','https://planoincorporacoes.com.br/empreendimento/inspire-ii/','Página oficial individual do Inspire II.')
) v(name,url,notes)
where not exists(select 1 from public.data_sources d where d.base_url=v.url);

with ev as (
 insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,observed_at,confidence,is_current)
 select s.id,d.id,'official_product_profile',
 '{"area_m2":41.25,"bedrooms":2,"layout_options":["varanda","garden"],"amenities":["churrasqueira","piscina com deck","brinquedoteca","playground","espaço gourmet","academia","lavanderia","área fitness","pet play"],"infrastructure":["água","esgoto","energia solar","pavimentação com bloco intertravado"],"stage":"under_construction"}'::jsonb,
 s.base_url,now(),95,true
 from public.data_sources s join public.developments d on d.name='Life Jardim Tavares Residence'
 where s.base_url='https://planoincorporacoes.com.br/empreendimento/life/'
 returning id,development_id
),
ev2 as (
 insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,observed_at,confidence,is_current)
 select s.id,d.id,'official_product_profile',
 '{"areas_m2":[47.07,47.35,50.14],"bedrooms":2,"parking_spaces":1,"features":["esquadrias linha suprema","coleta seletiva","energia solar nas áreas comuns","reuso de água e redutores de vazão","wifi nas áreas comuns","entradas USB nos apartamentos","3 elevadores","sky lounge","fechaduras eletrônicas","garantia de entrega Caixa"],"amenities":["piscina","salão de festas","lounge","coworking","wine bar","minimarket","churrasqueiras","academia","lavanderia","brinquedoteca"],"partner":"Housi"}'::jsonb,
 s.base_url,now(),95,true
 from public.data_sources s join public.developments d on d.name='Trend Residence'
 where s.base_url='https://planoincorporacoes.com.br/empreendimento/trend-residence/'
 returning id,development_id
),
ev3 as (
 insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,observed_at,confidence,is_current)
 select s.id,d.id,'official_portfolio_status','{"official_status":"under_construction","area_m2":42.07,"bedrooms":2}'::jsonb,
 s.base_url,now(),95,true
 from public.data_sources s join public.developments d on d.name='Inspire Itararé Residence I'
 where s.base_url='https://planoincorporacoes.com.br/empreendimentos/'
 returning id,development_id
),
registry as (
 insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,observed_at,confidence,is_current)
 select k.id,d.id,'incorporation_registry','{"registry_number":"R7-133.620","registry_office":"Cartório de Imóveis Ivandro Cunha Lima","note":"Publicado em anúncio de portal; solicitar certidão/matrícula para validação documental."}'::jsonb,
 'https://portal.kenlo.com.br/empreendimento/trend-residence-apartamentos-campina-grande-2-quartos-47-a-50-m/22021326-FAJN',
 now(),88,true
 from public.data_sources k join public.developments d on d.name='Trend Residence'
 where k.base_url='https://portal.kenlo.com.br/imoveis/novos/campina-grande'
 returning id,development_id
)
update public.developments d set
 last_verified_at=now(),
 registry_number=case when d.name='Trend Residence' then 'R7-133.620' else d.registry_number end,
 extra_attributes=d.extra_attributes||
 case when d.name='Life Jardim Tavares Residence' then '{"official_source_status":"under_construction","official_area_m2":41.25,"official_bedrooms":2,"official_layout_options":["varanda","garden"],"legal_registry_status":"not_informed_by_incorporator_on_partner_catalog","legal_registry_source":"https://www.orulo.com.br/empreendimentos/83737-life-jardim-tavares-residence"}'::jsonb
 when d.name='Trend Residence' then '{"official_area_options_m2":[47.07,47.35,50.14],"official_bedrooms":2,"official_parking_spaces":1,"official_elevators":3,"official_partner":"Housi","incorporation_registry_source":"Kenlo listing detail; request official certificate"}'::jsonb
 else '{"official_status":"under_construction","official_area_m2":42.07,"official_bedrooms":2}'::jsonb end,
 updated_at=now()
where d.name in ('Life Jardim Tavares Residence','Trend Residence','Inspire Itararé Residence I');

insert into public.development_amenities(development_id,amenity_id,status,details,source_evidence_id)
select d.id,a.id,'included',x.details,
 case when d.name='Life Jardim Tavares Residence' then (select e.id from public.evidence_records e where e.development_id=d.id and e.field_name='official_product_profile' and e.source_url='https://planoincorporacoes.com.br/empreendimento/life/' order by e.observed_at desc limit 1)
 else (select e.id from public.evidence_records e where e.development_id=d.id and e.field_name='official_product_profile' and e.source_url='https://planoincorporacoes.com.br/empreendimento/trend-residence/' order by e.observed_at desc limit 1) end
from (values
 ('Life Jardim Tavares Residence','Churrasqueira','Incluída conforme página oficial.'),
 ('Life Jardim Tavares Residence','Piscina','Piscina com deck conforme página oficial.'),
 ('Life Jardim Tavares Residence','Brinquedoteca','Incluída conforme página oficial.'),
 ('Life Jardim Tavares Residence','Playground','Incluído conforme página oficial.'),
 ('Life Jardim Tavares Residence','Espaço gourmet','Incluído conforme página oficial.'),
 ('Life Jardim Tavares Residence','Academia','Academia/área fitness conforme página oficial.'),
 ('Life Jardim Tavares Residence','Lavanderia','Incluída conforme página oficial.'),
 ('Life Jardim Tavares Residence','Pet place','Pet play conforme página oficial.'),
 ('Trend Residence','Piscina','Galeria oficial apresenta piscina.'),
 ('Trend Residence','Salão de festas','Galeria oficial apresenta salão de festas.'),
 ('Trend Residence','Lounge','Galeria oficial apresenta lounge.'),
 ('Trend Residence','Coworking','Galeria oficial apresenta coworking.'),
 ('Trend Residence','Market','Página oficial apresenta minimarket.'),
 ('Trend Residence','Churrasqueira','Galeria oficial apresenta churrasqueiras.'),
 ('Trend Residence','Academia','Galeria oficial apresenta academia.'),
 ('Trend Residence','Lavanderia','Galeria oficial apresenta lavanderia.'),
 ('Trend Residence','Brinquedoteca','Galeria oficial apresenta brinquedoteca.')
) x(development_name,amenity_name,details)
join public.developments d on d.name=x.development_name
join public.amenity_catalog a on a.name=x.amenity_name
on conflict(development_id,amenity_id) do update set status='included',details=excluded.details,source_evidence_id=excluded.source_evidence_id;

insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,bedrooms,suites,bathrooms,parking_spaces,last_reported_price,currency,availability_status,source_id,source_url,confidence,stock_as_of,extra_attributes)
select d.id,'B301','Apartamento B301',41.9,2,0,1,1,185000,'BRL','reported_available',
 'a08f92c7-08d7-4591-8f06-8c33de09dcf1'::uuid,'https://www.orulo.com.br/empreendimentos/83737-life-jardim-tavares-residence',75,'2026-11-25 12:00:00-03',
 '{"source_updated_at":"2026-11-25","source":"Órulo partner catalogue","stock_quantity":null,"note":"Partner-reported availability; confirm live inventory."}'::jsonb
from public.developments d where d.name='Life Jardim Tavares Residence'
on conflict(development_id,external_reference) do update set area_m2=excluded.area_m2,bedrooms=excluded.bedrooms,parking_spaces=excluded.parking_spaces,last_reported_price=excluded.last_reported_price,availability_status='reported_available',source_id=excluded.source_id,source_url=excluded.source_url,confidence=excluded.confidence,stock_as_of=excluded.stock_as_of,extra_attributes=public.development_unit_types.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.price_observations(development_id,unit_type_id,price_type,amount,observed_at,source_id,source_url,confidence,source_updated_at)
select u.development_id,u.id,'advertised_from',185000,'2026-11-25 12:00:00-03','a08f92c7-08d7-4591-8f06-8c33de09dcf1'::uuid,'https://www.orulo.com.br/empreendimentos/83737-life-jardim-tavares-residence',75,'2026-11-25 12:00:00-03'
from public.development_unit_types u where u.external_reference='B301'
and not exists(select 1 from public.price_observations p where p.unit_type_id=u.id and p.source_id='a08f92c7-08d7-4591-8f06-8c33de09dcf1'::uuid and p.amount=185000 and p.source_updated_at='2026-11-25 12:00:00-03');

insert into public.availability_observations(development_id,unit_type_id,availability,reported_quantity,observed_at,source_id,source_url,confidence,source_updated_at)
select u.development_id,u.id,'available',null,'2026-11-25 12:00:00-03','a08f92c7-08d7-4591-8f06-8c33de09dcf1'::uuid,'https://www.orulo.com.br/empreendimentos/83737-life-jardim-tavares-residence',75,'2026-11-25 12:00:00-03'
from public.development_unit_types u where u.external_reference='B301'
and not exists(select 1 from public.availability_observations a where a.unit_type_id=u.id and a.source_id='a08f92c7-08d7-4591-8f06-8c33de09dcf1'::uuid and a.observed_at='2026-11-25 12:00:00-03');
