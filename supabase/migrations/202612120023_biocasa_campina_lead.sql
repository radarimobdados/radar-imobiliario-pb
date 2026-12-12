-- Additional Campina Grande lead from a broker listing; source remains secondary.
with src as (
  select id from public.sources where code='BIOCASA_JP_WEB'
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
