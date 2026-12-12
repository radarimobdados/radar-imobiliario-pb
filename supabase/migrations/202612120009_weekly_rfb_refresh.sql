-- Weekly metadata check; bulk import runs only when a new monthly competence appears.
update public.connector_registry cr
set schedule_cron = '15 12 * * 1',
    status = 'ready',
    configuration = coalesce(configuration, '{}'::jsonb) || jsonb_build_object(
      'schedule', 'weekly_metadata_check',
      'import_policy', 'only_on_new_monthly_competence',
      'automatic_company_import', true
    ),
    updated_at = now()
from public.sources s
where cr.source_id = s.id
  and s.code = 'RFB_CNPJ_PUBLICO'
  and cr.code = 'rfb_cnpj_bulk';

update public.source_endpoints se
set is_enabled = true,
    schedule_cron = '15 12 * * 1',
    access_notes = 'Consulta pública semanal de metadados WebDAV. Download e importação só ocorrem quando uma nova competência mensal é detectada, com limites de tamanho, espaço temporário e validação de integridade.'
from public.sources s
where se.source_id = s.id
  and s.code = 'RFB_CNPJ_PUBLICO'
  and se.code = 'public_webdav_metadata';
