
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
values
('Colinas Engenharia - Vista Campina official detail','developer_official_site','https://colinasengenharia.com.br/empreendimento/vista-campina/','public_web','Página oficial: vendas abertas, estágio em construção, endereço, R-2-191.906 e tipologia 2 quartos com suíte.',true,'weekly',98,'{"municipality":"Campina Grande","project":"Vista Campina","role":"primary_project_detail"}'::jsonb),
('Colinas Engenharia - Vista Borborema official detail','developer_official_site','https://colinasengenharia.com.br/empreendimento/vista-borborema/','public_web','Página oficial: vendas abertas, estágio em construção, endereço, R-3-184.265 e tipologias 2 e 3 quartos.',true,'weekly',98,'{"municipality":"Campina Grande","project":"Vista Borborema","role":"primary_project_detail"}'::jsonb),
('Colinas Engenharia - Jardins das Lavandas official detail','developer_official_site','https://colinasengenharia.com.br/empreendimento/jardins-das-lavandas/','public_web','Página oficial: lançamento, vendas abertas, Bento, 2 quartos com varanda e R-2-188.504.',true,'weekly',98,'{"municipality":"Campina Grande","project":"Jardins das Lavandas","role":"primary_project_detail"}'::jsonb),
('Colinas Engenharia - Jardins das Azaleias official detail','developer_official_site','https://colinasengenharia.com.br/empreendimento/jardins-das-azaleias/','public_web','Página oficial: lançamento, vendas abertas, Bento, 2 quartos com varanda e R-3-188.505.',true,'weekly',98,'{"municipality":"Campina Grande","project":"Jardins das Azaleias","role":"primary_project_detail"}'::jsonb)
on conflict(name) do update set base_url=excluded.base_url,source_type=excluded.source_type,enabled=true,
 access_method=excluded.access_method,coverage_notes=excluded.coverage_notes,collection_frequency='weekly',
 reliability_score=excluded.reliability_score,configuration=excluded.configuration,updated_at=now();

insert into public.developers(legal_name,trade_name,cnpj,website_url,sales_phone,sales_email,address,notes,identity_key)
values
('COLINAS ENGENHARIA LTDA','Residencial Vista Campina','26.520.500/0009-03','https://colinasengenharia.com.br/','(83) 2157-9038','comercial@colinasengenharia.com',
 'Rua Ivan Sodre, 279, Santa Rosa, Campina Grande/PB','Filial SPE/CNPJ vinculada ao projeto Vista Campina. Endereço cadastral não substitui o endereço físico do empreendimento.',
 'cnpj:26520500000903'),
('COLINAS ENGENHARIA LTDA','Residencial Jardins das Lavandas','26.520.500/0007-33','https://colinasengenharia.com.br/','(83) 2157-9038','comercial@colinasengenharia.com',
 'Rua Coronel Eufrasio Camara, 840, Monte Santo, Campina Grande/PB','Filial/CNPJ do empreendimento; endereço cadastral divergente do bairro do projeto publicado pela incorporadora (Bento).',
 'cnpj:26520500000733'),
('COLINAS ENGENHARIA LTDA','Residencial Jardins das Azaleias','26.520.500/0008-14','https://colinasengenharia.com.br/','(83) 2157-9038','comercial@colinasengenharia.com',
 'Rua Coronel Eufrasio Camara, 802, Monte Santo, Campina Grande/PB','Filial/CNPJ do empreendimento; endereço cadastral divergente do bairro do projeto publicado pela incorporadora (Bento).',
 'cnpj:26520500000814')
