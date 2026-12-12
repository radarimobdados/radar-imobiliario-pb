-- Secondary directory of Campina Grande incorporation CNPJ branches; leads only, no CNPJ data promoted.
insert into public.sources
(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('CAMPINA_CNPJ_DISCOVERY','Campina Grande — diretório secundário de CNPJs com CNAE de incorporação','secondary_business_directory','https://cnpjdato.com/municipio/pb/campina-grande/cnae/4110700','public_web_portal','to_review',1,'monthly',false,'Somente pista para nomes de filiais/SPEs e empreendimentos. Não usar como cadastro oficial; validar diretamente na Receita e em fonte primária.')
on conflict (code) do update set
name=excluded.name,category=excluded.category,base_url=excluded.base_url,
access_method=excluded.access_method,permission_status=excluded.permission_status,
reliability_level=excluded.reliability_level,default_frequency=excluded.default_frequency,
is_active=false,notes=excluded.notes,updated_at=now();

insert into public.source_endpoints
(source_id,code,endpoint_url,method,format,is_enabled,access_notes)
select id,'campina_cnae_4110700_directory','https://cnpjdato.com/municipio/pb/campina-grande/cnae/4110700','GET','html',false,
'Diretório secundário, somente descoberta de nomes. Não ingerir CNPJ como dado validado; cruzar na base oficial da Receita.'
from public.sources where code='CAMPINA_CNPJ_DISCOVERY'
on conflict (source_id,code) do update set
endpoint_url=excluded.endpoint_url,method=excluded.method,format=excluded.format,
is_enabled=false,access_notes=excluded.access_notes;

insert into public.connector_registry
(code,name,source_id,connector_type,implementation_key,status,configuration)
select 'campina_cnpj_secondary_discovery','Campina Grande — pistas secundárias de incorporadoras',id,'web_public',
'radar_worker.campina_cnpj_secondary_discovery','planned',
'{"scope":"discovery_leads_only","auth":"none","enabled":false}'::jsonb
from public.sources where code='CAMPINA_CNPJ_DISCOVERY'
on conflict (code) do update set
name=excluded.name,source_id=excluded.source_id,connector_type=excluded.connector_type,
implementation_key=excluded.implementation_key,status='planned',configuration=excluded.configuration;

with src as (
  select id from public.sources where code='CAMPINA_CNPJ_DISCOVERY'
), mun as (
  select id from public.municipalities where ibge_code='2504009'
), leads(external_id,candidate_name,neighborhood_hint,company_hint) as (
  values
  ('w_smart_parque','W Smart Parque',null,'W Smart W1 Empreendimentos Imobiliários SPE Ltda.'),
  ('inspire_itarare_ii','Inspire Itararé Residence II','Jardim Itararé','Plano Incorporações Ltda.'),
  ('solar_dos_bosques','Residencial Solar dos Bosques','Serrotão','Vivat Construções e Engenharia Ltda.'),
  ('alpha_das_figueiras_i','Residencial Alpha das Figueiras I','Acácio Figueiredo','Alpha Construções Ltda.'),
  ('paradise_residence','Paradise Residence','Serrotão','Dutra Construções e Empreendimentos Ltda.'),
  ('casa_nova_vi','Residencial Casa Nova VI','Serrotão','MS Construções e Empreendimentos Ltda.'),
  ('nossa_senhora_merces','Residencial Nossa Senhora das Mercês','Novo Bodocongó',null),
  ('novo_bosque_xv','Residencial Novo Bosque XV',null,null),
  ('vibe_02','Condomínio Residencial Vibe 02','Dinamérica',null),
  ('executar_xxii','Residencial Executar XXII','Três Irmãs',null),
  ('mirante_dos_bosques_2','Residencial Mirante dos Bosques 2','Serrotão',null),
  ('reserva_vale_unita','Reserva do Vale Unita','Alto Branco',null)
)
insert into public.discovery_candidates
(candidate_type,source_id,external_id,candidate_name,municipality_id,candidate_payload,review_status)
select
  'development',src.id,'campina_cnpj_'||leads.external_id,leads.candidate_name,mun.id,
  jsonb_build_object(
    'source_url','https://cnpjdato.com/municipio/pb/campina-grande/cnae/4110700',
    'source_type','secondary_cnpj_directory',
    'observed_on','2026-12-12',
    'confidence','D',
    'claim_status','cnae_incorporation_branch_lead_only',
    'neighborhood_hint',leads.neighborhood_hint,
    'company_hint',leads.company_hint,
    'validation_required',jsonb_build_array(
      'localizar CNPJ e situação cadastral na base oficial RFB',
      'confirmar nome e responsabilidade da SPE/incorporadora',
      'buscar registro de incorporação, alvará ou documento oficial do projeto',
      'confirmar se é produto novo e se existem unidades à venda'
    )
  ),
  'needs_review'
from src cross join mun cross join leads
where not exists (
  select 1 from public.discovery_candidates d
  where d.source_id=src.id and d.external_id='campina_cnpj_'||leads.external_id
);
