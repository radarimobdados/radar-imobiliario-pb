create extension if not exists pg_net with schema extensions;
select vault.create_secret(encode(gen_random_bytes(32), 'hex'), 'radar_cron_token');
create or replace function public.verify_radar_cron_token(p_token text)
returns boolean language sql security definer set search_path = public, vault stable
as $$ select coalesce(p_token <> '' and p_token = (select decrypted_secret from vault.decrypted_secrets where name = 'radar_cron_token' limit 1), false); $$;
revoke all on function public.verify_radar_cron_token(text) from public, anon, authenticated;
grant execute on function public.verify_radar_cron_token(text) to service_role;
update public.source_endpoints set is_enabled = true, schedule_cron = '0 11 * * 1',
access_notes = regexp_replace(coalesce(access_notes,''), E'\\nAutomação suspensa:.*$', '') || E'\\nColeta via Edge Function assíncrona; execução semanal segunda-feira 08:00 America/Fortaleza. API pública oficial, somente leitura.'
where code in ('sgs_selic_meta_432','sgs_ipca_mensal_433');
select cron.schedule('radar-bcb-sgs-weekly-edge','0 11 * * 1',$job$
select net.http_post(url := 'https://eftakdnrioyeuwtxbpzv.supabase.co/functions/v1/radar-bcb-sgs-collector',
headers := jsonb_build_object('Content-Type','application/json','x-radar-cron-token',(select decrypted_secret from vault.decrypted_secrets where name='radar_cron_token' limit 1)),
body := jsonb_build_object('trigger','weekly'),timeout_milliseconds := 2000);
$job$);