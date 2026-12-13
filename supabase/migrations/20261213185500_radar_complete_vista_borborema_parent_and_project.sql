
insert into public.developers(legal_name,trade_name,cnpj,website_url,sales_phone,sales_email,address,notes,identity_key)
values('COLINAS ENGENHARIA LTDA','Colinas Engenharia (Matriz)','26.520.500/0001-48','https://colinasengenharia.com.br/',
 '(83) 2157-9038','comercial@colinasengenharia.com','Av. Mal. Floriano Peixoto, 1450, Santo Antônio, Campina Grande/PB',
 'Matriz legal da Colinas Engenharia; contatos publicados no site oficial.',
 'cnpj:26520500000148')
on conflict(identity_key) do update set legal_name=excluded.legal_name,trade_name=excluded.trade_name,
 website_url=excluded.website_url,sales_phone=excluded.sales_phone,sales_email=excluded.sales_email,
 address=excluded.address,notes=excluded.notes,updated_at=now();

update public.developers set sales_phone='(83) 2157-9038',sales_email='comercial@colinasengenharia.com',
 website_url='https://colinasengenharia.com.br/',updated_at=now()
where identity_key='brand:colinas-engenharia';

insert into public.developer_relationships(child_developer_id,parent_developer_id,relationship_type,relationship_status,confidence,evidence,created_at,updated_at)
select child.id,parent.id,'BRANCH_OF','confirmed',98,
 jsonb_build_object('basis','CNPJ branch belongs to Colinas Engenharia Ltda matrix 26.520.500/0001-48.'),
 now(),now()
from public.developers child,public.developers parent
where parent.identity_key='cnpj:26520500000148'
 and child.identity_key in ('cnpj:26520500000903','cnpj:26520500000733','cnpj:26520500000814')
on conflict(child_developer_id,parent_developer_id,relationship_type) do update set
 relationship_status='confirmed',confidence=98,evidence=excluded.evidence,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,total_units,floors_per_tower,registry_number,verification_status,last_verified_at,
 primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Vista Borborema','vistaborborema','residential',array['apartment'],'available','under_construction',
 'Avenida Marechal Floriano Peixoto, 2880, Dinamérica, Campina Grande/PB','Dinamérica','Campina Grande','PB',
 152,19,'R-3-184.265','partially_verified',now(),s.id,98,'campina-grande|vistaborborema',false,
 jsonb_build_object('official_sales_status','Vendas Abertas','official_typology','2 e 3 quartos com suíte',
  'architectural_plan_source','https://pt.scribd.com/document/989463222/Vista-Borborema-Arq-Pe-r06-p9',
  'architectural_plan_date','2025-11','architectural_plan_units',152,'architectural_plan_floors',19,
  'crm_alternative_address','Avenida Marechal Floriano Peixoto, 2870, Jardim Tavares, Campina Grande/PB',
  'crm_floors_reported',18,'crm_delivery_date_reported','2025-06-06',
  'source_conflicts','CRM address and floor count differ from official page/architectural plan; CRM delivery date is in the past while CRM status still says under construction.',
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:26520500000148'
join public.data_sources s on s.name='Colinas Engenharia - Vista Borborema official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=excluded.address,neighborhood=excluded.neighborhood,total_units=coalesce(public.developments.total_units,excluded.total_units),
 floors_per_tower=coalesce(public.developments.floors_per_tower,excluded.floors_per_tower),
 sales_status='available',construction_stage='under_construction',
 registry_number=coalesce(public.developments.registry_number,excluded.registry_number),
 verification_status='partially_verified',last_verified_at=now(),primary_source_id=excluded.primary_source_id,
 source_confidence=98,extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_m2,area_min_m2,area_max_m2,
 bedrooms,suites,availability_status,source_id,source_url,confidence,extra_attributes,updated_at)
select d.id,x.ref,x.name,x.area,x.area,x.area,x.bedrooms,x.suites,'unknown',s.id,s.base_url,x.confidence,x.attrs,now()
from public.developments d
join (values
 ('vista-borborema:apt53','Apartamento tipo APT_53M - 53,45 m²',53.45::numeric,2,1,90::numeric,'{"area_source":"architectural_plan_R06","crm_type_code":"APT_53M"}'::jsonb),
 ('vista-borborema:apt54','Apartamento tipo - 54,01 m²',54.01,2,1,85,'{"area_source":"architectural_plan_R06"}'::jsonb),
 ('vista-borborema:apt67','Apartamento tipo - 67,87 m²',67.87,3,1,85,'{"area_source":"architectural_plan_R06"}'::jsonb)
) x(ref,name,area,bedrooms,suites,confidence,attrs) on true
join public.data_sources s on s.name='Colinas Engenharia - Vista Borborema official detail'
where d.canonical_key='campina-grande|vistaborborema'
on conflict(development_id,external_reference) do update set unit_type_name=excluded.unit_type_name,
 area_m2=excluded.area_m2,area_min_m2=excluded.area_min_m2,area_max_m2=excluded.area_max_m2,
 bedrooms=excluded.bedrooms,suites=excluded.suites,source_id=excluded.source_id,source_url=excluded.source_url,
 confidence=greatest(public.development_unit_types.confidence,excluded.confidence),extra_attributes=excluded.extra_attributes,updated_at=now();

