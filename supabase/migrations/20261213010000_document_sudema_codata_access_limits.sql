-- Registra a verificação técnica de acesso às fontes SUDEMA e CODATA.
-- Nenhuma fonte é ativada por esta migração: os endpoints permanecem desabilitados.
update public.sources
set notes = notes || E'\n\nVerificação técnica em 12/12/2026: interface SIGSUDEMA confirma consulta pública, mas o catálogo de geosserviços consultado lista camadas ambientais e não identifica camada/endpoint público de licenças imobiliárias. Manter inativa até obter endpoint documentado, validar termos e testar extração real.'
where code = 'SUDEMA_SIGWEB_LICENCAS';

update public.source_endpoints
set access_notes = 'Interface pública identificada. Catálogo de geosserviços consultado lista camadas ambientais, sem endpoint de licenças/empreendimentos identificado. Endpoint de consulta ainda não comprovado; manter desabilitado até documentação técnica, autorização/termos e teste repetível.'
where source_id = (select id from public.sources where code = 'SUDEMA_SIGWEB_LICENCAS')
  and code = 'mapa_consulta_licencas';

update public.sources
set notes = notes || E'\n\nVerificação técnica em 12/12/2026: Swagger lista GET /receita/empresas_ativas_pb, mas a página pública de Empresas Ativas informa base ainda não sincronizada e zero registros. Não usar até sincronização, schema e consulta real serem testados.'
where code = 'PB_REDESIM_LICENCIAMENTO_CNPJ';

update public.source_endpoints
set access_notes = 'Interface pública identificada. Não confundir com API operacional de empresas ativas: página estadual consultada informa base ainda não sincronizada/zero registros. Manter desabilitado até dados disponíveis, schema, termos e limites serem validados.'
where source_id = (select id from public.sources where code = 'PB_REDESIM_LICENCIAMENTO_CNPJ')
  and code = 'consulta_licenciamento_estabelecimento';

update public.connector_registry
set configuration = configuration || jsonb_build_object(
      'technical_status', 'blocked_pending_documented_public_endpoint',
      'verified_at', '2026-12-12',
      'automation_enabled', false
    ),
    status = 'planned',
    schedule_cron = null
where code in ('SUDEMA_LICENCAS_DISCOVERY', 'SUDEMA_SIGWEB_LICENCAS_DISCOVERY');
