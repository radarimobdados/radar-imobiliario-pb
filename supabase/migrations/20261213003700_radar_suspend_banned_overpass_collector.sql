update public.data_sources set enabled=false,coverage_notes=coverage_notes||' Suspenso em 13/12/2026 após bloqueio permanente comunicado pelo endpoint Overpass. O snapshot já coletado permanece disponível; nenhuma nova tentativa automática será feita até autorização/novo provedor.'
where name='OpenStreetMap Overpass API';
update public.collection_schedules set enabled=false where name='weekly_campina_grande_refresh';
do $job$
declare existing_job_id bigint;
begin
 select jobid into existing_job_id from cron.job where jobname='radar-weekly-collector-monday' limit 1;
 if existing_job_id is not null then perform cron.unschedule(existing_job_id); end if;
end
$job$;