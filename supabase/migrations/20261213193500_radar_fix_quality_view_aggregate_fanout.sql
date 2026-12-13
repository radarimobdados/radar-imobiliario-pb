create or replace view public.development_data_quality as
with ut as (
 select development_id,count(*) n from public.development_unit_types group by development_id
), units as (
 select development_id,count(*) n from public.development_units group by development_id
), prices as (
 select p.development_id,count(*) n,
  count(*) filter(where p.observed_at>=now()-interval '30 days' and p.confidence>=85
   and (s.source_type in ('developer_official_site','broker_listing')
    or (s.source_type='partner_catalog' and s.configuration->>'role'='developer_sales_crm'))) recent_primary
 from public.price_observations p left join public.data_sources s on s.id=p.source_id
 group by p.development_id
), availability as (
 select a.development_id,count(*) n,
  count(*) filter(where a.observed_at>=now()-interval '30 days' and a.confidence>=85 and a.availability='available'
   and (s.source_type='developer_official_site'
    or (s.source_type='partner_catalog' and s.configuration->>'role'='developer_sales_crm'))) recent_primary
 from public.availability_observations a left join public.data_sources s on s.id=a.source_id
 group by a.development_id
), amenities as (
 select development_id,count(distinct amenity_id) n from public.development_amenities group by development_id
), media as (
 select development_id,count(*) n from public.media_assets group by development_id
), pois as (
 select development_id,count(*) n from public.development_poi_within_1km group by development_id
), legal as (
 select e.development_id,bool_or(e.confidence>=85 and s.source_type in ('developer_official_site','municipal_official_document')) ok
 from public.evidence_records e join public.data_sources s on s.id=e.source_id
 where e.field_name='incorporation_registry' and e.is_current=true
 group by e.development_id
), base as (
 select d.id,d.name,d.verification_status,d.public_listing,d.address,d.neighborhood,d.latitude,d.longitude,
  d.developer_id,d.construction_stage,d.sales_status,d.total_units,d.estimated_delivery_date,
  coalesce(ut.n,0) unit_type_count,coalesce(units.n,0) individual_unit_count,
  coalesce(prices.n,0) price_observation_count,coalesce(prices.recent_primary,0) recent_primary_price_count,
  coalesce(availability.n,0) availability_observation_count,coalesce(availability.recent_primary,0) recent_primary_availability_count,
  coalesce(amenities.n,0) amenity_count,coalesce(media.n,0) media_count,coalesce(pois.n,0) poi_count_1km,
  coalesce(legal.ok,false) legal_reference_verified,
  (dev.cnpj_verified_at is not null) developer_cnpj_verified,
  (dev.sales_phone is not null or dev.sales_email is not null) developer_contact_verified,
  (d.developer_id is not null) developer_linked,
  coalesce(br.broker_minimum_ready,false) broker_minimum_ready
 from public.developments d
 left join ut on ut.development_id=d.id
 left join units on units.development_id=d.id
 left join prices on prices.development_id=d.id
 left join availability on availability.development_id=d.id
 left join amenities on amenities.development_id=d.id
 left join media on media.development_id=d.id
 left join pois on pois.development_id=d.id
 left join legal on legal.development_id=d.id
 left join public.developers dev on dev.id=d.developer_id
 left join public.development_broker_readiness br on br.id=d.id
), scored as (
 select b.*,
  (case when verification_status='verified' then 1 else 0 end
  +case when nullif(trim(address),'') is not null then 1 else 0 end
  +case when nullif(trim(neighborhood),'') is not null then 1 else 0 end
  +case when latitude is not null and longitude is not null then 1 else 0 end
  +case when developer_linked then 1 else 0 end
  +case when developer_contact_verified then 1 else 0 end
  +case when developer_cnpj_verified then 1 else 0 end
  +case when legal_reference_verified then 1 else 0 end
  +case when construction_stage is not null and construction_stage<>'unknown' then 1 else 0 end
  +case when sales_status is not null and sales_status<>'unknown' then 1 else 0 end
  +case when total_units is not null and total_units>0 then 1 else 0 end
  +case when construction_stage='completed' or estimated_delivery_date is not null then 1 else 0 end
  +case when unit_type_count>0 then 1 else 0 end
  +case when recent_primary_price_count>0 then 1 else 0 end
  +case when recent_primary_availability_count>0 then 1 else 0 end
  +case when media_count>0 then 1 else 0 end
  +case when amenity_count>0 then 1 else 0 end
  +case when poi_count_1km>0 then 1 else 0 end) completeness_points,
  array_remove(array[
   case when verification_status<>'verified' then 'identity_verified' end,
   case when nullif(trim(address),'') is null then 'address' end,
   case when nullif(trim(neighborhood),'') is null then 'neighborhood' end,
   case when latitude is null or longitude is null then 'coordinates' end,
   case when not developer_linked then 'developer' end,
   case when not developer_contact_verified then 'developer_contact' end,
   case when not developer_cnpj_verified then 'developer_cnpj_verified' end,
   case when not legal_reference_verified then 'legal_reference_verified' end,
   case when construction_stage is null or construction_stage='unknown' then 'construction_stage' end,
   case when sales_status is null or sales_status='unknown' then 'sales_status' end,
   case when total_units is null or total_units=0 then 'total_units' end,
   case when construction_stage<>'completed' and estimated_delivery_date is null then 'estimated_delivery_date' end,
   case when unit_type_count=0 then 'unit_types' end,
   case when recent_primary_price_count=0 then 'recent_primary_price' end,
   case when recent_primary_availability_count=0 then 'recent_primary_availability' end,
   case when media_count=0 then 'media' end,
   case when amenity_count=0 then 'amenities' end,
   case when poi_count_1km=0 then 'pois_1km' end
  ],null) missing_fields
 from base b
)
select id,name,verification_status,public_listing,completeness_points,
 round(100.0*completeness_points/18.0,1) completeness_percent,missing_fields,
 unit_type_count,price_observation_count,availability_observation_count,amenity_count,media_count,poi_count_1km,
 individual_unit_count,recent_primary_price_count recent_primary_price_observation_count,
 recent_primary_availability_count recent_primary_availability_observation_count,
 developer_cnpj_verified,developer_contact_verified,legal_reference_verified,broker_minimum_ready,
 18::integer completeness_total
from scored;