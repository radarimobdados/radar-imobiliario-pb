-- Public, new-for-sale catalog discovery for Campina Grande only.
insert into public.data_sources
(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,configuration)
values
('Gold Imóveis - catálogo público de lançamentos e imóveis novos em Campina Grande',
 'broker_listing_catalog',
 'https://goldimoveiscg.com.br/imoveis?category=launch',
 'public_web',
 'Catálogo público; somente oportunidades de venda de imóveis novos em Campina Grande. Usar como descoberta e validar detalhes na página de cada anúncio. Não copiar fotos sem licença.',
 true,'weekly',
 '{"municipality":"Campina Grande","ibge_code":"2504009","scope":"new_properties_for_sale","transaction_type":"sale","property_condition":"new_only","excluded_conditions":["used","rental"],"source_role":"discovery","photo_reuse_requires_license":true,"publication_requires_broker_activation":true}'::jsonb)
on conflict do nothing;

update public.collection_schedules
set config = coalesce(config,'{}'::jsonb) || jsonb_build_object(
 'scope','Campina Grande',
 'municipality_ibge_code','2504009',
 'transaction_type','sale',
 'property_condition','new_only',
 'exclude_conditions',jsonb_build_array('used','rental'),
 'candidate_publication_policy','internal_review_required_broker_activation',
 'source_policy','public_developer_and_broker_catalogs_only; Viva Real disabled pending authorized feed/API',
 'deduplication','external_listing_id_then_normalized_development_identity'
), updated_at=now()
where name='weekly_property_source_discovery';
