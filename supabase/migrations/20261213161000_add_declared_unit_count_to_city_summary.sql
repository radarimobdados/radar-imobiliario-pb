create or replace view public.app_radar_city_summary
with (security_invoker=true, security_barrier=true) as
select m.id as municipality_id,m.ibge_code,m.name as municipality_name,
coalesce(c.candidate_count,0) as candidate_count,coalesce(c.pending_review_count,0) as pending_review_count,
coalesce(d.development_count,0) as development_count,coalesce(d.verified_development_count,0) as verified_development_count,
coalesce(u.unit_count,0) as unit_count,coalesce(o.offer_count,0) as offer_count,
coalesce(mi.indicator_count,0) as indicator_count,mi.latest_indicator_date,
cr.last_collection_at,cr.last_collection_status,coalesce(cr.last_records_seen,0) as last_records_seen,
coalesce(cr.last_records_new,0) as last_records_new,
coalesce(du.declared_unit_count,0) as declared_unit_count
from public.municipalities m
left join (select municipality_id,count(*) as candidate_count,count(*) filter(where review_status='needs_review') as pending_review_count from public.discovery_candidates group by municipality_id) c on c.municipality_id=m.id
left join (select municipality_id,count(*) as development_count,count(*) filter(where verification_status='verified') as verified_development_count from public.developments group by municipality_id) d on d.municipality_id=m.id
left join (select d.municipality_id,count(u.id) as unit_count from public.developments d left join public.units u on u.development_id=d.id group by d.municipality_id) u on u.municipality_id=m.id
left join (select d.municipality_id,count(o.id) as offer_count from public.developments d left join public.unit_offers o on o.development_id=d.id group by d.municipality_id) o on o.municipality_id=m.id
left join (select municipality_id,count(*) as indicator_count,max(observed_date) as latest_indicator_date from public.market_indicator_observations group by municipality_id) mi on mi.municipality_id=m.id
left join (select municipality_id,sum(coalesce(total_units,0)) as declared_unit_count from public.developments group by municipality_id) du on du.municipality_id=m.id
left join (
 select distinct on (right(e.code,7)) right(e.code,7) as ibge_code,r.started_at as last_collection_at,r.status as last_collection_status,r.records_seen as last_records_seen,r.records_new as last_records_new
 from public.source_endpoints e join public.collection_runs r on r.endpoint_id=e.id
 where e.code like 'pncp_publicacao_%'
 order by right(e.code,7),r.started_at desc
) cr on cr.ibge_code=m.ibge_code
where m.is_active=true;