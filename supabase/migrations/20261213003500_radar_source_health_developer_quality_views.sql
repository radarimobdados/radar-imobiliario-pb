update public.data_sources set enabled=false,coverage_notes=coverage_notes||' Coleta automática pausada em 13/12/2026: diretório respondeu HTTP 403; manter registro manual e reativar somente se houver acesso público permitido.'
where name='Construart - Perfil empresarial';

update public.developers set sales_whatsapp='(83) 9108-5113'
where identity_key='brand:fronteira-engenharia' and sales_whatsapp is null;

create or replace view public.internal_developer_directory
with (security_invoker=true) as
select id,legal_name,trade_name,cnpj,website_url,sales_phone,sales_whatsapp,sales_email,address,notes,
registered_address,registered_phone,registered_email,cnae_primary_code,cnae_primary_description,
registration_status,registration_status_code,registration_status_date,cnpj_verified_at
from public.developers;

create or replace view public.data_source_health
with (security_invoker=true) as
select ds.id,ds.name,ds.source_type,ds.base_url,ds.enabled,ds.collection_frequency,ds.last_success_at,ds.last_attempt_at,
lr.started_at last_run_at,lr.status last_run_status,lr.error_summary last_run_error,lr.records_seen last_run_records_seen,
(select count(*) from public.collection_runs cr where cr.source_id=ds.id and cr.status='failed' and cr.started_at>now()-interval '30 days') failures_last_30d
from public.data_sources ds
left join lateral(
 select cr.started_at,cr.status,cr.error_summary,cr.records_seen
 from public.collection_runs cr where cr.source_id=ds.id order by cr.started_at desc limit 1
) lr on true;

create or replace view public.development_data_quality
with (security_invoker=true) as
select d.id,d.name,d.verification_status,d.public_listing,
case when d.address is not null then 1 else 0 end+
case when d.neighborhood is not null then 1 else 0 end+
case when d.latitude is not null and d.longitude is not null then 1 else 0 end+
case when d.total_units is not null then 1 else 0 end+
case when d.total_towers is not null then 1 else 0 end+
case when d.floors_per_tower is not null then 1 else 0 end+
case when d.estimated_delivery_date is not null then 1 else 0 end+
case when exists(select 1 from public.development_unit_types ut where ut.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.price_observations po where po.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.availability_observations ao where ao.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.development_amenities a where a.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.media_assets m where m.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.development_poi_within_1km p where p.development_id=d.id) then 1 else 0 end as completeness_points,
round(100.0*(
case when d.address is not null then 1 else 0 end+
case when d.neighborhood is not null then 1 else 0 end+
case when d.latitude is not null and d.longitude is not null then 1 else 0 end+
case when d.total_units is not null then 1 else 0 end+
case when d.total_towers is not null then 1 else 0 end+
case when d.floors_per_tower is not null then 1 else 0 end+
case when d.estimated_delivery_date is not null then 1 else 0 end+
case when exists(select 1 from public.development_unit_types ut where ut.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.price_observations po where po.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.availability_observations ao where ao.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.development_amenities a where a.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.media_assets m where m.development_id=d.id) then 1 else 0 end+
case when exists(select 1 from public.development_poi_within_1km p where p.development_id=d.id) then 1 else 0 end
)/13.0,1) completeness_percent,
array_remove(array[
case when d.address is null then 'address' end,
case when d.neighborhood is null then 'neighborhood' end,
case when d.latitude is null or d.longitude is null then 'coordinates' end,
case when d.total_units is null then 'total_units' end,
case when d.total_towers is null then 'total_towers' end,
case when d.floors_per_tower is null then 'floors_per_tower' end,
case when d.estimated_delivery_date is null then 'estimated_delivery_date' end,
case when not exists(select 1 from public.development_unit_types ut where ut.development_id=d.id) then 'unit_types' end,
case when not exists(select 1 from public.price_observations po where po.development_id=d.id) then 'price_observations' end,
case when not exists(select 1 from public.availability_observations ao where ao.development_id=d.id) then 'availability_observations' end,
case when not exists(select 1 from public.development_amenities a where a.development_id=d.id) then 'amenities' end,
case when not exists(select 1 from public.media_assets m where m.development_id=d.id) then 'media' end,
case when not exists(select 1 from public.development_poi_within_1km p where p.development_id=d.id) then 'pois_1km' end
],null) missing_fields,
(select count(*) from public.development_unit_types ut where ut.development_id=d.id) unit_type_count,
(select count(*) from public.price_observations po where po.development_id=d.id) price_observation_count,
(select count(*) from public.availability_observations ao where ao.development_id=d.id) availability_observation_count,
(select count(*) from public.development_amenities a where a.development_id=d.id) amenity_count,
(select count(*) from public.media_assets m where m.development_id=d.id) media_count,
coalesce((select p.poi_count from public.development_poi_summary_1km p where p.development_id=d.id),0) poi_count_1km
from public.developments d;

revoke all on public.internal_developer_directory,public.data_source_health,public.development_data_quality from anon,authenticated;
grant select on public.internal_developer_directory,public.data_source_health,public.development_data_quality to service_role;