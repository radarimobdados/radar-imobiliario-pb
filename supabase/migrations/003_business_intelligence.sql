-- V003 — Radar Engine / Inteligência Empresarial
-- Pré-requisito: migrations 001 e 002 já executadas. Não reexecutar migrations anteriores.
-- Registra formalmente a fonte e o conector; não importa dados de CNPJ nesta migration.

insert into public.sources (
  code, name, category, base_url, access_method, permission_status,
  reliability_level, default_frequency, notes
) values (
  'RFB_CNPJ_PUBLICO',
  'Receita Federal — Dados Abertos do CNPJ',
  'government_registry',
  'https://dadosabertos.rfb.gov.br/CNPJ/',
  'bulk_download',
  'public_allowed',
  5,
  'monthly',
  'Cadastro público. CNAE é atividade declarada e não comprova incorporação, estoque ou venda de imóveis novos.'
)
on conflict (code) do update set
  name = excluded.name,
  base_url = excluded.base_url,
  access_method = excluded.access_method,
  notes = excluded.notes,
  updated_at = now();

insert into public.connector_registry (
  code, name, source_id, connector_type, implementation_key, status,
  configuration
)
select
  'rfb_cnpj_bulk',
  'Importador de arquivos públicos CNPJ',
  s.id,
  'bulk_download',
  'radar_worker.cnpj_importer',
  'ready',
  jsonb_build_object(
    'mode', 'manual_file_import',
    'municipalities_ibge', jsonb_build_array('2507507','2504009','2513703','2510808','2501807'),
    'cnae_filter', jsonb_build_array('4110700','4120400','6810201','6821801','6822600','4299599','4213800')
  )
from public.sources s
where s.code = 'RFB_CNPJ_PUBLICO'
on conflict (code) do update set
  source_id = excluded.source_id,
  name = excluded.name,
  implementation_key = excluded.implementation_key,
  configuration = excluded.configuration,
  updated_at = now();

create index if not exists companies_municipality_status_idx
  on public.companies(municipality_id, discovery_status);
create index if not exists company_cnaes_code_idx
  on public.company_cnaes(cnae_code);
create index if not exists raw_records_external_type_idx
  on public.raw_records(external_id, record_type);
