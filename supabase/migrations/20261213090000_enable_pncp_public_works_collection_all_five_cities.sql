insert into public.sources
(code,name,category,base_url,access_method,terms_url,permission_status,reliability_level,default_frequency,is_active,notes)
values
('PNCP_PB_PUBLIC','Portal Nacional de Contratações Públicas — oportunidades e obras públicas na Paraíba',
 'government_public_data','https://pncp.gov.br/api/consulta/','public_api',
 'https://www.gov.br/pncp/pt-br/pncp/manuais/ManualPNCPAPIConsultasVerso1.0.pdf',
 'public_allowed',4,'weekly',true,
 'API pública oficial sem autenticação. Uso restrito a detectar avisos/contratações com termos de obras e infraestrutura nos cinco municípios. Evidência contextual, não comprova lançamento privado nem disponibilidade de unidades.')
on conflict (code) do update set permission_status='public_allowed',is_active=true,updated_at=now(),
 notes=excluded.notes,terms_url=excluded.terms_url;

insert into public.source_endpoints(source_id,code,endpoint_url,method,format,schedule_cron,is_enabled,access_notes)
select s.id,'pncp_publicacao_'||m.ibge_code,
 'https://pncp.gov.br/api/consulta/v1/contratacoes/publicacao','GET','json','15 11 * * 1',true,
 jsonb_build_object('municipality',m.name,'ibge_code',m.ibge_code,'modalities',jsonb_build_array(4,6,8),'window_days',7,'pages_per_modality',2,'filter','construction_and_infrastructure_keywords','evidentiary_limit','contextual_lead_only')::text
from public.sources s cross join public.municipalities m
where s.code='PNCP_PB_PUBLIC'
and m.ibge_code in ('2507507','2504009','2513703','2501807','2510808')
on conflict (source_id,code) do update set is_enabled=true,endpoint_url=excluded.endpoint_url,
 schedule_cron=excluded.schedule_cron,access_notes=excluded.access_notes;

create unique index if not exists discovery_candidates_source_external_uidx
on public.discovery_candidates(source_id,external_id);

select cron.unschedule(jobid) from cron.job where jobname='radar-pncp-public-works-weekly';
select cron.schedule(
 'radar-pncp-public-works-weekly','15 11 * * 1',
 $job$
 select net.http_post(
  url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-pncp-public-works-collector',
  headers := jsonb_build_object('Content-Type','application/json',
   'x-radar-cron-token',(select decrypted_secret from vault.decrypted_secrets where name='radar_cron_token' limit 1)),
  body := jsonb_build_object('trigger','weekly'),
  timeout_milliseconds := 2000
 );
 $job$
);