with matched as (
 select m.development_id,sr.external_id,sr.source_url,sr.candidate_id,sr.payload
 from public.development_candidate_matches m join public.source_records sr on sr.candidate_id=m.candidate_id
 join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
 where m.match_status='confirmed' and sr.external_id like 'kenlo-detail:%'
), media_raw as (
 select m.development_id,m.external_id,m.source_url,m.candidate_id,m.payload,x.item,x.ord,
 regexp_replace(m.external_id,'^kenlo-detail:','') listing_id
 from matched m cross join lateral jsonb_array_elements(coalesce(m.payload->'media_items','[]'::jsonb)) with ordinality as x(item,ord)
), media as (
 select distinct on (item->>'url') * from media_raw where nullif(item->>'url','') is not null order by item->>'url',development_id,external_id
)
insert into public.media_assets(development_id,media_type,title,description,source_url,source_id,is_primary,captured_at,content_hash,metadata)
select m.development_id,case when m.item->>'media_type' in ('photo','floor_plan','render') then m.item->>'media_type' else 'other' end,
 coalesce(nullif(m.item->>'alt',''),m.payload->>'project_name','Imagem do empreendimento'),
 'Imagem de anúncio no portal Kenlo; conteúdo publicitário de corretor, confirmar natureza e atualidade com a construtora.',
 m.item->>'url',(select id from public.data_sources where base_url='https://portal.kenlo.com.br/empreendimento/'),
 (m.ord=1 and not exists(select 1 from public.media_assets existing where existing.development_id=m.development_id and existing.is_primary=true)),
 nullif(m.payload->>'observed_at','')::timestamptz,md5(m.item->>'url'),
 jsonb_build_object('listing_id',m.listing_id,'candidate_id',m.candidate_id,'alt',m.item->>'alt','broker_reported',true,'source_confidence',70,'source_disclaimer',m.payload->'source_disclaimer')
from media m on conflict(source_url) do update set development_id=coalesce(public.media_assets.development_id,excluded.development_id),
 media_type=excluded.media_type,title=excluded.title,description=excluded.description,source_id=excluded.source_id,
 is_primary=public.media_assets.is_primary or excluded.is_primary,captured_at=excluded.captured_at,content_hash=excluded.content_hash,metadata=excluded.metadata;

with matched as (
 select m.development_id,sr.external_id,sr.candidate_id,sr.payload
 from public.development_candidate_matches m join public.source_records sr on sr.candidate_id=m.candidate_id
 join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
 where m.match_status='confirmed' and sr.external_id like 'kenlo-detail:%'
), amenity_names as (
 select distinct trim(a.name) name,trim(both '_' from lower(regexp_replace(translate(lower(trim(a.name)),'áàâãäéèêëíìîïóòôõöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','_','g'))) normalized_name
 from matched m cross join lateral jsonb_array_elements_text(coalesce(m.payload->'amenities','[]'::jsonb)) as a(name)
 where nullif(trim(a.name),'') is not null
)
insert into public.amenity_catalog(name,normalized_name,category)
select a.name,a.normalized_name,
 case when a.normalized_name ~ '(academia|fitness|ginastica)' then 'fitness'
  when a.normalized_name ~ '(piscina|playground|brinquedoteca|churrasqueira|gourmet|lounge|solarium|deck|quadra|salao|pet|spa|sauna)' then 'leisure'
  when a.normalized_name ~ '(portaria|seguranca|camera|monitoramento)' then 'security'
  when a.normalized_name ~ '(bicicletario|elevador|vaga|estacionamento)' then 'mobility'
  when a.normalized_name ~ '(lavanderia|coworking|market|internet|agua|esgoto|gas|energia|iluminacao|acessibilidade)' then 'services'
  when a.normalized_name ~ '(terraco|jardim|praca|varanda)' then 'outdoor'
  when a.normalized_name ~ '(festas|eventos)' then 'events' else 'other' end
from amenity_names a where not exists(select 1 from public.amenity_catalog ac where lower(ac.name)=lower(a.name) or ac.normalized_name=a.normalized_name)
on conflict(normalized_name) do nothing;

with matched as (
 select m.development_id,sr.external_id,sr.candidate_id,sr.payload
 from public.development_candidate_matches m join public.source_records sr on sr.candidate_id=m.candidate_id
 join public.data_sources ds on ds.id=sr.source_id and ds.base_url='https://portal.kenlo.com.br/empreendimento/'
 where m.match_status='confirmed' and sr.external_id like 'kenlo-detail:%'
), amenity_names as (
 select distinct m.development_id,m.external_id,m.candidate_id,m.payload,trim(a.name) name,
 trim(both '_' from lower(regexp_replace(translate(lower(trim(a.name)),'áàâãäéèêëíìîïóòôöúùûüç','aaaaaeeeeiiiiooooouuuuc'),'[^a-z0-9]+','_','g'))) normalized_name
 from matched m cross join lateral jsonb_array_elements_text(coalesce(m.payload->'amenities','[]'::jsonb)) as a(name)
), evidence as (
 select e.id,e.candidate_id,e.field_name from public.evidence_records e
 where e.source_id=(select id from public.data_sources where base_url='https://portal.kenlo.com.br/empreendimento/') and e.is_current=true
)
insert into public.development_amenities(development_id,amenity_id,status,details,source_evidence_id)
select distinct a.development_id,ac.id,'unknown',
 'Característica anunciada em ficha de corretor no portal Kenlo; confirmação de inclusão e entrega com a construtora pendente.',e.id
from amenity_names a join public.amenity_catalog ac on lower(ac.name)=lower(a.name) or ac.normalized_name=a.normalized_name
left join evidence e on e.candidate_id=a.candidate_id and e.field_name='kenlo_detail_snapshot:'||regexp_replace(a.external_id,'^kenlo-detail:','')
on conflict(development_id,amenity_id) do update set status=case when public.development_amenities.status='included' then 'included' else 'unknown' end,
 details=excluded.details,source_evidence_id=coalesce(excluded.source_evidence_id,public.development_amenities.source_evidence_id);
