update public.source_endpoints
set schedule_cron = case code
 when 'pncp_publicacao_2507507' then '0 11 * * 1'
 when 'pncp_publicacao_2504009' then '0 11 * * 2'
 when 'pncp_publicacao_2513703' then '0 11 * * 3'
 when 'pncp_publicacao_2501807' then '0 11 * * 4'
 when 'pncp_publicacao_2510808' then '0 11 * * 5'
 else schedule_cron end
where code in ('pncp_publicacao_2507507','pncp_publicacao_2504009','pncp_publicacao_2513703','pncp_publicacao_2501807','pncp_publicacao_2510808');

select cron.unschedule(jobid) from cron.job where jobname in ('radar-pncp-public-works-weekly','radar-pncp-jp','radar-pncp-campina','radar-pncp-santa-rita','radar-pncp-bayeux','radar-pncp-patos');

select cron.schedule('radar-pncp-jp','0 11 * * 1',$job$ select net.http_post(url:='https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-pncp-public-works-collector?municipality_ibge=2507507',headers:=jsonb_build_object('Content-Type','application/json','x-radar-cron-token',(select decrypted_secret from vault.decrypted_secrets where name='radar_cron_token' limit 1)),body:='{}'::jsonb,timeout_milliseconds:=2000); $job$);
select cron.schedule('radar-pncp-campina','0 11 * * 2',$job$ select net.http_post(url:='https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-pncp-public-works-collector?municipality_ibge=2504009',headers:=jsonb_build_object('Content-Type','application/json','x-radar-cron-token',(select decrypted_secret from vault.decrypted_secrets where name='radar_cron_token' limit 1)),body:='{}'::jsonb,timeout_milliseconds:=2000); $job$);
select cron.schedule('radar-pncp-santa-rita','0 11 * * 3',$job$ select net.http_post(url:='https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-pncp-public-works-collector?municipality_ibge=2513703',headers:=jsonb_build_object('Content-Type','application/json','x-radar-cron-token',(select decrypted_secret from vault.decrypted_secrets where name='radar_cron_token' limit 1)),body:='{}'::jsonb,timeout_milliseconds:=2000); $job$);
select cron.schedule('radar-pncp-bayeux','0 11 * * 4',$job$ select net.http_post(url:='https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-pncp-public-works-collector?municipality_ibge=2501807',headers:=jsonb_build_object('Content-Type','application/json','x-radar-cron-token',(select decrypted_secret from vault.decrypted_secrets where name='radar_cron_token' limit 1)),body:='{}'::jsonb,timeout_milliseconds:=2000); $job$);
select cron.schedule('radar-pncp-patos','0 11 * * 5',$job$ select net.http_post(url:='https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-pncp-public-works-collector?municipality_ibge=2510808',headers:=jsonb_build_object('Content-Type','application/json','x-radar-cron-token',(select decrypted_secret from vault.decrypted_secrets where name='radar_cron_token' limit 1)),body:='{}'::jsonb,timeout_milliseconds:=2000); $job$);