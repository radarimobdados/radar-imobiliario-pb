insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
select 'weekly_cehap_pdf_refresh','0 8 * * 1','America/Fortaleza',true,
'{"function":"radar-cehap-document-collector","purpose":"Refresh official CEHAP homologation document evidence for Campina Grande."}'::jsonb
where not exists(select 1 from public.collection_schedules where name='weekly_cehap_pdf_refresh');

do $job$
declare existing_job_id bigint;
begin
 select jobid into existing_job_id from cron.job where jobname='radar-weekly-cehap-pdf-refresh-monday' limit 1;
 if existing_job_id is not null then perform cron.unschedule(existing_job_id); end if;
 perform cron.schedule('radar-weekly-cehap-pdf-refresh-monday','0 11 * * 1',
 $cmd$select net.http_post(url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-cehap-document-collector',
 headers := jsonb_build_object('Content-Type','application/json'),body := '{}'::jsonb);$cmd$);
end
$job$;