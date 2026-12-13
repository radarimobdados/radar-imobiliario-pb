insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,reviewer_notes)
select m.id,s.id,x.ext,x.nm,x.dev,x.stage,x.neighborhood,'https://www.yincorp.com.br/pb/campina-grande','needs_validation',75,x.claims,'Catálogo parceiro declara informações oriundas das incorporadoras; requer cruzamento com site oficial e confirmação direta do estoque.'
from public.municipalities m cross join public.data_sources s
cross join (values
('life-jardim-tavares','Life Jardim Tavares Residence','Plano Incorporações','under_construction','Jardim Tavares',jsonb_build_object('area_m2',41.94,'bedrooms',2,'price_from_brl',200000,'status','stock_reported')),
('trend-residence-yincorp','Trend Residence','Plano Incorporações','under_construction','Sandra Cavalcante',jsonb_build_object('area_range_m2','47.07 a 50.14','bedrooms',2,'price_from_brl',274834,'status','stock_reported'))
) x(ext,nm,dev,stage,neighborhood,claims)
where m.ibge_code='2504009' and s.name='Yincorp/Órulo - Catálogo de empreendimentos'
and not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_key=x.ext);