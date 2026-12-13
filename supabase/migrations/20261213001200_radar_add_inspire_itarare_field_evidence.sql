insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select s.id,d.id,v.field_name,v.field_value,v.url,v.confidence,v.observed_at,true
from public.developments d
cross join public.data_sources s
cross join (values
('total_units','256'::jsonb,'https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf',95::numeric,'2026-07-14T12:00:00Z'::timestamptz),
('address','"Rua José Maria Filho, 1069"'::jsonb,'https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf',95::numeric,'2026-07-14T12:00:00Z'::timestamptz),
('construction_stage','"under_construction"'::jsonb,'https://planoincorporacoes.com.br/empreendimentos/',90::numeric,now()),
('area_m2','42.07'::jsonb,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',75::numeric,'2026-11-25T12:00:00Z'::timestamptz),
('bedrooms','2'::jsonb,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',75::numeric,'2026-11-25T12:00:00Z'::timestamptz),
('towers','2'::jsonb,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',75::numeric,'2026-11-25T12:00:00Z'::timestamptz),
('floors_per_tower','15'::jsonb,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',75::numeric,'2026-11-25T12:00:00Z'::timestamptz),
('estimated_delivery_date','"2029-04-30"'::jsonb,'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',75::numeric,'2026-11-25T12:00:00Z'::timestamptz)
) v(field_name,field_value,url,confidence,observed_at)
where d.canonical_key='campina-grande|inspire-itarare-residence-i'
and s.name=case when v.url like '%cehap%' then 'CEHAP-PB - Homologações de empreendimentos 2026' when v.url like '%planoincorporacoes%' then 'Plano Incorporações - Site oficial' else 'Yincorp/Órulo - Catálogo de empreendimentos' end
and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.field_name=v.field_name and e.source_id=s.id and e.is_current=true);

insert into public.evidence_records(source_id,development_id,field_name,field_value,source_url,confidence,is_current)
select s.id,d.id,'amenity',jsonb_build_object('name',a.name,'status','included'),
'https://www.yincorp.com.br/pb/campina-grande/empreendimento/inspire-itarare-residence--orulo-83733',75,true
from public.developments d cross join public.data_sources s cross join public.development_amenities da
join public.amenity_catalog a on a.id=da.amenity_id
where d.id=da.development_id and d.canonical_key='campina-grande|inspire-itarare-residence-i' and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.field_name='amenity' and e.field_value->>'name'=a.name and e.source_id=s.id);

update public.development_amenities da set source_evidence_id=e.id
from public.evidence_records e, public.amenity_catalog a, public.developments d
where da.amenity_id=a.id and da.development_id=d.id and e.development_id=d.id and e.field_name='amenity' and e.field_value->>'name'=a.name
and d.canonical_key='campina-grande|inspire-itarare-residence-i' and da.source_evidence_id is null;