alter table public.developers add column if not exists registered_address jsonb;
alter table public.developers add column if not exists registered_phone text;
alter table public.developers add column if not exists registered_email text;
alter table public.developers add column if not exists cnae_primary_code text;
alter table public.developers add column if not exists cnae_primary_description text;
alter table public.developers add column if not exists registration_status text;
alter table public.developers add column if not exists registration_status_code integer;
alter table public.developers add column if not exists registration_status_date date;
alter table public.developers add column if not exists cnpj_verified_at timestamptz;
alter table public.developers add column if not exists cnpj_data_source_id uuid references public.data_sources(id) on delete set null;

create table if not exists public.cnpj_verifications(
 id uuid primary key default gen_random_uuid(),
 developer_id uuid not null references public.developers(id) on delete cascade,
 source_id uuid not null references public.data_sources(id) on delete restrict,
 cnpj text not null,
 http_status integer not null,
 legal_name text,
 trade_name text,
 registration_status text,
 registration_status_code integer,
 registration_status_date date,
 cnae_primary_code text,
 cnae_primary_description text,
 registered_address jsonb,
 registered_phone text,
 registered_email text,
 capital_social numeric,
 raw_payload jsonb,
 error_message text,
 observed_at timestamptz not null default now()
);
create index if not exists cnpj_verifications_developer_time_idx on public.cnpj_verifications(developer_id,observed_at desc);
create index if not exists cnpj_verifications_cnpj_idx on public.cnpj_verifications(cnpj,observed_at desc);
alter table public.cnpj_verifications enable row level security;
grant all privileges on table public.cnpj_verifications to service_role;

create or replace view public.developer_cnpj_latest
with (security_invoker=true) as
select distinct on (v.developer_id) v.developer_id,d.trade_name,d.legal_name,v.cnpj,v.http_status,v.registration_status,v.registration_status_code,v.registration_status_date,
v.cnae_primary_code,v.cnae_primary_description,v.registered_address,v.registered_phone,v.registered_email,v.capital_social,v.observed_at,v.error_message
from public.cnpj_verifications v join public.developers d on d.id=v.developer_id
order by v.developer_id,v.observed_at desc;
revoke all on public.developer_cnpj_latest from anon,authenticated;
grant select on public.developer_cnpj_latest to service_role;

insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'BrasilAPI - Consulta CNPJ (agregador público)','public_data_aggregator','https://brasilapi.com.br/api/cnpj/v1/','public_api',
'Consulta secundária de dados públicos do CNPJ baseada em dados da Receita Federal; projeto open-source voluntário, sujeito a instabilidade e bloqueios; não substitui comprovante oficial.',true,'weekly',70,
'{"endpoint_template":"https://brasilapi.com.br/api/cnpj/v1/{cnpj}","user_agent":"RadarImobiliarioPB/1.0","max_concurrency":3,"delay_between_batches_ms":1000}'::jsonb
where not exists(select 1 from public.data_sources where name='BrasilAPI - Consulta CNPJ (agregador público)');

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
select 'weekly_cnpj_verification','0 7 30 * * 1','America/Fortaleza',true,
'{"function":"radar-cnpj-verification-collector","purpose":"Refresh public CNPJ registration and contact data for known developers/SPEs."}'::jsonb
where not exists(select 1 from public.collection_schedules where name='weekly_cnpj_verification');

do $job$
declare existing_job_id bigint;
begin
 select jobid into existing_job_id from cron.job where jobname='radar-weekly-cnpj-verification-monday' limit 1;
 if existing_job_id is not null then perform cron.unschedule(existing_job_id); end if;
 perform cron.schedule('radar-weekly-cnpj-verification-monday','30 10 * * 1',
 $cmd$select net.http_post(url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-cnpj-verification-collector',
 headers := jsonb_build_object('Content-Type','application/json'),body := '{}'::jsonb);$cmd$);
end
$job$;