on conflict(identity_key) do update set legal_name=excluded.legal_name,trade_name=excluded.trade_name,website_url=excluded.website_url,
 sales_phone=excluded.sales_phone,sales_email=excluded.sales_email,address=excluded.address,notes=excluded.notes,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,registry_number,verification_status,last_verified_at,
 primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Vista Campina','vistacampina','residential',array['apartment'],'available','under_construction',
 'Rua Henrique Sales Monteiro, esquina com Av. Pedro Siqueira Luna, Santa Rosa, Campina Grande/PB','Santa Rosa',
 'Campina Grande','PB','R-2-191.906','partially_verified',now(),s.id,98,'campina-grande|vistacampina',false,
 jsonb_build_object('official_sales_status','Vendas Abertas','official_typology','2 quartos com suíte',
  'legal_entity_cnpj','26.520.500/0009-03','registered_address','Rua Ivan Sodre, 279, Santa Rosa',
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:26520500000903'
join public.data_sources s on s.name='Colinas Engenharia - Vista Campina official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=excluded.address,neighborhood=excluded.neighborhood,sales_status='available',construction_stage='under_construction',
 registry_number=coalesce(public.developments.registry_number,excluded.registry_number),verification_status='partially_verified',
 last_verified_at=now(),primary_source_id=excluded.primary_source_id,source_confidence=98,
 extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,total_units,floors_per_tower,registry_number,
 verification_status,last_verified_at,primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Vista Borborema','vistaborborema','residential',array['apartment'],'available','under_construction',
 'Avenida Marechal Floriano Peixoto, 2880, Dinamérica, Campina Grande/PB','Dinamérica','Campina Grande','PB',
 152,19,'R-3-184.265','partially_verified',now(),s.id,98,'campina-grande|vistaborborema',false,
 jsonb_build_object('official_sales_status','Vendas Abertas','official_bedroom_range','2 e 3 quartos com suíte',
  'architectural_plan_source','https://pt.scribd.com/document/989463222/Vista-Borborema-Arq-Pe-r06-p9',
  'architectural_plan_date','2025-11','architectural_plan_units',152,'architectural_plan_floors',19,
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:26520500000148'
join public.data_sources s on s.name='Colinas Engenharia - Vista Borborema official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 address=excluded.address,neighborhood=excluded.neighborhood,total_units=coalesce(public.developments.total_units,excluded.total_units),
 floors_per_tower=coalesce(public.developments.floors_per_tower,excluded.floors_per_tower),
 sales_status='available',construction_stage='under_construction',registry_number=coalesce(public.developments.registry_number,excluded.registry_number),
 verification_status='partially_verified',last_verified_at=now(),primary_source_id=excluded.primary_source_id,
 source_confidence=98,extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,registry_number,verification_status,last_verified_at,
 primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Jardins das Lavandas','jardinsdaslavandas','residential',array['apartment'],'available','launch',
 'Bento, Campina Grande/PB','Bento','Campina Grande','PB','R-2-188.504','partially_verified',now(),s.id,98,
 'campina-grande|jardinsdaslavandas',false,
 jsonb_build_object('official_sales_status','Vendas Abertas','official_typology','2 quartos com varanda',
  'registered_address','Rua Coronel Eufrasio Camara, 840, Monte Santo',
  'address_note','Página oficial informa bairro Bento; endereço cadastral da filial é distinto e não foi usado como endereço do projeto.',
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:26520500000733'
join public.data_sources s on s.name='Colinas Engenharia - Jardins das Lavandas official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 sales_status='available',construction_stage='launch',registry_number=coalesce(public.developments.registry_number,excluded.registry_number),
 verification_status='partially_verified',last_verified_at=now(),primary_source_id=excluded.primary_source_id,
 source_confidence=98,extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

insert into public.developments(municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
 construction_stage,address,neighborhood,city,state_code,registry_number,verification_status,last_verified_at,
 primary_source_id,source_confidence,canonical_key,public_listing,extra_attributes,created_at,updated_at)
select m.id,dev.id,'Jardins das Azaleias','jardinsdasazaleias','residential',array['apartment'],'available','launch',
 'Bento, Campina Grande/PB','Bento','Campina Grande','PB','R-3-188.505','partially_verified',now(),s.id,98,
 'campina-grande|jardinsdasazaleias',false,
 jsonb_build_object('official_sales_status','Vendas Abertas','official_typology','2 quartos com varanda',
  'registered_address','Rua Coronel Eufrasio Camara, 802, Monte Santo',
  'address_note','Página oficial informa bairro Bento; endereço cadastral da filial é distinto e não foi usado como endereço do projeto.',
  'publication_gate','broker_minimum_readiness_required'),now(),now()
from public.municipalities m
join public.developers dev on dev.identity_key='cnpj:26520500000814'
join public.data_sources s on s.name='Colinas Engenharia - Jardins das Azaleias official detail'
where m.ibge_code='2504009'
on conflict(canonical_key) do update set developer_id=coalesce(public.developments.developer_id,excluded.developer_id),
 sales_status='available',construction_stage='launch',registry_number=coalesce(public.developments.registry_number,excluded.registry_number),
 verification_status='partially_verified',last_verified_at=now(),primary_source_id=excluded.primary_source_id,
 source_confidence=98,extra_attributes=public.developments.extra_attributes||excluded.extra_attributes,updated_at=now();

-- Project typologies, preserving only dimensions explicitly published by Colinas or the architectural plan.
insert into public.development_unit_types(development_id,external_reference,unit_type_name,area_min_m2,area_max_m2,bedrooms,suites,
 availability_status,source_id,source_url,confidence,extra_attributes,updated_at)
select d.id,x.ref,x.name,x.area_min,x.area_max,x.bedrooms,x.suites,'unknown',s.id,s.base_url,x.confidence,x.attrs,now()
from (values
 ('campina-grande|vistacampina','vista-campina:2q-suite','Apartamento 2 quartos com suíte',null::numeric,null::numeric,2,1,98::numeric,'{}'::jsonb,'Colinas Engenharia - Vista Campina official detail'),
 ('campina-grande|vistaborborema','vista-borborema:53.45','Apartamento tipo - 53,45 m²',53.45,53.45,2,1,85,'{"architectural_plan":"R06 Nov/2025","unit_count_in_plan":76}'::jsonb,'Colinas Engenharia - Vista Borborema official detail'),
 ('campina-grande|vistaborborema','vista-borborema:54.01','Apartamento tipo - 54,01 m²',54.01,54.01,2,1,85,'{"architectural_plan":"R06 Nov/2025","unit_count_in_plan":38}'::jsonb,'Colinas Engenharia - Vista Borborema official detail'),
 ('campina-grande|vistaborborema','vista-borborema:67.87','Apartamento tipo - 67,87 m²',67.87,67.87,3,1,85,'{"architectural_plan":"R06 Nov/2025","unit_count_in_plan":38}'::jsonb,'Colinas Engenharia - Vista Borborema official detail'),
 ('campina-grande|jardinsdaslavandas','lavandas:2q','Apartamento 2 quartos com varanda',null,null,2,null,98,'{}'::jsonb,'Colinas Engenharia - Jardins das Lavandas official detail'),
 ('campina-grande|jardinsdasazaleias','azaleias:2q','Apartamento 2 quartos com varanda',null,null,2,null,98,'{}'::jsonb,'Colinas Engenharia - Jardins das Azaleias official detail')
) x(canonical_key,ref,name,area_min,area_max,bedrooms,suites,confidence,attrs,source_name)
join public.developments d on d.canonical_key=x.canonical_key
join public.data_sources s on s.name=x.source_name
on conflict(development_id,external_reference) do update set unit_type_name=excluded.unit_type_name,
 area_min_m2=excluded.area_min_m2,area_max_m2=excluded.area_max_m2,bedrooms=excluded.bedrooms,suites=excluded.suites,
 source_id=excluded.source_id,source_url=excluded.source_url,confidence=excluded.confidence,
 extra_attributes=excluded.extra_attributes,updated_at=now();

-- Official open-sales claims from Colinas; no unit-level stock count is inferred.
insert into public.availability_observations(development_id,availability,observed_at,source_id,source_url,confidence,metadata)
select d.id,'available',now(),s.id,s.base_url,95,
 jsonb_build_object('official_claim','Vendas Abertas','project',d.name,'unit_level_stock','not_published')
from public.developments d
join public.data_sources s on s.name in (
 'Colinas Engenharia - Vista Campina official detail','Colinas Engenharia - Vista Borborema official detail',
 'Colinas Engenharia - Jardins das Lavandas official detail','Colinas Engenharia - Jardins das Azaleias official detail')
where d.canonical_key in ('campina-grande|vistacampina','campina-grande|vistaborborema',
 'campina-grande|jardinsdaslavandas','campina-grande|jardinsdasazaleias')
 and s.configuration->>'project'=case d.canonical_key
  when 'campina-grande|vistacampina' then 'Vista Campina'
  when 'campina-grande|vistaborborema' then 'Vista Borborema'
  when 'campina-grande|jardinsdaslavandas' then 'Jardins das Lavandas'
  when 'campina-grande|jardinsdasazaleias' then 'Jardins das Azaleias' end
 and not exists(select 1 from public.availability_observations a where a.development_id=d.id and a.source_id=s.id and a.observed_at>now()-interval '1 day');

-- Legal references published by the developer on its official project pages.
insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,d.developer_id,'incorporation_registry',
 jsonb_build_object('registry_number',d.registry_number,'published_by_developer',true,'official_sales_status','Vendas Abertas'),
 s.base_url,98,now(),true
from public.developments d
join public.data_sources s on s.configuration->>'project'=case d.canonical_key
 when 'campina-grande|vistacampina' then 'Vista Campina'
 when 'campina-grande|vistaborborema' then 'Vista Borborema'
 when 'campina-grande|jardinsdaslavandas' then 'Jardins das Lavandas'
 when 'campina-grande|jardinsdasazaleias' then 'Jardins das Azaleias' end
where d.canonical_key in ('campina-grande|vistacampina','campina-grande|vistaborborema',
 'campina-grande|jardinsdaslavandas','campina-grande|jardinsdasazaleias')
 and s.source_type='developer_official_site'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=s.id and e.field_name='incorporation_registry' and e.is_current=true);

-- Canonical candidates and confirmed identity links.
insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,proposed_developer_id,
 claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,canonical_development_id,reviewer_notes)
select m.id,s.id,'official:'||d.normalized_name,d.name,dev.trade_name,dev.id,d.construction_stage,d.address,s.base_url,
 'accepted',98,jsonb_build_object('official_project_page',s.base_url,'official_registry_number',d.registry_number,
  'official_sales_status','Vendas Abertas','source_role','developer_primary'),d.id,
 'Identidade e status de vendas publicados no site oficial da incorporadora; preço e estoque unitário ainda não publicados.'
from public.municipalities m
join public.developments d on d.canonical_key in ('campina-grande|vistacampina','campina-grande|vistaborborema',
 'campina-grande|jardinsdaslavandas','campina-grande|jardinsdasazaleias')
join public.developers dev on dev.id=d.developer_id
join public.data_sources s on s.configuration->>'project'=case d.canonical_key
 when 'campina-grande|vistacampina' then 'Vista Campina'
 when 'campina-grande|vistaborborema' then 'Vista Borborema'
 when 'campina-grande|jardinsdaslavandas' then 'Jardins das Lavandas'
 when 'campina-grande|jardinsdasazaleias' then 'Jardins das Azaleias' end
where m.ibge_code='2504009'
on conflict(source_id,external_key) do update set candidate_name=excluded.candidate_name,proposed_developer=excluded.proposed_developer,
 proposed_developer_id=excluded.proposed_developer_id,claimed_stage=excluded.claimed_stage,claimed_address=excluded.claimed_address,
 source_url=excluded.source_url,review_status='accepted',confidence=98,raw_claims=excluded.raw_claims,
 canonical_development_id=excluded.canonical_development_id,reviewer_notes=excluded.reviewer_notes,last_seen_at=now();

insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at)
select c.id,d.id,'confirmed','official_developer_project_page',98,c.source_id,
 jsonb_build_object('official_project_page',c.source_url,'official_registry_number',d.registry_number,
  'official_sales_status','Vendas Abertas','limitations','No individual unit stock or current price published.'),
 now()
