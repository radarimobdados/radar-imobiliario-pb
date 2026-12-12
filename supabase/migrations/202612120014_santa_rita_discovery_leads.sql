-- Seed secondary discovery leads for Santa Rita; all remain unverified.
with src as (
  select id from public.sources where code='SANTA_RITA_CNPJ_DISCOVERY'
), mun as (
  select id from public.municipalities where ibge_code='2513703'
), leads(external_id,candidate_name,neighborhood_hint,entity_hint) as (
  values
  ('sr_ipanema_residence','Ipanema Residence','Loteamento Nice','CNAE de incorporação informado por diretório secundário'),
  ('sr_residencial_rubi','Residencial Rubi','Conjunto Eytel Santiago','CNAE de incorporação informado por diretório secundário'),
  ('sr_plano_de_vida_vii','Plano de Vida VII','Portal de Tibiri','Nome fantasia de filial informado por diretório secundário'),
  ('sr_residencial_aretha','Residencial Aretha',null,'SPE com nome de empreendimento informado por diretório secundário'),
  ('sr_solar_do_tibiri_ii','Residencial Solar do Tibiri II','Tibiri','Nome de empreendimento informado por diretório secundário'),
  ('sr_edifique_iv','Condomínio Residencial Edifique IV','Plano de Vida 5ª Etapa / Portal de Tibiri','Nome de empreendimento informado por diretório secundário'),
  ('sr_vista_do_vale_iv','Condomínio Vista do Vale IV','Vista do Vale','Nome de empreendimento informado por diretório secundário'),
  ('sr_vista_do_vale_v','Vista do Vale V','Vista do Vale','Nome de empreendimento informado por diretório secundário'),
  ('sr_vista_do_vale_vi','Condomínio Vista do Vale VI','Vista do Vale','Nome de empreendimento informado por diretório secundário'),
  ('sr_vista_do_vale_ii','Loteamento Vista do Vale II','Loteamento Vista do Vale','Nome de loteamento informado por diretório secundário'),
  ('sr_residencial_ushuaia','Residencial Ushuaia','Portal de Tibiri','Nome de empreendimento informado por diretório secundário'),
  ('sr_residencial_alpha_iv','Residencial Alpha IV','Loteamento Plano de Vida 5','Nome de empreendimento informado por diretório secundário')
)
insert into public.discovery_candidates
(candidate_type,source_id,external_id,candidate_name,municipality_id,candidate_payload,review_status)
select
'development',src.id,leads.external_id,leads.candidate_name,mun.id,
jsonb_build_object(
 'source_url','https://cnpjdados.com/empresas/pb/santa-rita/incorporadoras',
 'source_type','secondary_cnpj_directory',
 'observed_on','2026-12-12',
 'confidence','D',
 'claim_status','lead_only',
 'neighborhood_hint',leads.neighborhood_hint,
 'entity_hint',leads.entity_hint,
 'validation_required',jsonb_build_array('confirmar CNPJ e situação diretamente na RFB','identificar incorporador/construtor responsável','localizar aprovação municipal e registro do empreendimento','confirmar se é produto novo e se há unidades efetivamente à venda')
),
'needs_review'
from src cross join mun cross join leads
where not exists (
 select 1 from public.discovery_candidates d
 where d.source_id=src.id and d.external_id=leads.external_id
);
