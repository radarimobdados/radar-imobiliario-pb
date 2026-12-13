do $job$
declare existing_job_id bigint;
begin
  select jobid into existing_job_id from cron.job where jobname='radar-weekly-property-discovery-monday' limit 1;
  if existing_job_id is not null then perform cron.unschedule(existing_job_id); end if;
  perform cron.schedule(
    'radar-weekly-property-discovery-monday',
    '30 9 * * 1',
    $cmd$select net.http_post(
      url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-weekly-property-discovery',
      headers := jsonb_build_object('Content-Type','application/json'),
      body := '{}'::jsonb
    );$cmd$
  );
end
$job$;

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
select 'weekly_property_source_discovery','30 6 * * 1','America/Fortaleza',true,
'{"function":"radar-weekly-property-discovery","purpose":"Refresh public developer/listing/catalog pages and discover candidate developments in Campina Grande only."}'::jsonb
where not exists(select 1 from public.collection_schedules where name='weekly_property_source_discovery');