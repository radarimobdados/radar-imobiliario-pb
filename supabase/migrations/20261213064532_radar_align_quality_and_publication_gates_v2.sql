-- Approved Radar quality and publication policy, applied 2026-12-13.
create or replace view public.development_broker_readiness as
 WITH metrics AS (
         SELECT d.id,
            ( SELECT count(*) AS count
                   FROM development_unit_types ut
                  WHERE ut.development_id = d.id) AS unit_type_count,
            ( SELECT count(*) AS count
                   FROM development_units u
                  WHERE u.development_id = d.id) AS individual_unit_count,
            ( SELECT count(*) AS count
                   FROM price_observations po
                  WHERE po.development_id = d.id) AS price_observation_count,
            ( SELECT count(*) AS count
                   FROM price_observations po
                  WHERE po.development_id = d.id AND po.observed_at >= (now() - '30 days'::interval)) AS recent_price_observation_count,
            ( SELECT count(*) AS count
                   FROM price_observations po
                     JOIN data_sources s ON s.id = po.source_id
                  WHERE po.development_id = d.id AND po.observed_at >= (now() - '30 days'::interval) AND po.confidence >= 85::numeric AND ((s.source_type = ANY (ARRAY['developer_official_site'::text, 'broker_listing'::text])) OR s.source_type = 'partner_catalog'::text AND (s.configuration ->> 'role'::text) = 'developer_sales_crm'::text)) AS recent_primary_price_observation_count,
            ( SELECT max(po.observed_at) AS max
                   FROM price_observations po
                  WHERE po.development_id = d.id) AS latest_price_observed_at,
            ( SELECT count(*) AS count
                   FROM availability_observations ao
                  WHERE ao.development_id = d.id) AS availability_observation_count,
            ( SELECT count(*) AS count
                   FROM availability_observations ao
                  WHERE ao.development_id = d.id AND ao.observed_at >= (now() - '14 days'::interval)) AS recent_availability_observation_count,
            ( SELECT count(*) AS count
                   FROM availability_observations ao
                     JOIN data_sources s ON s.id = ao.source_id
                  WHERE ao.development_id = d.id AND ao.observed_at >= (now() - '14 days'::interval) AND ao.confidence >= 85::numeric AND (s.source_type = 'developer_official_site'::text OR s.source_type = 'partner_catalog'::text AND (s.configuration ->> 'role'::text) = 'developer_sales_crm'::text)) AS recent_primary_availability_observation_count,
            ( SELECT max(ao.observed_at) AS max
                   FROM availability_observations ao
                  WHERE ao.development_id = d.id) AS latest_availability_observed_at,
            ( SELECT count(*) AS count
                   FROM media_assets ma
                  WHERE ma.development_id = d.id) AS media_count,
            ( SELECT count(*) AS count
                   FROM development_amenities da
                  WHERE da.development_id = d.id) AS amenity_count,
            ( SELECT count(*) AS count
                   FROM points_of_interest p
                  WHERE d.location IS NOT NULL AND p.location IS NOT NULL AND st_dwithin(p.location, d.location, 1000::double precision)) AS poi_within_1km,
            (EXISTS ( SELECT 1
                   FROM evidence_records e
                     JOIN data_sources s ON s.id = e.source_id
                  WHERE e.development_id = d.id AND e.field_name = 'incorporation_registry'::text AND e.is_current AND e.confidence >= 90::numeric AND (s.source_type = ANY (ARRAY['developer_official_site'::text, 'municipal_official_document'::text])))) AS legal_reference_verified
           FROM developments d
        ), fields AS (
         SELECT d.id,
            d.name,
            d.verification_status,
            d.sales_status,
            d.construction_stage,
            d.last_verified_at,
            d.address,
            d.latitude,
            d.longitude,
            d.registry_number,
            d.incorporation_number,
            d.rrt_art_reference,
            dev.trade_name AS developer_name,
            dev.sales_phone,
            dev.sales_whatsapp,
            dev.sales_email,
            dev.registered_phone,
            m.unit_type_count,
            m.individual_unit_count,
            m.price_observation_count,
            m.recent_price_observation_count,
            m.latest_price_observed_at,
            m.availability_observation_count,
            m.recent_availability_observation_count,
            m.latest_availability_observed_at,
            m.media_count,
            m.amenity_count,
            m.poi_within_1km,
            m.recent_primary_price_observation_count,
            m.recent_primary_availability_observation_count,
            m.legal_reference_verified,
            array_remove(ARRAY[
                CASE
                    WHEN (d.verification_status <> ALL (ARRAY['partially_verified'::text, 'verified'::text])) OR d.last_verified_at IS NULL THEN 'identidade do empreendimento ainda não validada para uso interno'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN NULLIF(TRIM(BOTH FROM d.address), ''::text) IS NULL THEN 'endereço não identificado'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN dev.id IS NULL THEN 'construtora/incorporadora não vinculada'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN COALESCE(NULLIF(TRIM(BOTH FROM dev.sales_phone), ''::text), NULLIF(TRIM(BOTH FROM dev.sales_whatsapp), ''::text), NULLIF(TRIM(BOTH FROM dev.sales_email), ''::text), NULLIF(TRIM(BOTH FROM dev.registered_phone), ''::text)) IS NULL THEN 'nenhum canal de contato da construtora'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN m.unit_type_count = 0 THEN 'nenhuma tipologia de unidade cadastrada'::text
                    ELSE NULL::text
                END], NULL::text) AS missing_minimum_fields,
            array_remove(ARRAY[
                CASE
                    WHEN d.latitude IS NULL OR d.longitude IS NULL THEN 'coordenadas geográficas pendentes; endereço textual disponível'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN NULLIF(TRIM(BOTH FROM d.neighborhood), ''::text) IS NULL THEN 'bairro não identificado'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN d.sales_status <> ALL (ARRAY['available'::text, 'limited'::text]) THEN 'situação comercial do empreendimento não confirmada'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN m.recent_price_observation_count = 0 THEN 'sem preço observado nos últimos 30 dias'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN m.recent_primary_price_observation_count = 0 THEN 'sem preço recente de fonte primária/corretor responsável; não exibir como preço atual'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN m.recent_availability_observation_count = 0 THEN 'sem observação de disponibilidade nos últimos 14 dias'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN m.recent_primary_availability_observation_count = 0 THEN 'estoque de unidades sem confirmação primária nos últimos 14 dias'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN COALESCE(NULLIF(TRIM(BOTH FROM d.registry_number), ''::text), NULLIF(TRIM(BOTH FROM d.incorporation_number), ''::text), NULLIF(TRIM(BOTH FROM d.rrt_art_reference), ''::text)) IS NULL THEN 'referência de incorporação/documento legal não informada'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN NOT m.legal_reference_verified THEN 'documento legal ainda não verificado oficialmente; bloqueia publicação pública'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN d.construction_stage IS NULL OR d.construction_stage = 'unknown'::text THEN 'fase da obra não confirmada'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN d.estimated_delivery_date IS NULL AND d.construction_stage <> 'completed'::text THEN 'data de entrega não informada'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN m.media_count = 0 THEN 'sem fotos, plantas ou outras mídias'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN m.amenity_count = 0 THEN 'comodidades não cadastradas'::text
                    ELSE NULL::text
                END,
                CASE
                    WHEN m.poi_within_1km = 0 THEN 'sem pontos de interesse vinculados em até 1 km'::text
                    ELSE NULL::text
                END], NULL::text) AS broker_warnings
           FROM developments d
             LEFT JOIN developers dev ON dev.id = d.developer_id
             JOIN metrics m ON m.id = d.id
        )
 SELECT id,
    name,
    verification_status,
    sales_status,
    construction_stage,
    last_verified_at,
    address,
    latitude,
    longitude,
    registry_number,
    incorporation_number,
    rrt_art_reference,
    developer_name,
    sales_phone,
    sales_whatsapp,
    sales_email,
    registered_phone,
    unit_type_count,
    individual_unit_count,
    price_observation_count,
    recent_price_observation_count,
    latest_price_observed_at,
    availability_observation_count,
    recent_availability_observation_count,
    latest_availability_observed_at,
    media_count,
    amenity_count,
    poi_within_1km,
    missing_minimum_fields,
    cardinality(missing_minimum_fields) = 0 AS broker_minimum_ready,
    media_count > 0 AS has_media,
    registry_number IS NOT NULL OR incorporation_number IS NOT NULL OR rrt_art_reference IS NOT NULL AS has_legal_reference,
        CASE
            WHEN registry_number IS NULL AND incorporation_number IS NULL AND rrt_art_reference IS NULL THEN 'missing'::text
            WHEN legal_reference_verified THEN 'verified'::text
            ELSE 'reported_unverified'::text
        END AS legal_reference_status,
    recent_primary_price_observation_count,
    recent_primary_availability_observation_count,
    legal_reference_verified,
    broker_warnings
   FROM fields;;

