insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Andrade Marinho LMF - Site oficial','developer_official_site','https://andrademarinholmf.com.br/a-construtora','public_web','Fonte primária de portfólio, estágio declarado, certificações e contatos. Projetos entram como candidatos até comprovar estoque de unidades novas para venda.',true,'weekly',90,'{"developer":"Andrade Marinho LMF","city":"Campina Grande"}'::jsonb
where not exists(select 1 from public.data_sources where name='Andrade Marinho LMF - Site oficial');

insert into public.developers(legal_name,trade_name,identity_key,website_url,sales_phone,sales_whatsapp,notes)
select 'Andrade Marinho LMF (marca comercial)','Andrade Marinho LMF','brand:andrade-marinho-lmf','https://andrademarinholmf.com.br/','(83) 98828-1125','(83) 98828-1125',
'Marca comercial de grupo com múltiplas SPEs por empreendimento; CNPJ e razão social devem ser vinculados individualmente a cada projeto antes da confirmação legal.'
where not exists(select 1 from public.developers where identity_key='brand:andrade-marinho-lmf');

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,source_url,review_status,confidence,raw_claims,reviewer_notes)
select m.id,s.id,x.ext,x.nm,'Andrade Marinho LMF',x.stage,'https://andrademarinholmf.com.br/a-construtora','needs_validation',90,
jsonb_build_object('official_portfolio_status',x.stage,'source_type','developer_official_site','property_type','residential_or_mixed_use_to_confirm','sales_stock','not_confirmed'),
'Portfólio publicado pela própria construtora; estágio é declaração institucional, não confirma estoque atual de unidades para venda.'
from public.municipalities m cross join public.data_sources s
cross join (values
('acquaville-class-residence','Acquaville Class Residence','under_construction'),
('nacoesville-residence','Naçõesville Residence','under_construction'),
('skyville-residence-official','Skyville Residence','completed'),
('heron-marinho-business-living','Heron Marinho Business & Living','completed'),
('primeville-residence','Primeville Residence','completed'),
('ecoville-residence','Ecoville Residence','completed'),
('austro-franca-premium-residence','Austro França Premium Residence','completed'),
('village-sudoeste-official','Village Sudoeste','completed'),
('portal-de-campina','Portal de Campina','completed'),
('vivant-residence','Vivant','completed'),
('bento-bairro-conectado','Bento Bairro Conectado','pre_launch'),
('portal-dos-bosques','Portal dos Bosques','pre_launch'),
('atmosphera-eco-residence','Atmosphera Eco Residence','pre_launch'),
('atmosphera-green-residence','Atmosphera Green Residence','pre_launch'),
('serraville-residence','SerraVille Residence','pre_launch'),
('portal-sudoeste-official','Portal Sudoeste','pre_launch'),
('portal-serrano','Portal Serrano','pre_launch'),
('parkville-residence','Parkville Residence','pre_launch'),
('monteville-residence','MonteVille Residence','pre_launch'),
('privilege-residence','Privilége Residence','unknown')
) x(ext,nm,stage)
where m.ibge_code='2504009' and s.name='Andrade Marinho LMF - Site oficial'
and not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_key=x.ext);

insert into public.source_records(source_id,external_id,entity_type,source_url,payload,payload_hash)
select s.id,'candidate:'||c.external_key,'development_candidate',c.source_url,
jsonb_build_object('candidate_name',c.candidate_name,'claimed_stage',c.claimed_stage,'raw_claims',c.raw_claims,'source_type','developer_official_site'),
md5(c.candidate_name||'|'||coalesce(c.claimed_stage,'unknown')||'|andrade-marinho-official')
from public.discovery_candidates c join public.data_sources s on s.id=c.source_id
where s.name='Andrade Marinho LMF - Site oficial'
and not exists(select 1 from public.source_records sr where sr.source_id=s.id and sr.external_id='candidate:'||c.external_key);