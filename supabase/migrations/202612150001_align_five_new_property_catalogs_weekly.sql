-- Align five Campina Grande new-development catalogs with the weekly collector.
-- This enables only public HTML catalog snapshots; it does not authorize copying portal photos.
update public.data_sources
set source_type = case
  when id = '1a1fd88d-07bf-448d-b1d5-84bd3b806a0f'::uuid then 'developer_official_site'
  when id = '424c02a4-1d32-4988-b287-e1570c3ed2d5'::uuid then 'real_estate_listing_portal'
  when id = '409a1620-8280-40b4-a07c-08e8ab4c092e'::uuid then 'broker_listing_catalog'
  when id = 'd59890ba-b444-43b4-8978-ae8fbe8d582a'::uuid then 'broker_listing_catalog'
  else source_type
end,
access_method = 'public_web',
enabled = true,
collection_frequency = 'weekly',
configuration = configuration || jsonb_build_object(
  'municipality','Campina Grande',
  'state_code','PB',
  'ibge_code','2504009',
  'transaction_type','sale',
  'property_condition','new_only',
  'exclude_conditions',jsonb_build_array('used','rental'),
  'catalog_collection_mode','weekly_html_snapshot',
  'weekly_collector','radar-weekly-property-discovery',
  'cross_source_deduplication',true,
  'merge_policy','prefer_most_complete_verified_field_across_sources',
  'candidate_visibility','broker_review_then_activation',
  'image_policy','store_only_with_explicit_reuse_permission',
  'photo_reuse_requires_license',true
),
updated_at = now()
where id in (
 '1a1fd88d-07bf-4488-b287-e1570c3ed2d5'::uuid,
 '424c02a4-1d32-4988-b287-e1570c3ed2d5'::uuid,
 '409a1620-8280-40b4-a07c-08e8ab4c092e'::uuid,
 'd59890ba-b444-43b4-8978-ae8fbe8d582a'::uuid,
 '3f715757-f8fe-41e9-80db-e34da42e3bdc'::uuid
);

update public.collection_schedules
set config = config || jsonb_build_object(
  'source_ids',jsonb_build_array(
    '1a1fd88d-07bf-4488-b287-e1570c3ed2d5',
    '424c02a4-1d32-4988-b287-e1570c3ed2d5',
    '409a1620-8280-40b4-a07c-08e8ab4c092e',
    'd59890ba-b444-43b4-8978-ae8fbe8d582a',
    '3f715757-f8fe-41e9-80db-e34da42e3bdc'
  ),
  'cross_source_deduplication',true,
  'merge_policy','prefer_most_complete_verified_field_across_sources',
  'photo_policy','license_required_before_storage_upload'
),
updated_at = now()
where name = 'weekly_property_source_discovery';
