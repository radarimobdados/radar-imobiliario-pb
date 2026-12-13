
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
values
('Colinas CRM - Mirante do Vale unit type 43.77','partner_catalog',
'https://app.reaisystems.com.br/imovel/detalheImovel?codigoImovel=12197_TIPO_43M_x39712245239568021777994469678&full=1&idE=12197&v=954934042',
'public_web','CRM de vendas da própria Colinas: unidade tipo 43,77 m², 2 quartos, 1 vaga, disponibilidade VENDER e preço a partir de R$ 248.000.',true,'weekly',95,
'{"municipality":"Campina Grande","project":"Mirante do Vale","role":"developer_sales_crm","unit_reference":"TIPO_43M"}'::jsonb),
('Colinas CRM - Vista Borborema project and pricing','partner_catalog',
'https://app.reaisystems.com.br/empreendimento/detalhe?codU=&idE=12197&idEmpreendimento=67557&v=25',
'public_web','CRM de vendas da Colinas: unidades disponíveis, tipo APT_53M a partir de R$ 320.000, tabela atualizada em 25/08/2026; endereço, pavimentos e data de entrega divergem de outras fontes.',true,'weekly',90,
'{"municipality":"Campina Grande","project":"Vista Borborema","role":"developer_sales_crm","price_table_date":"2026-08-25"}'::jsonb)
on conflict(name) do update set base_url=excluded.base_url,source_type=excluded.source_type,enabled=true,
 access_method=excluded.access_method,coverage_notes=excluded.coverage_notes,collection_frequency='weekly',
 reliability_score=excluded.reliability_score,configuration=excluded.configuration,updated_at=now();

insert into public.developer_relationships(child_developer_id,parent_developer_id,relationship_type,relationship_status,confidence,evidence,created_at,updated_at)
select child.id,parent.id,'BRANCH_OF','confirmed',98,
 jsonb_build_object('basis','CNPJ establishment of Colinas Engenharia Ltda linked to its corporate matrix.',
  'matrix_cnpj','26.520.500/0001-48','branch_cnpj',child.cnpj),
 now(),now()
from public.developers child,public.developers parent
where parent.identity_key='cnpj:26520500000148'
 and child.identity_key in ('cnpj:26520500000903','cnpj:26520500000733','cnpj:26520500000814')
on conflict(child_developer_id,parent_developer_id,relationship_type) do update set
 relationship_status='confirmed',confidence=98,evidence=excluded.evidence,updated_at=now();

insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,area_min_m2,area_max_m2,
 bedrooms,bathrooms,parking_spaces,availability_status,source_id,source_url,confidence,extra_attributes,updated_at)
select d.id,'mirante-do-vale:crm-43.77','Apartamento 2 quartos - 43,77 m²',43.77,43.77,43.77,2,1,1,'unknown',
 s.id,s.base_url,95,jsonb_build_object('unit_reference','TIPO_43M','source_classification','developer_sales_crm'),now()
from public.developments d join public.data_sources s on s.name='Colinas CRM - Mirante do Vale unit type 43.77'
where d.canonical_key='campina-grande|mirantedovale'
on conflict(development_id,external_reference) do update set
 unit_type_name=excluded.unit_type_name,area_m2=excluded.area_m2,area_min_m2=excluded.area_min_m2,
 area_max_m2=excluded.area_max_m2,bedrooms=excluded.bedrooms,bathrooms=excluded.bathrooms,
 parking_spaces=excluded.parking_spaces,source_id=excluded.source_id,source_url=excluded.source_url,
 confidence=95,extra_attributes=excluded.extra_attributes,updated_at=now();

insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,area_min_m2,area_max_m2,
 bedrooms,suites,availability_status,source_id,source_url,confidence,extra_attributes,updated_at)
select d.id,x.ref,x.name,x.area,x.area,x.area,x.bedrooms,x.suites,'unknown',s.id,s.base_url,90,x.attrs,now()
from public.developments d
join (values
 ('vista-borborema:crm-apt53','Apartamento APT_53M - 53 m²',53.00::numeric,2,1,'{"source":"Colinas CRM","price_from_brl":320000}'::jsonb),
 ('vista-borborema:crm-apt67','Apartamento APT_67M - 67 m²',67.00::numeric,null::integer,null::integer,'{"source":"Colinas CRM","area_rounded_from_type_code":true}'::jsonb)
) x(ref,name,area,bedrooms,suites,attrs) on true
join public.data_sources s on s.name='Colinas CRM - Vista Borborema project and pricing'
where d.canonical_key='campina-grande|vistaborborema'
on conflict(development_id,external_reference) do update set unit_type_name=excluded.unit_type_name,
 area_m2=excluded.area_m2,area_min_m2=excluded.area_min_m2,area_max_m2=excluded.area_max_m2,
 bedrooms=excluded.bedrooms,suites=excluded.suites,source_id=excluded.source_id,source_url=excluded.source_url,
 confidence=greatest(public.development_unit_types.confidence,excluded.confidence),extra_attributes=excluded.extra_attributes,updated_at=now();

