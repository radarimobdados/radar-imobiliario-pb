create table if not exists public.development_candidate_clusters(
 id uuid primary key default gen_random_uuid(),cluster_key text not null unique,
 municipality_id uuid references public.municipalities(id),canonical_development_id uuid references public.developments(id),
 display_name text not null,normalized_name text not null,normalized_street text not null,
 cluster_status text not null default 'proposed' check(cluster_status in ('proposed','confirmed','rejected')),
 confidence numeric(5,2) not null default 0 check(confidence>=0 and confidence<=100),
 source_id uuid references public.data_sources(id),evidence jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),updated_at timestamptz not null default now()
);
create table if not exists public.development_candidate_cluster_members(
 cluster_id uuid not null references public.development_candidate_clusters(id) on delete cascade,
 candidate_id uuid not null unique references public.discovery_candidates(id) on delete cascade,
 listing_id text,source_url text,created_at timestamptz not null default now(),primary key(cluster_id,candidate_id)
);
create index if not exists development_candidate_cluster_members_candidate_idx on public.development_candidate_cluster_members(candidate_id);
alter table public.development_candidate_clusters enable row level security;
alter table public.development_candidate_cluster_members enable row level security;
revoke all on public.development_candidate_clusters,public.development_candidate_cluster_members from anon,authenticated;
grant select,insert,update,delete on public.development_candidate_clusters,public.development_candidate_cluster_members to service_role;

update public.discovery_candidates set review_status='rejected',claimed_address=null,
 raw_claims=coalesce(raw_claims,'{}'::jsonb)||jsonb_build_object('rejection_reason','Legacy generic heading candidate superseded by per-listing candidate with detail evidence','superseded_at',now())
where source_id=(select id from public.data_sources where base_url='https://portal.kenlo.com.br/imoveis/novos/campina-grande') and external_key like 'heading:%';

with base as (
 select c.id candidate_id,c.municipality_id,c.candidate_name,c.claimed_address,c.confidence,sr.external_id,sr.source_url,sr.payload,dcm.development_id,
  regexp_replace(coalesce(c.claimed_address,''),'\s+-\s+.*$','') street_part
 from public.discovery_candidates c join public.source_records sr on sr.candidate_id=c.id
 join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
 left join public.development_candidate_matches dcm on dcm.candidate_id=c.id and dcm.match_status='confirmed'
 where sr.external_id like 'kenlo-detail:%' and nullif(c.claimed_address,'') is not null
), normalized as (
 select *,regexp_replace(translate(lower(trim(candidate_name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_name,
 regexp_replace(translate(lower(regexp_replace(street_part,'^(rua|avenida|av\.|travessa|alameda|praça|rodovia|estrada)\s*','', 'i')),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') normalized_street
 from base
), grouped as (
 select municipality_id,normalized_name,normalized_street,normalized_name||'|'||normalized_street cluster_key,min(candidate_name) display_name,
  count(*) listing_count,(array_agg(distinct development_id) filter(where development_id is not null))[1] canonical_development_id,
  avg(coalesce(confidence,0)) avg_confidence,
  jsonb_build_object('listing_count',count(*),'listing_ids',jsonb_agg(distinct external_id order by external_id),
   'candidate_ids',jsonb_agg(distinct candidate_id order by candidate_id),'address_claims',jsonb_agg(distinct claimed_address),
   'source_urls',jsonb_agg(distinct source_url)) evidence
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

with base as (
 select c.id candidate_id,c.claimed_address,c.candidate_name,sr.external_id,sr.source_url,
  regexp_replace(coalesce(c.claimed_address,''),'\s+-\s+.*$','') street_part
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

create or replace view public.development_candidate_cluster_summary with (security_invoker=true) as
select cl.id cluster_id,cl.cluster_key,cl.display_name,cl.normalized_street,cl.cluster_status,cl.confidence,
 cl.canonical_development_id,d.name canonical_development_name,count(distinct cm.candidate_id) listing_count,
 min(nullif(sr.payload->>'price_min_brl','')::numeric) lowest_advertised_price,
 max(nullif(sr.payload->>'price_min_brl','')::numeric) highest_advertised_price,
 sum(jsonb_array_length(coalesce(sr.payload->'unit_table_rows','[]'::jsonb))) unit_table_rows,
 sum(jsonb_array_length(coalesce(sr.payload->'amenities','[]'::jsonb))) amenity_mentions,
 sum(jsonb_array_length(coalesce(sr.payload->'media_items','[]'::jsonb))) media_items,
 max(sr.payload->>'delivery_estimate') advertised_delivery,max(sr.payload->>'registry_number') advertised_registry,
 array_agg(distinct c.claimed_address) filter(where c.claimed_address is not null) address_claims,
 array_agg(distinct cm.listing_id) listing_ids
from public.development_candidate_clusters cl left join public.developments d on d.id=cl.canonical_development_id
left join public.development_candidate_cluster_members cm on cm.cluster_id=cl.id
left join public.discovery_candidates c on c.id=cm.candidate_id
left join public.source_records sr on sr.candidate_id=cm.candidate_id and sr.external_id='kenlo-detail:'||cm.listing_id
group by cl.id,cl.cluster_key,cl.display_name,cl.normalized_street,cl.cluster_status,cl.confidence,cl.canonical_development_id,d.name;
revoke all on public.development_candidate_cluster_summary from public,anon,authenticated;
grant select on public.development_candidate_cluster_summary to service_role;
