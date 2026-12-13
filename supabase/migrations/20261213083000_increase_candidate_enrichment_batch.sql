-- Increase throughput of the protected candidate-first pipeline.
update public.collection_schedules
set config=config||'{"batch_size":10,"directory_pages_per_run":3,"processing_interval_hours":3}'::jsonb,
    updated_at=now()
where name='every_3h_candidate_discovery_and_enrichment';
do $$
begin
 if exists(select 1 from cron.job where jobname='radar-candidate-discovery-enrichment-every-3h') then
  perform cron.unschedule((select jobid from cron.job where jobname='radar-candidate-discovery-enrichment-every-3h'));
 end if;
 perform cron.schedule(
  'radar-candidate-discovery-enrichment-every-3h',
  '15 */3 * * *',
  $job$select net.http_post(
   url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-candidate-enrichment-collector',
   headers := jsonb_build_object(
    'Content-Type','application/json',
    'x-radar-internal-token',(select token from public.radar_internal_job_tokens where job_name='candidate-enrichment')
   ),
   body := '{"limit":10}'::jsonb,
   timeout_milliseconds := 120000
  );$job$
 );
end $$;
