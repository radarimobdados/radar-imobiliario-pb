update public.collection_schedules set cron_expression='30 7 * * 1' where name='weekly_cnpj_verification';
update public.cnpj_verifications set raw_payload=raw_payload-'qsa' where raw_payload ? 'qsa';
update public.source_records set payload=jsonb_set(payload,'{raw_payload}',(payload->'raw_payload')-'qsa',true)
where payload->'raw_payload' ? 'qsa';