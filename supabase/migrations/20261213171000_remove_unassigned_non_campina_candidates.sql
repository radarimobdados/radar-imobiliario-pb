-- Remove unassigned candidates explicitly identified as outside Campina Grande.
begin;
delete from public.raw_records r where exists (select 1 from public.discovery_candidates c where c.raw_record_id=r.id and c.municipality_id is null and coalesce(c.candidate_payload->>'municipality','') <> 'Campina Grande') and not exists (select 1 from public.discovery_candidates c where c.raw_record_id=r.id and c.municipality_id=(select id from public.municipalities where ibge_code='2504009'));
delete from public.discovery_candidates where municipality_id is null and coalesce(candidate_payload->>'municipality','') <> 'Campina Grande';
commit;
