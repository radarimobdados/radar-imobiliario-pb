-- Single-city scope: Campina Grande (IBGE 2504009).
-- Historical migrations are intentionally retained; current operational records are cleaned.
begin;
delete from public.development_approval_events e using public.development_approvals a join public.developments d on d.id=a.development_id where e.approval_id=a.id and d.municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.development_approvals a using public.developments d where a.development_id=d.id and d.municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.development_land_parcels where municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.development_inventory_snapshots s using public.developments d where s.development_id=d.id and d.municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.lead_inquiries l using public.developments d where l.development_id=d.id and d.municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.property_visit_requests v using public.developments d where v.development_id=d.id and d.municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.development_companies dc where dc.development_id in (select id from public.developments where municipality_id <> (select id from public.municipalities where ibge_code='2504009')) or dc.company_id in (select id from public.companies where municipality_id <> (select id from public.municipalities where ibge_code='2504009'));
delete from public.raw_records r where exists (select 1 from public.discovery_candidates c where c.raw_record_id=r.id and c.municipality_id <> (select id from public.municipalities where ibge_code='2504009')) and not exists (select 1 from public.discovery_candidates c where c.raw_record_id=r.id and c.municipality_id = (select id from public.municipalities where ibge_code='2504009'));
delete from public.discovery_candidates where municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.market_indicator_observations where municipality_id is not null and municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.source_municipality_coverage where municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.developments where municipality_id <> (select id from public.municipalities where ibge_code='2504009');
delete from public.companies where municipality_id <> (select id from public.municipalities where ibge_code='2504009');
update public.municipalities set is_active=(ibge_code='2504009') where state_code='PB';
do $$ begin if exists(select 1 from cron.job where jobid=19) then perform cron.unschedule(19); end if; if exists(select 1 from cron.job where jobid=21) then perform cron.unschedule(21); end if; if exists(select 1 from cron.job where jobid=22) then perform cron.unschedule(22); end if; if exists(select 1 from cron.job where jobid=23) then perform cron.unschedule(23); end if; end $$;
grant execute on function public.is_staff() to authenticated;
grant execute on function public.is_admin() to authenticated;
commit;
