-- Register new high-value official and discovery sources.
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Planta Empreendimentos - Página oficial do NÓZ','developer_official_site','https://noz.plantaevoce.com/','public_web','Página oficial específica do empreendimento NÓZ; fonte primária para plantas, estágio, contato, localização e alegações comerciais.',true,'weekly',95,'{"developer":"Planta Transformações Urbanas","development":"NÓZ"}'::jsonb
where not exists(select 1 from public.data_sources where base_url='https://noz.plantaevoce.com/');
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Kenlo - Catálogo de imóveis novos Campina Grande','real_estate_listing_portal','https://portal.kenlo.com.br/imoveis/novos/campina-grande','public_web','Catálogo de imóveis novos; usar para descoberta e detalhes de anúncio, nunca tratar estoque/preço como confirmação do incorporador.',true,'weekly',55,'{"use":"discovery_only","city":"Campina Grande"}'::jsonb
where not exists(select 1 from public.data_sources where base_url='https://portal.kenlo.com.br/imoveis/novos/campina-grande');

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,proposed_developer_id,reviewer_notes)
select m.id,s.id,'noz-official-product-page','NÓZ','Planta Transformações Urbanas','under_construction','Rua Aluísio Cunha Lima, 535, Catolé, Campina Grande/PB','https://noz.plantaevoce.com/','needs_validation',95,
 jsonb_build_object('official_source',true,'sales_signal','official_active_sales_cta','advertised_from_brl',200000,'area_ranges_m2',jsonb_build_array(jsonb_build_array(25,29),jsonb_build_array(56,60)),'unit_mix','lofts and apartments','construction_stage_claim','under_construction','sales_whatsapp','(83) 99103-2141','sales_email','atendimento@plantaevoce.com','stock_status','not_confirmed','scope_note','Official page proves active marketing and product claims, but not current unit-by-unit availability or dated price list.'),
 d.id,'Estoque e tabela vigente ainda precisam de confirmação.'
from public.data_sources s join public.municipalities m on m.ibge_code='2504009'
join public.developers d on d.identity_key='brand:planta-transformacoes-urbanas'
where s.base_url='https://noz.plantaevoce.com/'
on conflict(source_id,external_key) do update set last_seen_at=now(),raw_claims=public.discovery_candidates.raw_claims||excluded.raw_claims,proposed_developer_id=excluded.proposed_developer_id;

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_address,source_url,review_status,confidence,raw_claims,proposed_developer_id,reviewer_notes)
select m.id,s.id,'kenlo:AP0340-FAJN','Prestige Residence','Construart','Liberdade, Campina Grande/PB','https://portal.kenlo.com.br/imovel/apartamento-campina-grande-1-quarto-41-m/AP0340-FAJN','needs_validation',85,
 jsonb_build_object('listing_reference','AP0340-FAJN','unit_area_m2',40.57,'bedrooms',1,'bathrooms',1,'price_brl',210964.01,'delivery_claim','December 2026','incorporation_registry','R6-70.839 Cartório Ivandro Cunha Lima','developer_claim','Construart Incorporações','availability','not_confirmed','other_source_conflicts','Other broker page reported a different delivery month and claimed three units; reconcile with builder before offer.'),
 d.id,'Anúncio de portal fornece tipologia, preço anunciado e RI; divergência de prazo e estoque sem confirmação direta.'
from public.data_sources s join public.municipalities m on m.ibge_code='2504009'
left join public.developers d on d.identity_key='cnpj:07989796000104'
where s.base_url='https://portal.kenlo.com.br/imoveis/novos/campina-grande'
on conflict(source_id,external_key) do update set last_seen_at=now(),raw_claims=public.discovery_candidates.raw_claims||excluded.raw_claims,proposed_developer_id=coalesce(public.discovery_candidates.proposed_developer_id,excluded.proposed_developer_id);
