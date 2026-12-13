do $$
declare v_job_id bigint;
begin
  for v_job_id in select jobid from cron.job where jobname='radar-weekly-collector-monday' loop
    perform cron.unschedule(v_job_id);
  end loop;
  perform cron.schedule(
    'radar-weekly-collector-monday',
    '0 9 * * 1',
    $job$select net.http_post(
      url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-weekly-collector',
      headers := jsonb_build_object('Content-Type','application/json'),
      body := '{}'::jsonb
    );$job$
  );
end $$;
update public.collection_schedules
set enabled=true,cron_expression='0 6 * * 1',timezone='America/Fortaleza'
where name='weekly_campina_grande_refresh';
