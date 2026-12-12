-- Align connector metadata with the scheduled competence-aware importer.
update public.connector_registry cr
set configuration = coalesce(configuration, '{}'::jsonb) || jsonb_build_object(
      'mode', 'weekly_auto_if_new_competence',
      'schedule', 'weekly_metadata_check',
      'import_policy', 'only_on_new_monthly_competence',
      'automatic_company_import', true
    ),
    updated_at = now()
from public.sources s
where cr.source_id = s.id
  and s.code = 'RFB_CNPJ_PUBLICO'
  and cr.code = 'rfb_cnpj_bulk';
