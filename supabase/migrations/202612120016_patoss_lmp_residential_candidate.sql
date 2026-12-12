-- Patos: official environmental preliminary license indicates a residential building.
with src as (
  select id from public.sources where code='PATOS_SERVICOS'
), mun as (
  select id from public.municipalities where ibge_code='2510808'
)
insert into public.discovery_candidates
(candidate_type,source_id,external_id,candidate_name,municipality_id,candidate_payload,review_status)
select
  'development', src.id, 'patos_lmp_002_2025',
  'Edifício residencial — Construtora Almeida Incorporação e Serviços Ltda.',
  mun.id,
  jsonb_build_object(
    'source_url','https://patos.pb.gov.br/images/arquivos/documentos/1769172529.pdf',
    'source_type','official_municipal_environmental_license_report',
    'observed_on','2026-12-12',
    'confidence','B',
    'claim_status','preliminary_environmental_license_only',
    'license_type','Licença Municipal de Prévia',
    'license_number','LMP-002/2025',
    'protocol','2025/344',
    'applicant','Construtora Almeida Incorporacao e Servicos Ltda',
    'request_date','2025-09-25',
    'issue_date','2025-10-21',
    'expiry_date','2026-04-10',
    'project_description','Edifício residencial de 9 pavimentos, com garagem em semi-subsolo e térreo, seis pavimentos de apartamentos e área de lazer na cobertura.',
    'address_hint','Av. Juvenal Lúcio, travessa, quadra Fusão 11-12, bairro Belo Horizonte, Patos-PB, CEP 58704-500',
    'validation_required',jsonb_build_array(
      'confirmar se houve licença de instalação ou renovação após 10/04/2026',
      'localizar alvará municipal de construção e aprovação do projeto',
      'identificar CNPJ e responsável técnico diretamente em fonte oficial',
      'confirmar se o edifício é comercializado como produto novo e se há unidades disponíveis'
    )
  ),
  'needs_review'
from src cross join mun
where not exists (
  select 1 from public.discovery_candidates d
  where d.source_id=src.id and d.external_id='patos_lmp_002_2025'
);
