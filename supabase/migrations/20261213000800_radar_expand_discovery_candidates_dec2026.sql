with
mun as (select id from public.municipalities where ibge_code='2504009'),
src_f as (
 insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
 select 'Fabrício Pereira - Catálogo de lançamentos', 'broker_listing_catalog','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','public_web','Fonte comercial secundária para descoberta de empreendimentos e alegações de preço/estágio; exige confirmação direta com incorporadora.',true,'weekly',45,'{"city":"Campina Grande","use":"discovery_only"}'::jsonb
 where not exists(select 1 from public.data_sources where name='Fabrício Pereira - Catálogo de lançamentos')
 returning id
),
src_a as (
 insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
 select 'Apto.vc - Empreendimentos em construção Campina Grande','real_estate_listing_portal','https://apto.vc/br/pb/campina-grande?status=em-construcao','public_web','Portal de listagem usado apenas para descoberta; disponibilidade e preços sob consulta não equivalem a estoque confirmado.',true,'weekly',45,'{"city":"Campina Grande","use":"discovery_only"}'::jsonb
 where not exists(select 1 from public.data_sources where name='Apto.vc - Empreendimentos em construção Campina Grande')
 returning id
),
sources as (
 select id,'fabricio'::text k from src_f union all
 select id,'apto'::text k from src_a union all
 select id,'fabricio'::text k from public.data_sources where name='Fabrício Pereira - Catálogo de lançamentos'
 union all select id,'apto'::text k from public.data_sources where name='Apto.vc - Empreendimentos em construção Campina Grande'
),
leads as (
 select 'fabricio' k,'trend-residence' ext,'Trend Residence' nm,'Lançamento / em construção' stage,'Catolé' addr,'https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios' url,jsonb_build_object('neighborhood','Catolé','claimed_starting_price_brl',265411.75,'claimed_delivery','dez/2026','status','discovery_only') claims
 union all select 'fabricio','neo-partner-flats','Neo Partner Flats','Lançamento / em construção','Mirante','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios',jsonb_build_object('neighborhood','Mirante','claimed_starting_price_brl',160860,'claimed_delivery','jun/2028','status','discovery_only')
 union all select 'fabricio','village-sudoeste','Village Sudoeste','Pronto para morar','Portal Sudoeste','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios',jsonb_build_object('neighborhood','Portal Sudoeste','claimed_stage','ready','status','stock_unconfirmed')
 union all select 'fabricio','sierra-eco-resort','Sierra Eco Resort','Pronto para morar','Jardim Tavares','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios',jsonb_build_object('neighborhood','Jardim Tavares','claimed_stage','ready','status','stock_unconfirmed')
 union all select 'fabricio','skyville-residence','Skyville Residence','Pronto para morar','Itararé','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios',jsonb_build_object('neighborhood','Itararé','claimed_property_type','terrenos','claimed_starting_price_brl',175000,'status','discovery_only')
 union all select 'fabricio','space-residence','Space Residence','Pronto para morar','Catolé','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios',jsonb_build_object('neighborhood','Catolé','claimed_area_m2','até 54','claimed_bedrooms',2,'status','stock_unconfirmed')
 union all select 'fabricio','complexo-heron-marinho','Complexo Heron Marinho','Pronto para morar','Mirante','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios',jsonb_build_object('neighborhood','Mirante','claimed_starting_price_brl',610034,'status','discovery_only')
 union all select 'apto','uni-501','Uni 501','Em construção','Jardim Tavares','https://apto.vc/br/pb/campina-grande?status=em-construcao',jsonb_build_object('neighborhood','Jardim Tavares','claimed_area_m2','69 a 111','claimed_bedrooms','2 e 3','claimed_suites','2 e 3','claimed_parking','1 e 2','price','sob consulta','status','discovery_only')
 union all select 'apto','gerson-reis-residencial','Gerson Reis Residencial','Em construção','Prata','https://apto.vc/br/pb/campina-grande?status=em-construcao',jsonb_build_object('neighborhood','Prata','claimed_area_m2','63 a 100','claimed_bedrooms','2 e 3','claimed_suites','2 e 3','claimed_parking','1 e 2','price','sob consulta','status','discovery_only')
 union all select 'apto','mandriani-home-business','Mandriani – Home & Business','Em construção','José Pinheiro','https://apto.vc/br/pb/campina-grande?status=em-construcao',jsonb_build_object('neighborhood','José Pinheiro','claimed_area_m2','47 a 220','claimed_bedrooms','1 a 4','claimed_suites','1 a 4','claimed_parking','1 a 3','price','sob consulta','status','discovery_only')
)
insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims)
select mun.id,s.id,leads.ext,leads.nm,leads.stage,leads.addr,leads.url,'needs_validation',35,leads.claims
from leads join sources s on s.k=leads.k cross join mun
where not exists(select 1 from public.discovery_candidates d where d.source_id=s.id and d.external_key=leads.ext);
