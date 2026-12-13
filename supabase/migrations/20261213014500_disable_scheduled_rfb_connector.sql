-- Stop the nationwide RFB CNPJ bulk import from all scheduled paths.
-- Keep the public dataset available only for controlled, on-demand company enrichment.
update public.collection_runs
set status='cancelled',
    finished_at=coalesce(finished_at,now()),
    error_message=coalesce(error_message,'Execução RFB interrompida; sem importação de dados.'),
    metadata=coalesce(metadata,'{}'::jsonb) || jsonb_build_object(
      'cancelled_by_user',true,'data_imported',false,
      'reconciled_reason','github_actions_run_cancelled','reconciled_at',now()
    )
where source_id='1f7bf5b1-e3ed-4605-87a7-b6276906ce4d' and status='running';

update public.source_endpoints
set is_enabled=false,
    access_notes=concat_ws(E'\n',nullif(access_notes,''),'Desativado da rotina automática. A RFB permanece disponível apenas para enriquecimento cadastral sob demanda.')
where source_id='1f7bf5b1-e3ed-4605-87a7-b6276906ce4d';

update public.connector_registry
set status='planned',schedule_cron=null,
    configuration=coalesce(configuration,'{}'::jsonb) || jsonb_build_object(
      'enabled',false,'mode','on_demand_only','import_policy','never_scheduled',
      'scope','enrich_company_after_development_discovery'
    ),updated_at=now()
where code='rfb_cnpj_bulk';
