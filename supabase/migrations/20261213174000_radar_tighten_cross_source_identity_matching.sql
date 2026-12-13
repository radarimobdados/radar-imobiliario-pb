
create or replace function public.radar_link_cross_source_candidates()
returns jsonb language plpgsql security definer set search_path=public,extensions as $$
declare v_updated integer:=0;v_evidence integer:=0;v_matches integer:=0;
begin
 with kenlo_base as (
  select c.id candidate_id,c.candidate_name,c.claimed_address,c.proposed_developer,c.proposed_developer_id,c.claimed_stage,c.confidence,
   sr.source_url detail_url,
   regexp_replace(translate(lower(public.radar_clean_candidate_heading(c.candidate_name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g') norm_name
  from public.discovery_candidates c join public.source_records sr on sr.candidate_id=c.id
  join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
  join public.municipalities mu on mu.id=c.municipality_id and mu.ibge_code='2504009'
  where sr.external_id like 'kenlo-detail:%' and nullif(trim(c.claimed_address),'') is not null
 ), kenlo_normalized as (
  select *,regexp_replace(regexp_replace(regexp_replace(norm_name,'^(residencial|condominio|edificio)',''),'residence$',''),'club$','') norm_key
  from kenlo_base
 ), kenlo_unique as (
  select norm_key,min(claimed_address) claimed_address,min(proposed_developer) proposed_developer,
   min(proposed_developer_id::text)::uuid proposed_developer_id,min(claimed_stage) claimed_stage,
   min(candidate_id::text)::uuid kenlo_candidate_id,min(detail_url) detail_url,
   count(distinct claimed_address) address_count,count(*) listing_count
  from kenlo_normalized group by norm_key
  having count(distinct claimed_address)=1 and length(norm_key)>=8
 ), target_base as (
  select c.id candidate_id,c.candidate_name,c.raw_claims,c.proposed_developer,c.proposed_developer_id,c.claimed_stage,c.claimed_address,
   regexp_replace(regexp_replace(regexp_replace(translate(lower(public.radar_clean_candidate_heading(c.candidate_name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','','g'),'^(residencial|condominio|edificio)',''),'residence$','') norm_key
  from public.discovery_candidates c join public.data_sources ds on ds.id=c.source_id
  join public.municipalities mu on mu.id=c.municipality_id and mu.ibge_code='2504009'
  where ds.source_type in ('broker_listing_catalog','broker_listing','real_estate_listing_portal','partner_catalog')
   and c.review_status<>'rejected' and c.claimed_address is null
 ), proposals as (
  select t.*,k.claimed_address matched_address,k.proposed_developer matched_developer,k.proposed_developer_id matched_developer_id,
   k.claimed_stage matched_stage,k.kenlo_candidate_id,k.detail_url,k.listing_count,
   row_number() over(partition by t.candidate_id order by length(k.norm_key) desc) rn
  from target_base t join kenlo_unique k on (
   t.norm_key=k.norm_key
   or (
    length(t.norm_key)>=10 and k.norm_key like t.norm_key||'%'
    and not (t.norm_key ~ '(i|ii|iii|iv|v|vi|vii|viii|ix|x)$' and k.norm_key ~ '(i|ii|iii|iv|v|vi|vii|viii|ix|x)$' and t.norm_key<>k.norm_key)
   )
   or (
    length(k.norm_key)>=10 and t.norm_key like k.norm_key||'%'
    and not (t.norm_key ~ '(i|ii|iii|iv|v|vi|vii|viii|ix|x)$' and k.norm_key ~ '(i|ii|iii|iv|v|vi|vii|viii|ix|x)$' and t.norm_key<>k.norm_key)
   )
  )
 ), chosen as (select * from proposals where rn=1),
 updated as (
  update public.discovery_candidates c set
   claimed_address=coalesce(c.claimed_address,ch.matched_address),
   proposed_developer=coalesce(c.proposed_developer,ch.matched_developer),
   proposed_developer_id=coalesce(c.proposed_developer_id,ch.matched_developer_id),
   claimed_stage=coalesce(c.claimed_stage,ch.matched_stage),
   confidence=greatest(coalesce(c.confidence,0),55),
   raw_claims=coalesce(c.raw_claims,'{}'::jsonb)||jsonb_build_object('cross_source_matches',
    coalesce(c.raw_claims->'cross_source_matches','{}'::jsonb)||jsonb_build_object(ch.kenlo_candidate_id::text,
     jsonb_build_object('matched_candidate_id',ch.kenlo_candidate_id,'matched_listing_url',ch.detail_url,'matched_address',ch.matched_address,
      'matched_developer',ch.matched_developer,'method','normalized_project_name_exact_or_safe_suffix','source_listing_count',ch.listing_count,'identity_status','proposed_not_verified')))
  from chosen ch where c.id=ch.candidate_id returning c.id
 ) select count(*) into v_updated from updated;

 with matched as (
  select c.id candidate_id,c.raw_claims->'cross_source_matches' matches
  from public.discovery_candidates c join public.data_sources ds on ds.id=c.source_id
  where ds.source_type in ('broker_listing_catalog','broker_listing','real_estate_listing_portal','partner_catalog')
   and c.raw_claims ? 'cross_source_matches'
 ), evidence_rows as (
  select m.candidate_id,k.key::uuid kenlo_candidate_id,k.value->>'matched_listing_url' detail_url,k.value->>'matched_address' matched_address
  from matched m cross join lateral jsonb_each(m.matches) k
 )
 insert into public.evidence_records(source_id,candidate_id,field_name,field_value,source_url,observed_at,confidence,is_current)
 select ds.id,e.candidate_id,'cross_source_identity:'||e.kenlo_candidate_id::text,
  jsonb_build_object('matched_candidate_id',e.kenlo_candidate_id,'matched_address',e.matched_address,'method','normalized_project_name_exact_or_safe_suffix'),
  e.detail_url,now(),70,true
 from evidence_rows e join public.discovery_candidates kc on kc.id=e.kenlo_candidate_id join public.data_sources ds on ds.id=kc.source_id
 where not exists(select 1 from public.evidence_records old where old.candidate_id=e.candidate_id and old.source_id=ds.id
  and old.field_name='cross_source_identity:'||e.kenlo_candidate_id::text and old.is_current=true);
 get diagnostics v_evidence=row_count;

 with target_matches as (
  select c.id candidate_id,dm.development_id,dm.source_id,dm.evidence
  from public.discovery_candidates c join public.data_sources ds on ds.id=c.source_id
  cross join lateral jsonb_each(coalesce(c.raw_claims->'cross_source_matches','{}'::jsonb)) link
  join public.development_candidate_matches dm on dm.candidate_id=(link.key)::uuid and dm.match_status='confirmed'
  where ds.source_type in ('broker_listing_catalog','broker_listing','real_estate_listing_portal','partner_catalog')
 )
 insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,updated_at)
 select candidate_id,development_id,'proposed','cross_source_project_identity',75,source_id,
  coalesce(evidence,'{}'::jsonb)||jsonb_build_object('cross_source_match',true),now()
 from target_matches
 on conflict(candidate_id) do update set development_id=excluded.development_id,
  match_status=case when public.development_candidate_matches.match_status='confirmed' then 'confirmed' else 'proposed' end,
  match_method=excluded.match_method,confidence=greatest(public.development_candidate_matches.confidence,excluded.confidence),
  source_id=excluded.source_id,evidence=excluded.evidence,updated_at=now();
 get diagnostics v_matches=row_count;
 return jsonb_build_object('status','success','candidate_records_enriched',v_updated,'evidence_records_inserted',v_evidence,'development_matches_proposed',v_matches,'finished_at',now());
end;
$$;

with bad as (
 select c.id target_id,(link.key)::uuid kenlo_id
 from public.discovery_candidates c join public.data_sources ds on ds.id=c.source_id
 cross join lateral jsonb_each(coalesce(c.raw_claims->'cross_source_matches','{}'::jsonb)) link
 join public.discovery_candidates k on k.id=(link.key)::uuid
 where ds.name='Gold Imóveis - Lançamentos Campina Grande'
  and c.candidate_name='Vibe Residence II' and k.candidate_name='Vibe Residence I'
), retired as (
 update public.evidence_records e set is_current=false
 from bad b join public.discovery_candidates k on k.id=b.kenlo_id
 join public.data_sources ds on ds.name='Kenlo - Fichas detalhadas dos anúncios de empreendimentos novos'
 where e.candidate_id=b.target_id and e.source_id=ds.id and e.field_name='cross_source_identity:'||b.kenlo_id::text and e.is_current
 returning e.id
)
update public.discovery_candidates c set
 claimed_address=null,proposed_developer=null,proposed_developer_id=null,claimed_stage=null,confidence=35,
 raw_claims=coalesce(raw_claims,'{}'::jsonb)-'cross_source_matches'
from bad where c.id=bad.target_id;

delete from public.development_candidate_matches m using public.discovery_candidates c,public.data_sources ds
where m.candidate_id=c.id and c.source_id=ds.id and ds.name='Gold Imóveis - Lançamentos Campina Grande'
 and c.candidate_name='Vibe Residence II' and m.match_status='proposed' and m.match_method='cross_source_project_identity';
