-- Do not run the synchronous database HTTP collector: BCB call exceeded
-- the extension's 5-second timeout. A tested Edge Function collector is required.
select cron.unschedule('radar-bcb-sgs-weekly');
update public.source_endpoints
set is_enabled=false,
    access_notes=coalesce(access_notes,'')||E'\nSuspenso: chamada HTTP síncrona do banco excedeu timeout de 5s; aguarda coletor Edge Function assíncrono testado.'
where code in ('sgs_selic_meta_432','sgs_ipca_mensal_433');
