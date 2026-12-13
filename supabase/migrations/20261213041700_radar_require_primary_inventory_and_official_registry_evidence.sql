-- Require primary price, direct inventory and official registry evidence before broker-ready status.
create or replace view public.development_broker_readiness
with (security_invoker=true)
as
with metrics as (
 select d.id,
  (select count(*) from public.development_unit_types ut where ut.development_id=d.id) unit_type_count,
  (select count(*) from public.development_units u where u.development_id=d.id) individual_unit_count,
  (select count(*) from public.price_observations po where po.development_id=d.id) price_observation_count,
  (select count(*) from public.price_observations po where po.development_id=d.id and po.observed_at>=now()-interval '30 days') recent_price_observation_count,
  (select count(*) from public.price_observations po join public.data_sources ps on ps.id=po.source_id where po.development_id=d.id and po.observed_at>=now()-interval '30 days' and po.confidence>=85 and ps.source_type in ('developer_official_site','broker_listing')) recent_primary_price_observation_count,
  (select max(po.observed_at) from public.price_observations po where po.development_id=d.id) latest_price_observed_at,
  (select count(*) from public.availability_observations ao where ao.development_id=d.id) availability_observation_count,
  (select count(*) from public.availability_observations ao where ao.development_id=d.id and ao.observed_at>=now()-interval '14 days') recent_availability_observation_count,
  (select count(*) from public.availability_observations ao join public.data_sources aps on aps.id=ao.source_id where ao.development_id=d.id and ao.observed_at>=now()-interval '14 days' and ao.confidence>=85 and aps.source_type='developer_official_site') recent_primary_availability_observation_count,
  (select max(ao.observed_at) from public.availability_observations ao where ao.development_id=d.id) latest_availability_observed_at,
  (select count(*) from public.media_assets ma where ma.development_id=d.id) media_count,
  (select count(*) from public.development_amenities da where da.development_id=d.id) amenity_count,
  (select count(*) from public.points_of_interest p where d.location is not null and p.location is not null and st_dwithin(p.location,d.location,1000)) poi_within_1km,
  exists(select 1 from public.evidence_records e join public.data_sources es on es.id=e.source_id where e.development_id=d.id and e.field_name='incorporation_registry' and e.is_current=true and e.confidence>=90 and es.source_type in ('developer_official_site','municipal_official_document')) legal_reference_verified
 from public.developments d
),
fields as (
 select d.id,d.name,d.verification_status,d.sales_status,d.construction_stage,d.last_verified_at,d.address,d.latitude,d.longitude,d.registry_number,d.incorporation_number,d.rrt_art_reference,
  dev.trade_name developer_name,dev.sales_phone,dev.sales_whatsapp,dev.sales_email,dev.registered_phone,
  m.unit_type_count,m.individual_unit_count,m.price_observation_count,m.recent_price_observation_count,m.latest_price_observed_at,
  m.availability_observation_count,m.recent_availability_observation_count,m.latest_availability_observed_at,m.media_count,m.amenity_count,m.poi_within_1km,
  m.recent_primary_price_observation_count,m.recent_primary_availability_observation_count,m.legal_reference_verified,
  array_remove(array[
   case when d.verification_status not in ('partially_verified','verified') or d.last_verified_at is null then 'identidade do empreendimento sem verificação recente' end,
   case when d.sales_status not in ('available','limited') then 'situação de venda não identificada como disponível/limitada' end,
   case when d.construction_stage='unknown' then 'fase da obra não confirmada' end,
   case when nullif(trim(d.address),'') is null or d.latitude is null or d.longitude is null then 'endereço e localização geográfica incompletos' end,
   case when dev.id is null then 'construtora/incorporadora não vinculada' end,
   case when coalesce(nullif(trim(dev.sales_phone),''),nullif(trim(dev.sales_whatsapp),''),nullif(trim(dev.sales_email),''),nullif(trim(dev.registered_phone),'')) is null then 'nenhum canal de contato da construtora' end,
   case when m.unit_type_count=0 then 'nenhuma tipologia de unidade cadastrada' end,
   case when m.recent_price_observation_count=0 then 'sem preço observado nos últimos 30 dias' end,
   case when m.recent_primary_price_observation_count=0 then 'preço recente sem confirmação por fonte primária ou corretor responsável' end,
   case when m.recent_availability_observation_count=0 then 'sem disponibilidade observada nos últimos 14 dias' end,
   case when m.recent_primary_availability_observation_count=0 then 'estoque sem confirmação direta da construtora nos últimos 14 dias' end,
   case when coalesce(nullif(trim(d.registry_number),''),nullif(trim(d.incorporation_number),''),nullif(trim(d.rrt_art_reference),'')) is null then 'registro de incorporação ou referência legal não informado' end,
   case when not m.legal_reference_verified then 'registro de incorporação sem documento oficial verificado' end
  ],null) missing_minimum_fields
 from public.developments d left join public.developers dev on dev.id=d.developer_id join metrics m on m.id=d.id
)
select f.id,f.name,f.verification_status,f.sales_status,f.construction_stage,f.last_verified_at,f.address,f.latitude,f.longitude,f.registry_number,f.incorporation_number,f.rrt_art_reference,
 f.developer_name,f.sales_phone,f.sales_whatsapp,f.sales_email,f.registered_phone,f.unit_type_count,f.individual_unit_count,f.price_observation_count,f.recent_price_observation_count,f.latest_price_observed_at,
 f.availability_observation_count,f.recent_availability_observation_count,f.latest_availability_observed_at,f.media_count,f.amenity_count,f.poi_within_1km,f.missing_minimum_fields,
 cardinality(f.missing_minimum_fields)=0 broker_minimum_ready,(f.media_count>0) has_media,
 (f.registry_number is not null or f.incorporation_number is not null or f.rrt_art_reference is not null) has_legal_reference,
 case when f.registry_number is null and f.incorporation_number is null and f.rrt_art_reference is null then 'missing' when f.legal_reference_verified then 'verified' else 'reported_unverified' end legal_reference_status,
 f.recent_primary_price_observation_count,f.recent_primary_availability_observation_count,f.legal_reference_verified
from fields f;
comment on view public.development_broker_readiness is
'Internal sales-readiness gate: requires fresh price, direct developer availability and official incorporation-document evidence. Partner inventory and third-party registry claims remain reported, not verified.';
revoke all on public.development_broker_readiness from anon,authenticated;
grant select on public.development_broker_readiness to service_role;
