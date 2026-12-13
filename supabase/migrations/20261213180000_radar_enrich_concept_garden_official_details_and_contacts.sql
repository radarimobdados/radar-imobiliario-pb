
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
values('Concept Garden - Site oficial do empreendimento','developer_official_site','https://conceptgarden.com.br/','public_web',
'Página oficial do empreendimento com estágio da obra, endereço, registro de incorporação declarado, plantas e tipologias; preço histórico e contatos comerciais.',true,'weekly',98,
'{"municipality":"Campina Grande","developer":"Alpha Construções / Concept Garden SPE","scope":"new_development_for_sale","source_role":"primary_development"}'::jsonb)
on conflict(name) do update set base_url=excluded.base_url,enabled=true,source_type=excluded.source_type,
 access_method=excluded.access_method,coverage_notes=excluded.coverage_notes,collection_frequency='weekly',
 reliability_score=excluded.reliability_score,configuration=excluded.configuration,updated_at=now();

update public.developers
set website_url='https://alphaconstrucoes.com/',sales_phone='(83) 99301-9858',
 sales_whatsapp='(83) 99318-4521',
 notes=coalesce(notes,'')||' Atendimento geral de vendas divulgado pela Alpha Construções; WhatsApp específico do Concept Garden publicado na página oficial de contato.',
 updated_at=now()
where identity_key='cnpj:57412091000270';

insert into public.developer_relationships(child_developer_id,parent_developer_id,relationship_type,relationship_status,confidence,evidence,created_at,updated_at)
select child.id,parent.id,'BRANCH_OF','confirmed',98,
 jsonb_build_object('official_developer_site','https://alphaconstrucoes.com/','official_concept_page','https://conceptgarden.com.br/',
  'cnpj_branch','57.412.091/0002-70','relationship_basis','Alpha Construções official portfolio lists Concept Garden; CNPJ branch record identifies Alpha Construções as shareholder.'),
 now(),now()
from public.developers child,public.developers parent
where child.identity_key='cnpj:57412091000270' and parent.identity_key='cnpj:15674200000105'
on conflict(child_developer_id,parent_developer_id,relationship_type) do update set
 relationship_status='confirmed',confidence=98,evidence=excluded.evidence,updated_at=now();

update public.developments
set address='Rua Adolfo José de Amaral, 22, Catolé, Campina Grande, PB, Brazil',
 neighborhood='Catolé',registry_number='R12-13.965',
 construction_stage='under_construction',verification_status='partially_verified',
 updated_at=now()
where lower(name)='concept garden';

insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_min_m2,area_max_m2,area_m2,
 availability_status,source_id,source_url,confidence,extra_attributes,updated_at)
select d.id,x.ref,x.name,x.area_min,x.area_max,x.area_min,'unknown',s.id,'https://conceptgarden.com.br/',98,
 jsonb_build_object('bedroom_label',x.bedrooms,'product_class',x.product_class,'officially_advertised',true,'source_note','Área e tipologia publicadas na página oficial; disponibilidade de unidades não confirmada.'),
 now()
from public.developments d
join public.data_sources s on s.name='Concept Garden - Site oficial do empreendimento'
cross join (values
 ('conceptgarden:studio','Studio 1 quarto',25.30::numeric,28.80::numeric,'1 quarto','Studios'),
 ('conceptgarden:2q','Apartamento padrão 2 quartos',53.83::numeric,59.25::numeric,'2 quartos','Padrão'),
 ('conceptgarden:3q','Apartamento padrão 3 quartos',65.00::numeric,65.00::numeric,'3 quartos','Padrão'),
 ('conceptgarden:garden2q','Apartamento Garden 2 quartos',72.50::numeric,107.06::numeric,'2 quartos','Gourmet/Jacuzzi'),
 ('conceptgarden:lojas','Loja comercial',36.00::numeric,36.00::numeric,'Comercial','Lojas')
) as x(ref,name,area_min,area_max,bedrooms,product_class)
where lower(d.name)='concept garden'
on conflict(development_id,external_reference) do update set
 unit_type_name=excluded.unit_type_name,area_min_m2=excluded.area_min_m2,area_max_m2=excluded.area_max_m2,
 area_m2=excluded.area_m2,source_id=excluded.source_id,source_url=excluded.source_url,confidence=98,
 extra_attributes=excluded.extra_attributes,updated_at=now();

insert into public.source_records(source_id,external_id,entity_type,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at)
select s.id,'official-project-profile','development_official_profile','https://conceptgarden.com.br/',
 jsonb_build_object('project_name','Concept Garden','official_stage','construction_started','location','Catolé, Campina Grande/PB',
  'address','Rua Adolfo José de Amaral, 22','registry_number_reported','R12-13.965',
  'floorplans',jsonb_build_array(
   jsonb_build_object('type','Studio','bedrooms',1,'area_min_m2',25.3,'area_max_m2',28.8),
   jsonb_build_object('type','Apartamento','bedrooms',2,'area_min_m2',53.83,'area_max_m2',59.25),
   jsonb_build_object('type','Apartamento','bedrooms',3,'area_min_m2',65,'area_max_m2',65),
   jsonb_build_object('type','Garden','bedrooms',2,'area_min_m2',72.5,'area_max_m2',107.06),
   jsonb_build_object('type','Loja','area_m2',36)
  ),
  'historical_advertised_prices',jsonb_build_array(
   jsonb_build_object('observed_month','2025-07','amount_brl',412633),
   jsonb_build_object('observed_month','2025-09','amount_brl',420886),
   jsonb_build_object('observed_month','2025-10','amount_brl',425095),
   jsonb_build_object('observed_month','2026-04','amount_brl',456000)
  ),
  'sales_contact_phone','(83) 99301-9858','development_whatsapp','+55 83 99318-4521',
  'captured_at',now(),'source_classification','official_development_website'),
 md5('Concept Garden|Catole|Rua Adolfo Jose de Amaral 22|R12-13.965|456000|2026-04'),
 now(),now(),now()
from public.data_sources s
where s.name='Concept Garden - Site oficial do empreendimento'
on conflict(source_id,external_id) do update set payload=excluded.payload,payload_hash=excluded.payload_hash,
 source_url=excluded.source_url,last_seen_at=now(),last_changed_at=case when public.source_records.payload_hash is distinct from excluded.payload_hash then now() else public.source_records.last_changed_at end;

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,dev.id,'official_concept_garden_project_profile',
 jsonb_build_object('official_stage','construction_started','address','Rua Adolfo José de Amaral, 22, Catolé, Campina Grande/PB',
  'registry_number_reported','R12-13.965','floorplans',jsonb_build_array(
   jsonb_build_object('type','Studio','bedrooms',1,'area_m2','25.3 a 28.8'),
   jsonb_build_object('type','Apartamento','bedrooms',2,'area_m2','53.83 a 59.25'),
   jsonb_build_object('type','Apartamento','bedrooms',3,'area_m2','65'),
   jsonb_build_object('type','Garden','bedrooms',2,'area_m2','72.5 a 107.06'),
   jsonb_build_object('type','Loja','area_m2',36)),
  'historical_price','R$ 456.000 em abril de 2026','sales_phone','(83) 99301-9858','whatsapp','+55 83 99318-4521',
  'legal_status','Registry number is reported by developer website; official registry certificate not yet retrieved.'),
 'https://conceptgarden.com.br/',98,now(),true
from public.data_sources s,public.developments d,public.developers dev
where s.name='Concept Garden - Site oficial do empreendimento' and lower(d.name)='concept garden'
 and dev.identity_key='cnpj:57412091000270'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='official_concept_garden_project_profile' and e.is_current=true);
