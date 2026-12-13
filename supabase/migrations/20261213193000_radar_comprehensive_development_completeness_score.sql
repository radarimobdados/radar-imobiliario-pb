create or replace view public.development_data_quality as
with aggregates as (
 select d.id,
  count(distinct ut.id) as unit_type_count,
  count(distinct u.id) as individual_unit_count,
  count(distinct p.id) as price_observation_count,
  count(distinct a.id) as availability_observation_count,
  count(distinct da.amenity_id) as amenity_count,
  count(distinct ma.id) as media_count,
  count(distinct poi.poi_id) as poi_count_1km,
  count(distinct p.id) filter(where p.observed_at>=now()-interval '30 days'
   and p.confidence>=85
   and (ps.source_type in ('developer_official_site','broker_listing')
    or (ps.source_type='partner_catalog' and ps.configuration->>'role'='developer_sales_crm'))) as recent_primary_price_count,
  count(distinct a.id) filter(where a.observed_at>=now()-interval '30 days'
   and a.confidence>=85 and a.availability='available'
   and (asrc.source_type='developer_official_site'
    or (asrc.source_type='partner_catalog' and asrc.configuration->>'role'='developer_sales_crm'))) as recent_primary_availability_count,
  exists(select 1 from public.evidence_records e join public.data_sources es on es.id=e.source_id
   where e.development_id=d.id and e.field_name='incorporation_registry' and e.is_current=true and e.confidence>=85
    and es.source_type in ('developer_official_site','municipal_official_document')) as legal_reference_verified
 from public.developments d
 left join public.development_unit_types ut on ut.development_id=d.id
 left join public.development_units u on u.development_id=d.id
 left join public.price_observations p on p.development_id=d.id
 left join public.data_sources ps on ps.id=p.source_id
 left join public.availability_observations a on a.development_id=d.id
 left join public.data_sources asrc on asrc.id=a.source_id
 left join public.development_amenities da on da.development_id=d.id
 left join public.media_assets ma on ma.development_id=d.id
 left join public.development_poi_within_1km poi on poi.development_id=d.id
 group by d.id
), base as (
 select d.id,d.name,d.verification_status,d.public_listing,d.address,d.neighborhood,d.latitude,d.longitude,
  d.developer_id,d.construction_stage,d.sales_status,d.total_units,d.estimated_delivery_date,
  coalesce(ag.unit_type_count,0) unit_type_count,coalesce(ag.individual_unit_count,0) individual_unit_count,
  coalesce(ag.price_observation_count,0) price_observation_count,
  coalesce(ag.availability_observation_count,0) availability_observation_count,
  coalesce(ag.amenity_count,0) amenity_count,coalesce(ag.media_count,0) media_count,
  coalesce(ag.poi_count_1km,0) poi_count_1km,
  coalesce(ag.recent_primary_price_count,0) recent_primary_price_count,
  coalesce(ag.recent_primary_availability_count,0) recent_primary_availability_count,
  coalesce(ag.legal_reference_verified,false) legal_reference_verified,
  (dev.cnpj_verified_at is not null) developer_cnpj_verified,
  (dev.sales_phone is not null or dev.sales_email is not null) developer_contact_verified,
  (d.developer_id is not null) developer_linked,
  (br.broker_minimum_ready is true) broker_minimum_ready
 from public.developments d
 left join aggregates ag on ag.id=d.id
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
  +case when poi_count_1km>0 then 1 else 0 end) as completeness_points,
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
  ],null) as missing_fields
 from base b
)
select id,name,verification_status,public_listing,completeness_points,
 round(100.0*completeness_points/18.0,1) as completeness_percent,missing_fields,
 unit_type_count,price_observation_count,availability_observation_count,amenity_count,media_count,poi_count_1km,
 individual_unit_count,recent_primary_price_count as recent_primary_price_observation_count,
 recent_primary_availability_count as recent_primary_availability_observation_count,
 developer_cnpj_verified,developer_contact_verified,legal_reference_verified,broker_minimum_ready,
 18::integer as completeness_total
from scored;