insert into public.price_observations(development_id,unit_type_id,price_type,amount,observed_at,source_id,source_url,confidence,metadata)
select d.id,u.id,'advertised_from',248000,now(),s.id,s.base_url,95,
 jsonb_build_object('unit_reference','TIPO_43M','area_m2',43.77,'bedrooms',2,'availability','VENDER',
  'source_classification','developer_sales_crm','price_is_starting_from',true)
from public.developments d
join public.development_unit_types u on u.development_id=d.id and u.external_reference='mirante-do-vale:crm-43.77'
join public.data_sources s on s.name='Colinas CRM - Mirante do Vale unit type 43.77'
where d.canonical_key='campina-grande|mirantedovale'
and not exists(select 1 from public.price_observations p where p.development_id=d.id and p.source_id=s.id and p.amount=248000 and p.observed_at>now()-interval '1 day');

insert into public.availability_observations(development_id,unit_type_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,u.id,'available',now(),s.id,s.base_url,95,
 jsonb_build_object('crm_availability','VENDER','unit_reference','TIPO_43M',
  'unit_level_stock','one advertised type; specific unit codes not published')
from public.developments d
join public.development_unit_types u on u.development_id=d.id and u.external_reference='mirante-do-vale:crm-43.77'
join public.data_sources s on s.name='Colinas CRM - Mirante do Vale unit type 43.77'
where d.canonical_key='campina-grande|mirantedovale'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at>now()-interval '1 day');

insert into public.price_observations(development_id,unit_type_id,price_type,amount,observed_at,source_id,source_url,confidence,metadata)
select d.id,u.id,'advertised_from',320000,'2026-08-25T00:00:00-03'::timestamptz,s.id,s.base_url,90,
 jsonb_build_object('unit_reference','APT_53M','price_table_date','2026-08-25','price_table_is_historical',true,
  'crm_status','Unidades Disponíveis','crm_delivery_date','2025-06-06','crm_delivery_date_conflict',true)
from public.developments d
join public.development_unit_types u on u.development_id=d.id and u.external_reference='vista-borborema:crm-apt53'
join public.data_sources s on s.name='Colinas CRM - Vista Borborema project and pricing'
where d.canonical_key='campina-grande|vistaborborema'
and not exists(select 1 from public.price_observations p where p.development_id=d.id and p.source_id=s.id and p.amount=320000 and p.observed_at::date='2026-08-25');

insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,'available','2026-08-25T00:00:00-03'::timestamptz,s.id,s.base_url,90,
 jsonb_build_object('crm_status','Unidades Disponíveis','table_updated_at','2026-08-25',
  'delivery_date_conflict','CRM lists delivery 2025-06-06 while still showing Em Construção; verify current construction stage and inventory.')
from public.developments d join public.data_sources s on s.name='Colinas CRM - Vista Borborema project and pricing'
where d.canonical_key='campina-grande|vistaborborema'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at::date='2026-08-25');

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,d.developer_id,'developer_crm_unit_offer',
 jsonb_build_object('unit_reference','TIPO_43M','price_from_brl',248000,'area_m2',43.77,'bedrooms',2,
  'bathrooms',1,'parking_spaces',1,'availability','VENDER','amenities',jsonb_build_array('Interfone','Playground','Portaria 24h',
  'Espaço Gourmet','Quadra Poliesportiva','Bicicletário','Estacionamento','Piscina','Lavanderia','Salão de Festas','Salão de Jogos','Sistema de Segurança')),
 s.base_url,95,now(),true
from public.data_sources s,public.developments d
where s.name='Colinas CRM - Mirante do Vale unit type 43.77' and d.canonical_key='campina-grande|mirantedovale'
and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='developer_crm_unit_offer' and e.is_current=true);

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,d.developer_id,'developer_crm_project_snapshot',
 jsonb_build_object('project','Vista Borborema','address_crm','Avenida Marechal Floriano Peixoto, 2870, Jardim Tavares, Campina Grande/PB',
  'address_official_page','Avenida Marechal Floriano Peixoto, 2880, Dinamérica, Campina Grande/PB',
  'floors_crm',18,'floors_architectural_plan',19,'delivery_date_crm','2025-06-06',
  'crm_stage','Em Construção','crm_sales_status','Unidades Disponíveis','price_type_53m_brl',320000,
  'price_table_date','2026-08-25','conflicts','Address, floors and past delivery date conflict across sources; not used to overwrite canonical fields.'),
 s.base_url,90,'2026-08-25T00:00:00-03'::timestamptz,true
from public.data_sources s,public.developments d
where s.name='Colinas CRM - Vista Borborema project and pricing' and d.canonical_key='campina-grande|vistaborborema'
and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='developer_crm_project_snapshot' and e.is_current=true);
