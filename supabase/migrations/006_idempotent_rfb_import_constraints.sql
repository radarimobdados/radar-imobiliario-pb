-- Idempotency constraints for repeatable RFB imports.
-- Preflight confirmed there were no duplicates for these key sets.
create unique index if not exists raw_records_source_external_type_hash_uidx
  on public.raw_records (source_id, external_id, record_type, payload_hash)
  where source_id is not null and external_id is not null and record_type is not null and payload_hash is not null;

create unique index if not exists company_source_records_company_raw_uidx
  on public.company_source_records (company_id, raw_record_id)
  where raw_record_id is not null;
