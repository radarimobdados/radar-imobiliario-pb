-- Domain guardrails: the public catalog must never expose used stock or negative prices.
alter table public.developments
  add constraint developments_published_must_be_new
  check (is_published = false or is_new_property = true);

alter table public.developments
  add constraint developments_ready_stock_must_be_new
  check (sales_status <> 'ready_new_stock' or is_new_property = true);

alter table public.developments
  add constraint developments_coordinate_ranges
  check (
    (latitude is null or latitude between -90 and 90)
    and (longitude is null or longitude between -180 and 180)
  );

alter table public.developments
  add constraint developments_nonnegative_areas_and_counts
  check (
    (land_area_m2 is null or land_area_m2 >= 0)
    and (built_area_m2 is null or built_area_m2 >= 0)
    and (total_units is null or total_units >= 0)
    and (towers_count is null or towers_count >= 0)
    and (floors_count is null or floors_count >= 0)
    and (parking_spaces is null or parking_spaces >= 0)
    and (bedrooms_min is null or bedrooms_min >= 0)
    and (bedrooms_max is null or bedrooms_max >= 0)
    and (bathrooms_min is null or bathrooms_min >= 0)
    and (bathrooms_max is null or bathrooms_max >= 0)
    and (private_area_min_m2 is null or private_area_min_m2 >= 0)
    and (private_area_max_m2 is null or private_area_max_m2 >= 0)
  );

alter table public.developments
  add constraint developments_area_ranges_ordered
  check (
    private_area_min_m2 is null
    or private_area_max_m2 is null
    or private_area_min_m2 <= private_area_max_m2
  );

alter table public.developments
  add constraint developments_bedroom_ranges_ordered
  check (
    bedrooms_min is null or bedrooms_max is null or bedrooms_min <= bedrooms_max
  );

alter table public.developments
  add constraint developments_bathroom_ranges_ordered
  check (
    bathrooms_min is null or bathrooms_max is null or bathrooms_min <= bathrooms_max
  );

alter table public.units
  add constraint units_only_new_stock
  check (is_new = true);

alter table public.units
  add constraint units_nonnegative_dimensions
  check (
    (private_area_m2 is null or private_area_m2 > 0)
    and (bedrooms is null or bedrooms >= 0)
    and (suites is null or suites >= 0)
    and (bathrooms is null or bathrooms >= 0)
    and (parking_spaces is null or parking_spaces >= 0)
  );

alter table public.unit_offers
  add constraint unit_offers_nonnegative_prices
  check (
    (price is null or price >= 0)
    and (price_per_m2 is null or price_per_m2 >= 0)
    and (down_payment is null or down_payment >= 0)
  );
