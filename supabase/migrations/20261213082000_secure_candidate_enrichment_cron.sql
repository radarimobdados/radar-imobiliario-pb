-- Secure the automated candidate discovery/enrichment Edge Function.
-- The internal token is generated once in Postgres and never stored in source control.
create table if not exists public.radar_internal_job_tokens (
 job_name text primary key,
 token text not null,
 created_at timestamptz not null default now()
);
alter table public.radar_internal_job_tokens enable row level security;
revoke all on public.radar_internal_job_tokens from anon, authenticated;
grant select on public.radar_internal_job_tokens to service_role;
insert into public.radar_internal_job_tokens(job_name,token)
values('candidate-enrichment',encode(gen_random_bytes(32),'hex'))
on conflict(job_name) do nothing;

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
   body := '{"limit":6}'::jsonb,
   timeout_milliseconds := 120000
  );$job$
 );
end $$;
