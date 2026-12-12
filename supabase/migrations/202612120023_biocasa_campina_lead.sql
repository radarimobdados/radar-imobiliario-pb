-- Register a distinct Biocasa Campina Grande source; do not attribute it to the João Pessoa source.
insert into public.sources
(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('BIOCASA_CG_WEB','Biocasa Imob — lançamentos em Campina Grande','commercial_listing','https://biocasaimob.com.br/lancamentos?cidade=Campina+Grande&uf=PB','public_web_portal','to_review',3,'weekly',false,'Fonte secundária de descoberta. Listagens não confirmam estoque, preço atual ou status documental; validar com incorporadora.')
on conflict (code) do update set
name=excluded.name,category=excluded.category,base_url=excluded.base_url,
access_method=excluded.access_method,permission_status=excluded.permission_status,
reliability_level=excluded.reliability_level,default_frequency=excluded.default_frequency,
is_active=false,notes=excluded.notes,updated_at=now();

insert into public.source_endpoints
(source_id,code,endpoint_url,method,format,is_enabled,access_notes)
select id,'biocasa_campina_lancamentos','https://biocasaimob.com.br/lancamentos?cidade=Campina+Grande&uf=PB','GET','html',false,
'Listagem pública secundária. Coleta desabilitada até revisão de termos, formato e limites; usar apenas para descobrir candidatos.'
from public.sources where code='BIOCASA_CG_WEB'
on conflict (source_id,code) do update set
endpoint_url=excluded.endpoint_url,method=excluded.method,format=excluded.format,
is_enabled=false,access_notes=excluded.access_notes;

insert into public.connector_registry
(code,name,source_id,connector_type,implementation_key,status,configuration)
select 'biocasa_campina_discovery','Biocasa Campina Grande — descoberta de lançamentos',id,'web_public',
'radar_worker.biocasa_campina_discovery','planned',
'{"scope":"public_listing_discovery_only","auth":"none","enabled":false}'::jsonb
from public.sources where code='BIOCASA_CG_WEB'
on conflict (code) do update set
name=excluded.name,source_id=excluded.source_id,connector_type=excluded.connector_type,
implementation_key=excluded.implementation_key,status='planned',configuration=excluded.configuration;

update public.discovery_candidates
set source_id=(select id from public.sources where code='BIOCASA_CG_WEB')
where external_id='biocasa_cg_life_jardim_tavares';

-- Additional Campina Grande lead from a broker listing; source remains secondary.
with src as (
  select id from public.sources where code='BIOCASA_CG_WEB'
), mun as (
  select id from public.municipalities where ibge_code='2504009'
)
insert into public.discovery_candidates
(candidate_type,source_id,external_id,candidate_name,municipality_id,candidate_payload,review_status)
select
  'development',src.id,'biocasa_cg_life_jardim_tavares',
  'Life Jardim Tavares Residence',mun.id,
  jsonb_build_object(
    'source_url','https://biocasaimob.com.br/lancamentos?cidade=Campina+Grande&estagio=planta&uf=PB',
    'source_type','broker_listing_aggregator',
    'observed_on','2026-12-12',
    'confidence','C',
    'claim_status','listed_as_off_plan_by_broker',
    'neighborhood_hint','Jardim Tavares',
    'bedrooms_hint','2',
    'delivery_date_hint','2028-05-31',
    'validation_required',jsonb_build_array(
      'confirmar diretamente com Plano Incorporações',
      'validar CNPJ e registro de incorporação',
      'confirmar estágio e previsão de entrega',
      'confirmar unidades novas disponíveis'
    )
  ),
  'needs_review'
from src cross join mun
where not exists (
  select 1 from public.discovery_candidates d
  where d.source_id=src.id and d.external_id='biocasa_cg_life_jardim_tavares'
);
