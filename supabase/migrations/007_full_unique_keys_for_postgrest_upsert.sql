-- Full unique indexes are required for PostgREST on_conflict inference.
-- They coexist with partial indexes used by the earlier idempotency migration.
create unique index if not exists raw_records_source_external_type_hash_full_uidx
  on public.raw_records (source_id, external_id, record_type, payload_hash);

create unique index if not exists company_source_records_company_raw_full_uidx
  on public.company_source_records (company_id, raw_record_id);