create or replace view public.public_development_catalog as
 SELECT d.id,
    d.name,
    d.development_type,
    d.property_types,
    d.construction_stage,
    d.construction_progress,
    d.sales_status,
    d.address,
    d.neighborhood,
    d.city,
    d.state_code,
    d.latitude,
    d.longitude,
    d.description,
    d.total_towers,
    d.total_units,
    d.estimated_delivery_date,
    d.actual_delivery_date,
    d.verification_status,
    d.last_verified_at,
    dev.trade_name AS developer_name,
    dev.website_url AS developer_website,
    dev.sales_phone AS developer_phone,
    dev.sales_whatsapp AS developer_whatsapp,
    dev.sales_email AS developer_email
   FROM developments d
     LEFT JOIN developers dev ON dev.id = d.developer_id
  WHERE d.public_listing = true AND (d.sales_status = ANY (ARRAY['available'::text, 'limited'::text])) AND d.verification_status = 'verified'::text AND d.last_verified_at IS NOT NULL AND NULLIF(TRIM(BOTH FROM d.address), ''::text) IS NOT NULL AND dev.id IS NOT NULL AND COALESCE(NULLIF(TRIM(BOTH FROM dev.sales_phone), ''::text), NULLIF(TRIM(BOTH FROM dev.sales_whatsapp), ''::text), NULLIF(TRIM(BOTH FROM dev.sales_email), ''::text)) IS NOT NULL AND (EXISTS ( SELECT 1
           FROM evidence_records e
             JOIN data_sources s ON s.id = e.source_id
          WHERE e.development_id = d.id AND e.field_name = 'incorporation_registry'::text AND e.is_current AND e.confidence >= 90::numeric AND (s.source_type = ANY (ARRAY['developer_official_site'::text, 'municipal_official_document'::text]))));;

