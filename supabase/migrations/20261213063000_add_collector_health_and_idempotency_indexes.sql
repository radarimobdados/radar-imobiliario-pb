create unique index if not exists raw_records_endpoint_external_id_uidx
on public.raw_records(endpoint_id, external_id)
where endpoint_id is not null and external_id is not null;

create unique index if not exists market_indicator_observations_natural_key_uidx
on public.market_indicator_observations(indicator_id, coalesce(municipality_id, '00000000-0000-0000-0000-000000000000'::uuid), observed_date);

create or replace view public.app_radar_collector_health
with (security_barrier = true)
as
select s.id as source_id,s.code as source_code,s.name as source_name,s.permission_status,
s.is_active as source_active,se.id as endpoint_id,se.code as endpoint_code,se.endpoint_url,
se.format,se.is_enabled,se.schedule_cron,se.last_checked_at,latest.status as latest_status,
latest.started_at as latest_started_at,latest.finished_at as latest_finished_at,
latest.records_seen,latest.records_new,latest.records_changed,latest.records_rejected,latest.error_message
from public.sources s
left join public.source_endpoints se on se.source_id=s.id
left join lateral (
 select cr.status,cr.started_at,cr.finished_at,cr.records_seen,cr.records_new,cr.records_changed,cr.records_rejected,cr.error_message
 from public.collection_runs cr where cr.endpoint_id=se.id order by cr.started_at desc nulls last limit 1
) latest on true
where public.is_staff();
grant select on public.app_radar_collector_health to authenticated;