insert into public.price_observations(development_id,unit_type_id,price_type,amount,observed_at,source_id,source_url,confidence,metadata)
select d.id,u.id,'advertised_from',320000,'2026-08-25T00:00:00-03'::timestamptz,s.id,s.base_url,90,
 jsonb_build_object('unit_reference','APT_53M','price_table_date','2026-08-25','price_table_is_historical',true,
  'crm_status','Unidades Disponíveis','crm_delivery_date','2025-06-06','crm_delivery_date_conflict',true)
from public.developments d
join public.development_unit_types u on u.development_id=d.id and u.external_reference='vista-borborema:apt53'
join public.data_sources s on s.name='Colinas CRM - Vista Borborema project and pricing'
where d.canonical_key='campina-grande|vistaborborema'
and not exists(select 1 from public.price_observations p where p.development_id=d.id and p.source_id=s.id and p.amount=320000 and p.observed_at::date='2026-08-25');

insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,'available',now(),s.id,s.base_url,95,jsonb_build_object('official_claim','Vendas Abertas','source_role','developer_official_site')
from public.developments d join public.data_sources s on s.name='Colinas Engenharia - Vista Borborema official detail'
where d.canonical_key='campina-grande|vistaborborema'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at>now()-interval '1 day');

insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,'available','2026-08-25T00:00:00-03'::timestamptz,s.id,s.base_url,90,
 jsonb_build_object('crm_status','Unidades Disponíveis','table_updated_at','2026-08-25',
  'delivery_date_conflict','CRM lists delivery 2025-06-06 while still showing Em Construção; verify current construction stage and inventory.')
from public.developments d join public.data_sources s on s.name='Colinas CRM - Vista Borborema project and pricing'
where d.canonical_key='campina-grande|vistaborborema'
and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at::date='2026-08-25');

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,d.developer_id,'incorporation_registry',
 jsonb_build_object('registry_number','R-3-184.265','published_by_developer',true,'official_sales_status','Vendas Abertas'),
 s.base_url,98,now(),true
from public.data_sources s,public.developments d
where s.name='Colinas Engenharia - Vista Borborema official detail' and d.canonical_key='campina-grande|vistaborborema'
and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='incorporation_registry' and e.is_current=true);

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,proposed_developer_id,
 claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,canonical_development_id,reviewer_notes)
select m.id,s.id,'official:vista-borborema','Vista Borborema',dev.trade_name,dev.id,'under_construction',
 'Avenida Marechal Floriano Peixoto, 2880, Dinamérica, Campina Grande/PB',s.base_url,'accepted',98,
 jsonb_build_object('official_registry_number','R-3-184.265','official_sales_status','Vendas Abertas','total_units',152),
 d.id,'Identidade confirmada pela Colinas; dados de endereço, pavimentos e entrega têm divergência no CRM e permanecem sinalizados.'
from public.municipalities m
join public.data_sources s on s.name='Colinas Engenharia - Vista Borborema official detail'
join public.developments d on d.canonical_key='campina-grande|vistaborborema'
join public.developers dev on dev.id=d.developer_id
where m.ibge_code='2504009'
on conflict(source_id,external_key) do update set candidate_name=excluded.candidate_name,proposed_developer=excluded.proposed_developer,
 proposed_developer_id=excluded.proposed_developer_id,claimed_stage=excluded.claimed_stage,claimed_address=excluded.claimed_address,
 source_url=excluded.source_url,review_status='accepted',confidence=98,raw_claims=excluded.raw_claims,
 canonical_development_id=excluded.canonical_development_id,reviewer_notes=excluded.reviewer_notes,last_seen_at=now();

insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at)
select c.id,d.id,'confirmed','official_developer_project_page',98,c.source_id,
 jsonb_build_object('official_page',c.source_url,'registry_number','R-3-184.265','total_units',152,
  'limitations','CRM address/floors/delivery conflict preserved; current individual stock is not confirmed.'),
 now()
from public.discovery_candidates c join public.developments d on d.canonical_key='campina-grande|vistaborborema'
where c.external_key='official:vista-borborema'
on conflict(candidate_id) do update set development_id=excluded.development_id,match_status='confirmed',
 match_method=excluded.match_method,confidence=98,source_id=excluded.source_id,evidence=excluded.evidence,verified_at=now(),updated_at=now();

update public.data_sources set last_success_at=null,last_attempt_at=null,updated_at=now()
where name='BrasilAPI - Consulta CNPJ (agregador público)';
