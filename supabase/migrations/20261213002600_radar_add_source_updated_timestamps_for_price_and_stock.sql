alter table public.price_observations add column if not exists source_updated_at timestamptz;
alter table public.availability_observations add column if not exists source_updated_at timestamptz;

update public.price_observations set source_updated_at=observed_at
where source_id=(select id from public.data_sources where name='Yincorp/Órulo - Catálogo de empreendimentos') and source_updated_at is null;
update public.availability_observations set source_updated_at=observed_at
where source_id=(select id from public.data_sources where name='Yincorp/Órulo - Catálogo de empreendimentos') and source_updated_at is null;

update public.development_unit_types set stock_as_of='2026-12-10T00:00:00Z'::timestamptz,
extra_attributes=extra_attributes||jsonb_build_object('source_updated_label','Atualizado há 3 dias','source_updated_at','2026-12-10')
where development_id in (select id from public.developments where canonical_key in ('campina-grande|inspire-itarare-residence-i','campina-grande|life-jardim-tavares-residence','campina-grande|trend-residence'));

update public.developments set postal_code=null,
extra_attributes=jsonb_set(extra_attributes,'{unit_configurations}',jsonb_build_array(
jsonb_build_object('reference','A1','area_m2',42.07,'bedrooms',2,'bathrooms',1,'parking_spaces',null,'reported_price_brl',219500,'reported_stock',89),
jsonb_build_object('reference','B802','area_m2',42.07,'bedrooms',2,'bathrooms',1,'parking_spaces',1,'reported_price_brl',229000,'reported_stock',86)
),true)
where canonical_key='campina-grande|inspire-itarare-residence-i';