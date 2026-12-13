update public.data_sources set enabled=false,coverage_notes=coverage_notes||' Coleta automática pausada em 13/12/2026: certificado TLS do domínio expirado; reativar quando o certificado for renovado.'
where name='JAR Construções - Empreendimentos';

update public.data_sources set last_success_at=coalesce(last_success_at,now()),last_attempt_at=coalesce(last_attempt_at,now())
where name='IBGE - Malha Municipal Digital API' and exists(select 1 from public.municipality_boundaries where municipality_id=(select id from public.municipalities where ibge_code='2504009'));

update public.discovery_candidates set review_status='rejected',reviewer_notes='Duplicata HTML da entrada Heron Marinho Business & Living; entidade já cadastrada sob o nome normalizado.'
where source_id=(select id from public.data_sources where name='Andrade Marinho LMF - Site oficial')
and candidate_name like 'Heron Marinho Business &#038; Living%';

create or replace view public.discovery_candidate_rollup
with (security_invoker=true) as
select municipality_id,
 lower(regexp_replace(regexp_replace(candidate_name,'^(residencial|condom[ií]nio|edif[ií]cio)\s+','','i'),'[^[:alnum:]]+',' ','g')) normalized_candidate_name,
 min(candidate_name) as display_name,
 count(*) as source_mentions,
 count(distinct source_id) as distinct_sources,
 array_agg(distinct proposed_developer) filter(where proposed_developer is not null) as proposed_developers,
 array_agg(distinct source_url) filter(where source_url is not null) as source_urls,
 max(confidence) as max_confidence,
 bool_or(review_status='accepted') as has_accepted_candidate,
 count(*) filter(where review_status='needs_validation') as needs_validation_count,
 count(*) filter(where review_status='rejected') as rejected_count,
 array_agg(id) as candidate_ids
from public.discovery_candidates
group by municipality_id,lower(regexp_replace(regexp_replace(candidate_name,'^(residencial|condom[ií]nio|edif[ií]cio)\s+','','i'),'[^[:alnum:]]+',' ','g'));

create or replace view public.development_unit_type_catalog
with (security_invoker=true) as
select d.id development_id,d.name development_name,d.canonical_key,d.sales_status,d.verification_status,
ut.id unit_type_id,ut.external_reference,ut.unit_type_name,ut.area_m2,ut.bedrooms,ut.suites,ut.bathrooms,ut.parking_spaces,
ut.last_reported_price,ut.reported_stock,ut.stock_as_of,ut.availability_status,ut.confidence,
(select max(po.observed_at) from public.price_observations po where po.unit_type_id=ut.id) latest_price_observed_at,
(select max(ao.observed_at) from public.availability_observations ao where ao.unit_type_id=ut.id) latest_stock_observed_at
from public.developments d join public.development_unit_types ut on ut.development_id=d.id;

create or replace view public.development_poi_summary_1km
with (security_invoker=true) as
select development_id,count(*) poi_count,
jsonb_object_agg(category,category_count) category_counts
from (
 select p.development_id,c.category,count(*) category_count
 from public.development_poi_within_1km p
 join public.points_of_interest poi on poi.id=p.poi_id
 join public.poi_categories c on c.id=poi.category_id
 group by p.development_id,c.category
) counts
group by development_id;

create or replace view public.internal_development_catalog
with (security_invoker=true) as
select d.*,dev.trade_name developer_trade_name,dev.sales_phone developer_phone,dev.sales_whatsapp developer_whatsapp,
dev.sales_email developer_email,dev.website_url developer_website,
(select count(*) from public.development_amenities a where a.development_id=d.id) amenity_count,
(select count(*) from public.media_assets m where m.development_id=d.id) media_count,
coalesce((select p.poi_count from public.development_poi_summary_1km p where p.development_id=d.id),0) poi_count_1km
from public.developments d left join public.developers dev on dev.id=d.developer_id;

create or replace view public.internal_developer_directory
with (security_invoker=true) as
select id,legal_name,trade_name,cnpj,website_url,sales_phone,sales_whatsapp,sales_email,address,notes
from public.developers;

revoke all on public.discovery_candidate_rollup from anon,authenticated;
revoke all on public.development_unit_type_catalog from anon,authenticated;
revoke all on public.development_poi_summary_1km from anon,authenticated;
revoke all on public.internal_development_catalog from anon,authenticated;
revoke all on public.internal_developer_directory from anon,authenticated;
grant select on public.discovery_candidate_rollup,public.development_unit_type_catalog,public.development_poi_summary_1km,public.internal_development_catalog,public.internal_developer_directory to service_role;