from public.discovery_candidates c
join public.developments d on d.id=c.canonical_development_id
where c.external_key like 'official:%' and d.canonical_key in ('campina-grande|vistacampina','campina-grande|vistaborborema',
 'campina-grande|jardinsdaslavandas','campina-grande|jardinsdasazaleias')
on conflict(candidate_id) do update set development_id=excluded.development_id,match_status='confirmed',
 match_method=excluded.match_method,confidence=98,source_id=excluded.source_id,evidence=excluded.evidence,verified_at=now(),updated_at=now();

-- The Colinas site explicitly marks these two developments as sold out; keep them out of the sale pipeline.
update public.discovery_candidates c
set review_status='rejected',reviewer_notes=coalesce(c.reviewer_notes,'')||
 ' Excluído da oferta ativa: site oficial da incorporadora marca como Esgotado.',
 raw_claims=coalesce(raw_claims,'{}'::jsonb)||jsonb_build_object('official_sales_status','sold_out','official_source','https://colinasengenharia.com.br/empreendimentos-em-construcao/')
from public.data_sources s
where c.source_id=s.id and s.name='Colinas Engenharia - Site oficial de empreendimentos'
 and (c.candidate_name ilike '%Jardins dos Alecrins%' or c.candidate_name ilike '%Jardins dos Jacarandás%');

update public.data_sources set last_success_at=null,last_attempt_at=null,updated_at=now()
where name='BrasilAPI - Consulta CNPJ (agregador público)';
