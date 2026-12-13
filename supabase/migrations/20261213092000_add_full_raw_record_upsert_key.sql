create unique index if not exists raw_records_endpoint_external_id_full_uidx
on public.raw_records(endpoint_id,external_id);