create or replace view public.development_unit_publication_readiness as
 SELECT u.id AS unit_id,
    u.development_id,
    u.unit_code,
    u.tower,
    u.floor_number,
    u.unit_type,
    u.bedrooms,
    u.suites,
    u.bathrooms,
    u.parking_spaces,
    u.private_area_m2,
    u.total_area_m2,
    u.asking_price,
    u.sale_status,
    u.last_verified_at,
    latest.observed_at AS availability_observed_at,
    latest.availability,
    latest.confidence AS availability_confidence,
    s.name AS availability_source,
    latest.availability = 'available'::text AND latest.observed_at >= (now() - '14 days'::interval) AND latest.confidence >= 85::numeric AND (s.source_type = 'developer_official_site'::text OR s.source_type = 'partner_catalog'::text AND (s.configuration ->> 'role'::text) = 'developer_sales_crm'::text) AS unit_publication_ready
   FROM development_units u
     LEFT JOIN LATERAL ( SELECT ao.availability,
            ao.observed_at,
            ao.confidence,
            ao.source_id
           FROM availability_observations ao
          WHERE ao.unit_id = u.id
          ORDER BY ao.observed_at DESC
         LIMIT 1) latest ON true
     LEFT JOIN data_sources s ON s.id = latest.source_id;;

comment on view public.development_broker_readiness is 'Internal broker gate: accepts partially_verified identity; requires address, linked developer/contact and at least one unit typology. Price, legal proof, coordinates, POIs, media and unit stock are warnings, not blockers.';
comment on view public.public_development_catalog is 'Public listing gate: requires full identity verification, current verification timestamp, address, commercial status, developer contact and official verified incorporation evidence.';
comment on view public.development_unit_publication_readiness is 'Unit-level publication gate: an individual unit is publishable only with latest primary-source available observation within 14 days and confidence >=85.';
