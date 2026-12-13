
create or replace function public.radar_refresh_all_candidate_clusters()
returns jsonb
language plpgsql
security definer
set search_path=public,extensions
as $$
declare
 v_started timestamptz:=now();
 v_clusters integer:=0;
 v_members integer:=0;
begin
 update public.collection_schedules
 set last_started_at=v_started,last_status='running',updated_at=now()
 where name='weekly_all_candidate_cluster_refresh';

 with base as (
  select c.id candidate_id,c.municipality_id,c.candidate_name,c.claimed_address,c.confidence,c.source_id,c.source_url,
   regexp_replace(coalesce(c.claimed_address,''),'\\s+-\\s+.*$','') street_part
  from public.discovery_candidates c
  join public.municipalities m on m.id=c.municipality_id and m.ibge_code='2504009'
  where c.review_status<>'rejected'
   and nullif(trim(c.claimed_address),'') is not null
   and c.claimed_address ~* '^\\s*(rua|avenida|av\\.|travessa|alameda|praça|rodovia|estrada)'
 ), normalized as (
  select *,
   regexp_replace(translate(lower(trim(candidate_name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_name,
   regexp_replace(translate(lower(regexp_replace(street_part,'^(rua|avenida|av\\.|travessa|alameda|praça|rodovia|estrada)\\s*','', 'i')),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_street
  from base
 ), valid as (
  select * from normalized where length(normalized_name)>=5 and length(normalized_street)>=4
 ), grouped as (
  select municipality_id,normalized_name,normalized_street,normalized_name||'|'||normalized_street cluster_key,
   min(candidate_name) display_name,count(*) candidate_count,
   avg(coalesce(confidence,0)) avg_confidence,
   (array_agg(source_id order by confidence desc nulls last))[1] source_id,
   jsonb_build_object(
    'candidate_count',count(*),
    'candidate_ids',jsonb_agg(candidate_id order by candidate_id),
    'candidate_names',jsonb_agg(distinct candidate_name),
    'address_claims',jsonb_agg(distinct claimed_address),
    'source_urls',jsonb_agg(distinct source_url),
    'source_count',count(distinct source_id),
    'matching_method','normalized_project_name_and_street_across_sources'
   ) evidence
  from valid
  group by municipality_id,normalized_name,normalized_street
 ), matched as (
  select g.*,
   cm.development_id
  from grouped g
  left join lateral (
   select min(m.development_id::text)::uuid development_id
   from valid n
   join public.development_candidate_matches m on m.candidate_id=n.candidate_id and m.match_status='confirmed'
   where n.municipality_id=g.municipality_id
    and n.normalized_name=g.normalized_name
    and n.normalized_street=g.normalized_street
   having count(distinct m.development_id)=1
  ) cm on true
 )
 insert into public.development_candidate_clusters(
  cluster_key,municipality_id,canonical_development_id,display_name,normalized_name,normalized_street,
  cluster_status,confidence,source_id,evidence,updated_at
 )
 select cluster_key,municipality_id,development_id,display_name,normalized_name,normalized_street,
  case when development_id is not null then 'confirmed' else 'proposed' end,
  case when development_id is not null then 95 when candidate_count>1 then greatest(80,avg_confidence) else greatest(60,avg_confidence) end,
  source_id,evidence,now()
 from matched
 on conflict(cluster_key) do update set
  canonical_development_id=coalesce(excluded.canonical_development_id,public.development_candidate_clusters.canonical_development_id),
  display_name=excluded.display_name,
  cluster_status=case when public.development_candidate_clusters.cluster_status='confirmed' or excluded.cluster_status='confirmed' then 'confirmed' else 'proposed' end,
  confidence=greatest(public.development_candidate_clusters.confidence,excluded.confidence),
  source_id=coalesce(excluded.source_id,public.development_candidate_clusters.source_id),
  evidence=excluded.evidence,
  updated_at=now();
 get diagnostics v_clusters=row_count;

 with base as (
  select c.id candidate_id,c.candidate_name,c.claimed_address,c.source_url,c.source_id,c.municipality_id,
   regexp_replace(coalesce(c.claimed_address,''),'\\s+-\\s+.*$','') street_part
  from public.discovery_candidates c
  join public.municipalities m on m.id=c.municipality_id and m.ibge_code='2504009'
  where c.review_status<>'rejected'
   and nullif(trim(c.claimed_address),'') is not null
   and c.claimed_address ~* '^\\s*(rua|avenida|av\\.|travessa|alameda|praça|rodovia|estrada)'
 ), normalized as (
  select *,
   regexp_replace(translate(lower(trim(candidate_name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_name,
   regexp_replace(translate(lower(regexp_replace(street_part,'^(rua|avenida|av\\.|travessa|alameda|praça|rodovia|estrada)\\s*','', 'i')),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_street
  from base
 ), valid as (
  select * from normalized where length(normalized_name)>=5 and length(normalized_street)>=4
 )
 insert into public.development_candidate_cluster_members(cluster_id,candidate_id,listing_id,source_url)
 select cl.id,v.candidate_id,null,v.source_url
 from valid v
 join public.development_candidate_clusters cl
  on cl.cluster_key=v.normalized_name||'|'||v.normalized_street
 on conflict(candidate_id) do update set
  cluster_id=excluded.cluster_id,
  listing_id=coalesce(excluded.listing_id,public.development_candidate_cluster_members.listing_id),
  source_url=coalesce(excluded.source_url,public.development_candidate_cluster_members.source_url);
 get diagnostics v_members=row_count;

 update public.collection_schedules
 set last_finished_at=now(),last_status='success',updated_at=now()
 where name='weekly_all_candidate_cluster_refresh';
 return jsonb_build_object('status','success','clusters_upserted',v_clusters,'members_upserted',v_members,'finished_at',now());
exception when others then
 update public.collection_schedules set last_finished_at=now(),last_status='error',updated_at=now()
 where name='weekly_all_candidate_cluster_refresh';
 raise;
end;
$$;

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
values('weekly_all_candidate_cluster_refresh','0 8 * * 1','America/Fortaleza',true,
 '{"function":"radar_refresh_all_candidate_clusters","scope":"Campina Grande","method":"cross_source_exact_name_and_street"}'::jsonb)
on conflict(name) do update set cron_expression=excluded.cron_expression,timezone=excluded.timezone,enabled=true,config=excluded.config,updated_at=now();

do $$
begin
 if not exists(select 1 from cron.job where jobname='radar-weekly-all-candidate-cluster-refresh-monday') then
  perform cron.schedule('radar-weekly-all-candidate-cluster-refresh-monday','0 11 * * 1',
   'select public.radar_refresh_all_candidate_clusters();');
 end if;
end $$;
