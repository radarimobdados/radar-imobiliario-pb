update public.data_sources set base_url='https://gruporochacavalcante.com.br/index',configuration=configuration||'{"portfolio_url":"https://gruporochacavalcante.com.br/empreendimentos"}'::jsonb
where name='Grupo Rocha Cavalcante - Site oficial';

update public.discovery_candidates set candidate_name='Sierra Eco Resort',claimed_stage='under_construction',source_url='https://gruporochacavalcante.com.br/index',
raw_claims=jsonb_build_object('official_status','Em Obras','property_type','horizontal_residential_condominium_lots','lot_area_min_m2',350,'coordinates',jsonb_build_object('lat',-7.2018054353,'lon',-35.8742138884),'amenities',jsonb_build_array('3 praças','espaço gourmet','academia','salão de jogos','espaço kids','salão de festas','campo de futebol','capela','cinema','2 raias semiolímpicas aquecidas'),'sales_stock','not_reported','source_detail_url','https://gruporochacavalcante.com.br/sierraecoresort')
where external_key='sierra-eco-resort-official' and source_id=(select id from public.data_sources where name='Grupo Rocha Cavalcante - Site oficial');

update public.discovery_candidates set candidate_name='Jardins da Serra Residence Club',claimed_stage='under_construction',source_url='https://gruporochacavalcante.com.br/index',
raw_claims=jsonb_build_object('official_status','Em Obras','property_type','horizontal_residential_condominium_lots','lot_area_min_m2',125,'coordinates',jsonb_build_object('lat',-7.2293797730,'lon',-35.9421462847),'amenities',jsonb_build_array('academia','mercado','praças de jogos','praças lineares','praças jardins','redários','parques','pet garden','espaços crossfit','quadras poliesportivas','campo de futebol','beach tennis','quadra de vôlei','pista de cooper','pomares','hortas','cactários','espaços zen','capela','salão de festas','salão de jogos','espaço kids','piscina adulto','piscina infantil','espaço gourmet','business space','cinema'),'sales_stock','not_reported','source_detail_url','https://gruporochacavalcante.com.br/jardinsdaserra')
where external_key='jardins-da-serra' and source_id=(select id from public.data_sources where name='Grupo Rocha Cavalcante - Site oficial');

update public.discovery_candidates set candidate_name='Campina Residence',claimed_stage='unknown',source_url='https://gruporochacavalcante.com.br/index',
raw_claims=jsonb_build_object('official_portfolio',true,'property_type','apartment','area_m2',56.31,'bedrooms',2,'sales_stock','not_reported','source_detail_url','https://gruporochacavalcante.com.br/index')
where external_key='campina-residence-club-original' and source_id=(select id from public.data_sources where name='Grupo Rocha Cavalcante - Site oficial');

update public.source_records sr set source_url='https://gruporochacavalcante.com.br/index',
payload=jsonb_build_object('candidate_name',c.candidate_name,'proposed_developer',c.proposed_developer,'claimed_stage',c.claimed_stage,'claimed_address',c.claimed_address,'review_status',c.review_status,'confidence',c.confidence,'raw_claims',c.raw_claims),
payload_hash=md5(jsonb_build_object('candidate_name',c.candidate_name,'claimed_stage',c.claimed_stage,'raw_claims',c.raw_claims)::text),last_seen_at=now(),last_changed_at=now()
from public.discovery_candidates c
where sr.candidate_id=c.id and c.source_id=(select id from public.data_sources where name='Grupo Rocha Cavalcante - Site oficial');

insert into public.evidence_records(source_id,candidate_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select c.source_id,c.id,v.field_name,v.field_value,'https://gruporochacavalcante.com.br/index',90,now(),true
from public.discovery_candidates c cross join lateral (values
('official_stage',to_jsonb(c.claimed_stage)),
('candidate_claims',c.raw_claims)
) v(field_name,field_value)
where c.source_id=(select id from public.data_sources where name='Grupo Rocha Cavalcante - Site oficial')
and c.external_key in ('sierra-eco-resort-official','jardins-da-serra','campina-residence-club-original')
and not exists(select 1 from public.evidence_records e where e.candidate_id=c.id and e.field_name=v.field_name and e.source_id=c.source_id and e.observed_at::date=current_date);