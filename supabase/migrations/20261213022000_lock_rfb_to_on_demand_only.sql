-- Replace legacy RFB bulk-import settings with a strict on-demand-only policy.
update public.connector_registry
set status='planned',
    schedule_cron=null,
    configuration='{"enabled":false,"mode":"on_demand_only","import_policy":"never_scheduled","scope":"validate_cnpj_for_company_already_identified_from_a_development"}'::jsonb,
    updated_at=now()
where code='rfb_cnpj_bulk';
