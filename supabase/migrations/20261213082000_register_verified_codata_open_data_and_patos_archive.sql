update public.connector_registry
set configuration = configuration || jsonb_build_object(
  'verified_public_index_url','https://patos.pb.gov.br/servicos/diario-oficial',
  'verified_2026_archive_url','https://patos.pb.gov.br/servicos/portal_da_transparencia/publicacoes/p16_sectionid/336',
  'verified_2026_september_url','https://patos.pb.gov.br/servicos/portal_da_transparencia/publicacoes/p16_sectionid/389',
  'verified_at','2026-12-13',
  'technical_status','public_category_and_archive_pages_verified_pdf_parser_pilot_pending',
  'automation_enabled',false,'enabled',false,
  'next_gate','Testar extração PDF e paginação histórica; identificar links de meses mais recentes; validar termos e idempotência antes de ativar.'
), updated_at=now()
where code='patos_diario_oficial';

insert into public.connector_registry (code,name,connector_type,implementation_key,status,configuration)
values (
 'CODATA_PB_OPEN_DATA',
 'CODATA-PB — Portal Estadual de Dados Abertos',
 'api',
 'codata_pb_ckan_api',
 'planned',
 jsonb_build_object(
  'base_url','https://dadosabertos.codata.pb.gov.br/',
  'catalog_url','https://dadosabertos.codata.pb.gov.br/dataset/',
  'license','CC BY 4.0',
  'verified_at','2026-12-13',
  'verified_datasets',jsonb_build_array('Compras','Convênios','Despesas','Orçamento','Receita','Remuneração Servidores','Saúde'),
  'scope','contextual_company_and_public_contract_discovery_only',
  'automation_enabled',false,
  'enabled',false,
  'reason','Catálogo público confirmado, mas não há conjunto imobiliário específico identificado; testar API CKAN, esquema e cobertura territorial antes de implementar.',
  'next_gate','Obter package_search/package_show e testar recursos JSON para compras/contratos; avaliar se dados possuem CNPJ, município, objeto, datas e URL de origem.'
 )
)
on conflict (code) do update set
 name=excluded.name, connector_type=excluded.connector_type,
 implementation_key=excluded.implementation_key,
 configuration=public.connector_registry.configuration || excluded.configuration,
 updated_at=now();
