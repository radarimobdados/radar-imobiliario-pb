create or replace function public.radar_refresh_kenlo_candidate_clusters()
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_started timestamptz:=now();v_matches integer:=0;v_clusters integer:=0;v_members integer:=0;
begin
 update public.collection_schedules set last_started_at=v_started,last_status='running',updated_at=now() where name='weekly_candidate_cluster_refresh';
 with base as (
  select c.id candidate_id,c.municipality_id,c.candidate_name,c.claimed_address,c.confidence,sr.external_id,sr.source_url,sr.payload,
   regexp_replace(coalesce(c.claimed_address,''),'\s+-\s+.*$','') candidate_street,
   regexp_replace(coalesce(d.address,''),'\s+[0-9]+.*$','') canonical_street,
   d.id development_id,d.name development_name,d.developer_id,dev.trade_name developer_name
  from public.discovery_candidates c join public.source_records sr on sr.candidate_id=c.id
  join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
  left join public.developments d on true left join public.developers dev on dev.id=d.developer_id
  where sr.external_id like 'kenlo-detail:%' and nullif(c.claimed_address,'') is not null
 ), normalized as (
  select *,regexp_replace(translate(lower(trim(candidate_name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') candidate_norm,
   regexp_replace(translate(lower(trim(development_name)),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') development_norm,
   regexp_replace(translate(lower(regexp_replace(candidate_street,'^(rua|avenida|av\.|travessa|alameda|praça|rodovia|estrada)\s*','', 'i')),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') candidate_street_norm,
   regexp_replace(translate(lower(regexp_replace(canonical_street,'^(rua|avenida|av\.|travessa|alameda|praça|rodovia|estrada)\s*','', 'i')),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') development_street_norm
  from base
 ), proposed_matches as (
  select *,row_number() over(partition by candidate_id order by (candidate_norm=development_norm) desc,abs(length(candidate_norm)-length(development_norm)),development_id) rn
  from normalized where development_id is not null and candidate_street_norm=development_street_norm
   and (candidate_norm=development_norm or development_norm like candidate_norm||'%' or candidate_norm like development_norm||'%')
 ), upsert_matches as (
  insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at,updated_at)
  select candidate_id,development_id,'confirmed','exact_street_and_project_name_prefix',95,
   (select id from public.data_sources where base_url='https://portal.kenlo.com.br/empreendimento/'),
   jsonb_build_object('listing_id',regexp_replace(external_id,'^kenlo-detail:',''),'candidate_name',candidate_name,'candidate_address',claimed_address,
    'canonical_name',development_name,'canonical_street',canonical_street,'detail_url',source_url,
    'rationale','Correspondência automática por nome idêntico/variante prefixada e logradouro normalizado idêntico.'),now(),now()
  from proposed_matches where rn=1
  on conflict(candidate_id) do update set development_id=excluded.development_id,match_status='confirmed',match_method=excluded.match_method,
   confidence=excluded.confidence,source_id=excluded.source_id,evidence=excluded.evidence,verified_at=now(),updated_at=now()
  returning candidate_id
 ) select count(*) into v_matches from upsert_matches;
 update public.discovery_candidates c set review_status='accepted',proposed_developer_id=d.developer_id,proposed_developer=dev.trade_name,
  raw_claims=coalesce(c.raw_claims,'{}'::jsonb)||jsonb_build_object('matched_development_id',d.id,'candidate_match_status','confirmed','candidate_match_confidence',95)
 from public.development_candidate_matches m join public.developments d on d.id=m.development_id
 join public.developers dev on dev.id=d.developer_id where c.id=m.candidate_id and m.match_status='confirmed';

 with base as (
  select c.id candidate_id,c.municipality_id,c.candidate_name,c.claimed_address,c.confidence,sr.external_id,sr.source_url,
   m.development_id,regexp_replace(coalesce(c.claimed_address,''),'\s+-\s+.*$','') street_part
  from public.discovery_candidates c join public.source_records sr on sr.candidate_id=c.id
  join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
  left join public.development_candidate_matches m on m.candidate_id=c.id and m.match_status='confirmed'
  where sr.external_id like 'kenlo-detail:%' and nullif(c.claimed_address,'') is not null
 ), normalized as (
  select *,regexp_replace(translate(lower(trim(candidate_name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_name,
   regexp_replace(translate(lower(regexp_replace(street_part,'^(rua|avenida|av\.|travessa|alameda|praça|rodovia|estrada)\s*','', 'i')),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_street
  from base
 ), grouped as (
  select municipality_id,normalized_name,normalized_street,normalized_name||'|'||normalized_street cluster_key,min(candidate_name) display_name,count(*) listing_count,
   case when count(distinct development_id)=1 then (array_agg(distinct development_id) filter(where development_id is not null))[1] else null end canonical_development_id,
   avg(coalesce(confidence,0)) avg_confidence,
   jsonb_build_object('listing_count',count(*),'listing_ids',jsonb_agg(distinct external_id order by external_id),
    'candidate_ids',jsonb_agg(distinct candidate_id order by candidate_id),'address_claims',jsonb_agg(distinct claimed_address),'source_urls',jsonb_agg(distinct source_url)) evidence
  from normalized group by municipality_id,normalized_name,normalized_street
 )
 insert into public.development_candidate_clusters(cluster_key,municipality_id,canonical_development_id,display_name,normalized_name,normalized_street,cluster_status,confidence,source_id,evidence,updated_at)
 select cluster_key,municipality_id,canonical_development_id,display_name,normalized_name,normalized_street,
  case when canonical_development_id is not null then 'confirmed' else 'proposed' end,
  case when canonical_development_id is not null then 95 when listing_count>1 then 90 else greatest(75,avg_confidence) end,
  (select id from public.data_sources where base_url='https://portal.kenlo.com.br/empreendimento/'),evidence,now()
 from grouped on conflict(cluster_key) do update set canonical_development_id=coalesce(excluded.canonical_development_id,public.development_candidate_clusters.canonical_development_id),
  display_name=excluded.display_name,cluster_status=case when excluded.canonical_development_id is not null then 'confirmed' else public.development_candidate_clusters.cluster_status end,
  confidence=greatest(public.development_candidate_clusters.confidence,excluded.confidence),evidence=excluded.evidence,updated_at=now();
 get diagnostics v_clusters=row_count;

 with base as (
  select c.id candidate_id,c.claimed_address,c.candidate_name,sr.external_id,sr.source_url,regexp_replace(coalesce(c.claimed_address,''),'\s+-\s+.*$','') street_part
  from public.discovery_candidates c join public.source_records sr on sr.candidate_id=c.id
  join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
  where sr.external_id like 'kenlo-detail:%' and nullif(c.claimed_address,'') is not null
 ), normalized as (
  select *,regexp_replace(translate(lower(trim(candidate_name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_name,
   regexp_replace(translate(lower(regexp_replace(street_part,'^(rua|avenida|av\.|travessa|alameda|praça|rodovia|estrada)\s*','', 'i')),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_street
  from base
 )
 insert into public.development_candidate_cluster_members(cluster_id,candidate_id,listing_id,source_url)
 select cl.id,n.candidate_id,regexp_replace(n.external_id,'^kenlo-detail:',''),n.source_url
 from normalized n join public.development_candidate_clusters cl on cl.cluster_key=n.normalized_name||'|'||n.normalized_street
 on conflict(candidate_id) do update set cluster_id=excluded.cluster_id,listing_id=excluded.listing_id,source_url=excluded.source_url;
 get diagnostics v_members=row_count;

 update public.collection_schedules set last_finished_at=now(),last_status='success',updated_at=now() where name='weekly_candidate_cluster_refresh';
 return jsonb_build_object('status','success','candidate_matches_upserted',v_matches,'clusters_upserted',v_clusters,'cluster_members_upserted',v_members,'finished_at',now());
exception when others then
 update public.collection_schedules set last_finished_at=now(),last_status='error',updated_at=now() where name='weekly_candidate_cluster_refresh';
 raise;
end $$;
revoke all on function public.radar_refresh_kenlo_candidate_clusters() from public,anon,authenticated;
grant execute on function public.radar_refresh_kenlo_candidate_clusters() to service_role;

insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
values('weekly_kenlo_detail_refresh','15 7 * * 1','America/Fortaleza',true,jsonb_build_object('purpose','Refresh detailed Kenlo listings, unit configurations, prices, advertised amenities, images, legal claims and advertiser contacts.','function','radar-kenlo-detail-collector'))
on conflict(name) do update set cron_expression=excluded.cron_expression,timezone=excluded.timezone,enabled=true,config=excluded.config,updated_at=now();
insert into public.collection_schedules(name,cron_expression,timezone,enabled,config)
values('weekly_candidate_cluster_refresh','45 7 * * 1','America/Fortaleza',true,jsonb_build_object('purpose','Resolve duplicate broker listings by project and street, match candidates to canonical developments and refresh candidate clusters.','function','radar_refresh_kenlo_candidate_clusters'))
on conflict(name) do update set cron_expression=excluded.cron_expression,timezone=excluded.timezone,enabled=true,config=excluded.config,updated_at=now();
do $$
declare v_job_id bigint;
begin
 select jobid into v_job_id from cron.job where jobname='radar-weekly-candidate-cluster-refresh-monday' limit 1;
 if v_job_id is not null then perform cron.unschedule(v_job_id); end if;
 perform cron.schedule('radar-weekly-candidate-cluster-refresh-monday','45 10 * * 1','select public.radar_refresh_kenlo_candidate_clusters();');
end $$;
