-- Candidate-first discovery and enrichment pipeline
update public.data_sources
set configuration = configuration || '{"candidate_discovery":true,"pagination_parameter":"pagina","discovery_pages":3,"municipality":"Campina Grande","cnae":"4110700"}'::jsonb,
    updated_at=now()
where name='CNPJDato - CNAE 4110-7/00 Campina Grande';

insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'CNPJDados - Incorporadoras Campina Grande','business_directory',
'https://cnpjdados.com/empresas/pb/campina-grande/incorporadoras','public_web',
'Diretório secundário para descobrir filiais/SPEs e nomes fantasia de incorporadoras; cada CNPJ deve ser validado na BrasilAPI antes de criar cadastro canônico.',
true,'weekly',0.55,
'{"candidate_discovery":true,"pagination_parameter":"pagina","discovery_pages":3,"municipality":"Campina Grande","cnae":"4110700","evidence_class":"secondary_directory"}'::jsonb
where not exists(select 1 from public.data_sources where name='CNPJDados - Incorporadoras Campina Grande');

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
select 'every_3h_candidate_discovery_and_enrichment','15 */3 * * *','America/Fortaleza',true,
'{"function":"radar-candidate-enrichment-collector","batch_size":20,"discover_cnpj_directories":true,"verify_cnpj":true,"enrich_existing_candidates":true,"auto_materialize_internal_broker_only":true,"public_catalog":false}'::jsonb
where not exists(select 1 from public.collection_schedules where name='every_3h_candidate_discovery_and_enrichment');

do $$
begin
 if not exists(select 1 from cron.job where jobname='radar-candidate-discovery-enrichment-every-3h') then
  perform cron.schedule(
   'radar-candidate-discovery-enrichment-every-3h',
   '15 */3 * * *',
   $job$select net.http_post(
    url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-candidate-enrichment-collector',
    headers := jsonb_build_object('Content-Type','application/json'),
    body := '{"limit":20}'::jsonb,
    timeout_milliseconds := 120000
   );$job$
  );
 end if;
end $$;
