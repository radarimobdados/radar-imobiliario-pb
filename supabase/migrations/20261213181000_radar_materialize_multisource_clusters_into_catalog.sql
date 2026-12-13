
create or replace function public.radar_materialize_multisource_clusters()
returns jsonb
language plpgsql
security definer
set search_path=public,extensions
as $$
declare
 v_created integer:=0;
 v_matches integer:=0;
 v_updated integer:=0;
 v_now timestamptz:=now();
begin
 with cluster_pick as (
  select distinct on (cl.normalized_name)
   cl.normalized_name,cl.display_name,cl.confidence,cl.evidence,cl.cluster_key,cl.municipality_id
  from public.development_candidate_clusters cl
  join public.municipalities mu on mu.id=cl.municipality_id and mu.ibge_code='2504009'
  where coalesce((cl.evidence->>'source_count')::integer,0)>=2
   and cl.confidence>=80
   and nullif(cl.normalized_name,'') is not null
  order by cl.normalized_name,cl.confidence desc,coalesce((cl.evidence->>'source_count')::integer,0) desc,cl.cluster_key
 ), member_facts as (
  select cp.normalized_name,cp.display_name,cp.confidence,cp.evidence,cp.municipality_id,
   c.id candidate_id,c.candidate_name,c.claimed_address,c.claimed_stage,c.source_id,c.proposed_developer_id,
   s.source_type,s.name source_name,s.base_url,
   row_number() over(partition by cp.normalized_name order by
    case when s.source_type='developer_official_site' then 1 when s.source_type='official_government' then 2 when s.source_type='partner_catalog' then 3 else 4 end,
    length(coalesce(c.claimed_address,'')) desc,coalesce(c.confidence,0) desc) rn
  from cluster_pick cp
  join public.development_candidate_clusters cl on cl.normalized_name=cp.normalized_name and cl.municipality_id=cp.municipality_id
   and coalesce((cl.evidence->>'source_count')::integer,0)>=2 and cl.confidence>=80
  join public.development_candidate_cluster_members cm on cm.cluster_id=cl.id
  join public.discovery_candidates c on c.id=cm.candidate_id and c.review_status<>'rejected'
  join public.data_sources s on s.id=c.source_id
 ), canonical_rows as (
  select distinct on (normalized_name)
   normalized_name,display_name,confidence,evidence,municipality_id,candidate_id,candidate_name,
   claimed_address,claimed_stage,source_id,proposed_developer_id,source_type,source_name,base_url
  from member_facts where rn=1
  order by normalized_name
 ), inserted as (
  insert into public.developments(
   municipality_id,developer_id,name,normalized_name,development_type,property_types,sales_status,
   construction_stage,address,neighborhood,city,state_code,total_units,verification_status,
   primary_source_id,source_confidence,canonical_key,extra_attributes,created_at,updated_at
  )
  select
   cr.municipality_id,
   coalesce(cr.proposed_developer_id,(
    select c2.proposed_developer_id from public.discovery_candidates c2
    where c2.municipality_id=cr.municipality_id
     and regexp_replace(translate(lower(trim(c2.candidate_name)),
      'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g')=cr.normalized_name
     and c2.proposed_developer_id is not null order by c2.confidence desc limit 1
   )),
   cr.display_name,cr.normalized_name,'residential',array['apartment']::text[],'unknown',
   case when cr.claimed_stage in ('pre_launch','launch','under_construction','completed') then cr.claimed_stage else 'unknown' end,
   cr.claimed_address,
   (regexp_match(coalesce(cr.claimed_address,''),'(?:-|,)\\s*([^,-]+)\\s*(?:,|-)?\\s*Campina Grande'))[1],
   'Campina Grande','PB',
   (select nullif(c3.raw_claims->>'units','')::integer from public.discovery_candidates c3
    where c3.id in (select candidate_id from member_facts mf where mf.normalized_name=cr.normalized_name)
     and coalesce(c3.raw_claims->>'units','') ~ '^[0-9]+$' limit 1),
   case when cr.source_type in ('developer_official_site','official_government') then 'partially_verified' else 'candidate' end,
   case when cr.source_type in ('developer_official_site','official_government') then cr.source_id else null end,
   cr.confidence,'campina-grande|'||cr.normalized_name,
   jsonb_build_object('materialized_from_multisource_cluster',true,'cluster_evidence',cr.evidence,
    'identity_sources',cr.evidence->'source_urls','source_count',cr.evidence->'source_count',
    'commercial_availability','not_confirmed','publication_gate','broker_minimum_readiness_required'),
   v_now,v_now
  from canonical_rows cr
  where not exists(select 1 from public.developments d where d.canonical_key='campina-grande|'||cr.normalized_name)
  on conflict(canonical_key) do nothing
  returning id
 )
 select count(*) into v_created from inserted;

 update public.developments d
 set developer_id=coalesce(d.developer_id,(
   select c.proposed_developer_id from public.discovery_candidates c
   where c.municipality_id=d.municipality_id
    and regexp_replace(translate(lower(trim(c.candidate_name)),
     'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g')=d.normalized_name
    and c.proposed_developer_id is not null order by c.confidence desc limit 1
  )),
  updated_at=v_now
 where d.municipality_id=(select id from public.municipalities where ibge_code='2504009')
  and d.developer_id is null
  and exists(select 1 from public.development_candidate_clusters cl where cl.normalized_name=d.normalized_name and coalesce((cl.evidence->>'source_count')::int,0)>=2);
 get diagnostics v_updated=row_count;

 insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at)
 select distinct c.id,d.id,'confirmed','multi_source_exact_project_name_and_street',least(98,cl.confidence),
  c.source_id,
  jsonb_build_object('cluster_key',cl.cluster_key,'cluster_confidence',cl.confidence,'source_count',cl.evidence->'source_count',
   'candidate_address',c.claimed_address,'source_url',c.source_url,
   'identity_basis','same normalized project name and street across independent source records',
   'limitations','Identity match only; sales availability, unit stock, price and legal registration must be confirmed separately.'),
  v_now
 from public.development_candidate_clusters cl
 join public.municipalities mu on mu.id=cl.municipality_id and mu.ibge_code='2504009'
 join public.development_candidate_cluster_members cm on cm.cluster_id=cl.id
 join public.discovery_candidates c on c.id=cm.candidate_id and c.review_status<>'rejected'
 join public.developments d on d.canonical_key='campina-grande|'||cl.normalized_name
 where coalesce((cl.evidence->>'source_count')::integer,0)>=2 and cl.confidence>=80
 on conflict(candidate_id) do update set
  development_id=excluded.development_id,match_status='confirmed',match_method=excluded.match_method,
  confidence=greatest(public.development_candidate_matches.confidence,excluded.confidence),
  source_id=excluded.source_id,evidence=excluded.evidence,verified_at=v_now,updated_at=v_now
 where public.development_candidate_matches.match_status<>'confirmed'
  or public.development_candidate_matches.development_id=excluded.development_id;
 get diagnostics v_matches=row_count;

 update public.discovery_candidates c
 set canonical_development_id=d.id,
  review_status=case when c.review_status='needs_validation' then 'accepted' else c.review_status end,
  reviewer_notes=coalesce(c.reviewer_notes,'')||case when coalesce(c.reviewer_notes,'')='' then '' else ' | ' end||
   'Identidade associada por correspondência exata de nome e logradouro em pelo menos duas fontes independentes; disponibilidade comercial não confirmada.',
  last_seen_at=greatest(c.last_seen_at,v_now)
 from public.development_candidate_matches m
 join public.developments d on d.id=m.development_id
 where m.candidate_id=c.id and m.match_status='confirmed'
  and d.canonical_key like 'campina-grande|%'
  and c.municipality_id=(select id from public.municipalities where ibge_code='2504009');

 update public.development_candidate_clusters cl
 set canonical_development_id=d.id,cluster_status='confirmed',updated_at=v_now
 from public.developments d
 where d.canonical_key='campina-grande|'||cl.normalized_name
  and cl.municipality_id=d.municipality_id
  and coalesce((cl.evidence->>'source_count')::integer,0)>=2;

 return jsonb_build_object('status','success','new_canonical_developments',v_created,
  'candidate_matches_upserted',v_matches,'developer_links_updated',v_updated,'finished_at',v_now);
end;
$$;

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
values('weekly_multi_source_catalog_materialization','20 8 * * 1','America/Fortaleza',true,
 '{"function":"radar_materialize_multisource_clusters","scope":"Campina Grande","purpose":"criar cadastros canônicos a partir de identidade corroborada em múltiplas fontes"}'::jsonb)
on conflict(name) do update set cron_expression=excluded.cron_expression,timezone=excluded.timezone,enabled=true,config=excluded.config,updated_at=now();

do $$
begin
 if not exists(select 1 from cron.job where jobname='radar-weekly-multisource-catalog-materialization-monday') then
  perform cron.schedule('radar-weekly-multisource-catalog-materialization-monday','20 11 * * 1',
   'select public.radar_materialize_multisource_clusters();');
 end if;
 if not exists(select 1 from cron.job where jobname='radar-weekly-final-catalog-projection-monday') then
  perform cron.schedule('radar-weekly-final-catalog-projection-monday','25 11 * * 1',
   'select public.radar_project_confirmed_kenlo_details();');
 end if;
end $$;

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
values('weekly_final_catalog_projection','25 8 * * 1','America/Fortaleza',true,
 '{"function":"radar_project_confirmed_kenlo_details","scope":"Campina Grande","purpose":"projetar dados após correspondência multifuente"}'::jsonb)
on conflict(name) do update set cron_expression=excluded.cron_expression,timezone=excluded.timezone,enabled=true,config=excluded.config,updated_at=now();
