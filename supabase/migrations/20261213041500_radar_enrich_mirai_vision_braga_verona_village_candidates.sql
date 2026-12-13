-- Add recurring sources and enrich candidate evidence for current Campina Grande new-build inventory.
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select v.name,v.kind,v.url,'public_web',v.notes,v.enabled,'weekly',v.score,'{"city":"Campina Grande"}'::jsonb
from (values
 ('Premiè Imóveis - Mirai Live','broker_listing','https://premieimoveis.com.br/empreendimento/46008/mirai-live','Preço, RI, estágio e ficha de Mirai Live; estoque requer confirmação.',true,80),
 ('Fabrício Pereira - Mirai Live','broker_listing','https://www.fabriciopereira.com/empreendimento/mirai-live-apartamentos-campina-grande-2-quartos-52-a-54-m/25738796-FAJN','Tipologias e detalhes de Mirai Live.',true,85),
 ('Márcio Rodrigo - Vision Residence','broker_listing','https://marciorodrigo.com.br/imoveis/vision-residence/','Ficha comercial de Vision Residence.',true,80),
 ('VITTA Inteligência - Vision Residence','partner_catalog','https://vittainteligencia.com.br/apartamento-com-2-quartos-rhy','Ficha parceira de Vision Residence.',true,80),
 ('Kenlo - Residencial Braga e Farias','real_estate_listing_portal','https://portal.kenlo.com.br/empreendimento/residencial-braga-e-farias-apartamentos-campina-grande-2-a-3-quartos-60-a-65-m/25776029-FAJN','Ficha de tipologias e prazo de Braga e Farias.',true,80),
 ('Fabrício Pereira - Imóveis Braga e Farias','broker_listing','https://www.fabriciopereira.com/imoveis/a-venda/campina-grande/residencial-braga-e-farias','Anúncios individuais de unidades Braga e Farias.',true,80),
 ('Kenlo - Verona Residence','real_estate_listing_portal','https://portal.kenlo.com.br/empreendimento/verona-residence-apartamentos-campina-grande-2-quartos-64-a-67-m/11574121-IACO','Ficha de Verona Residence.',true,80),
 ('Andrade Marinho - Village Sudoeste oficial','developer_official_site','https://andrademarinholmf.com.br/empreendimento/village-sudoeste/','Infraestrutura e estágio oficial do Village Sudoeste.',true,95),
 ('Loft - Residencial La Plata','property_directory','https://loft.com.br/condominio/condominio-residencial-la-plata-bela-vista-campina-grande-pb/T7RG9EZH','Evidência histórica de condomínio construído em 2019; não habilitar coleta recorrente.',false,90),
 ('Loft - Benvenuto Residenziale','property_directory','https://loft.com.br/condominio/benvenuto-residenziale-universitario-campina-grande-pb/R2DY8I08','Evidência histórica de condomínio construído em 2019; não habilitar coleta recorrente.',false,90)
) v(name,kind,url,notes,enabled,score)
where not exists(select 1 from public.data_sources d where d.base_url=v.url);

update public.discovery_candidates c set claimed_address=v.address,claimed_stage=v.stage,confidence=v.confidence,raw_claims=c.raw_claims||v.claims,reviewer_notes=coalesce(c.reviewer_notes,'')||' '||v.note
from (values
 ('Mirai Live','Mirante, Campina Grande/PB','pre_launch',90,'{"registry_number":"R-3-193.449","area_m2":[51.6,53.6],"bedrooms":2,"suites":2,"parking":1,"floors":7,"units_per_floor":8,"total_units":51,"delivery":"2028-10-01","price_claims_brl":[327846,346235],"price_conflict":true,"stock":"not_confirmed"}'::jsonb,'Preços divergentes entre anunciantes; estoque pendente.'),
 ('Vision Residence','Catolé, Campina Grande/PB','under_construction',90,'{"co_developers":["Construtora EVER","CB3"],"price_from_brl":270192,"area_m2":[46,64.58],"bedrooms":[2,3],"towers":3,"floors_per_tower":7,"delivery_phases":[2027,2029],"stock":"not_confirmed"}'::jsonb,'Falta RI, endereço completo, tabela vigente e estoque por unidade.'),
 ('Residencial Braga e Farias','Rua Abel Costa, Universitário, Campina Grande/PB','under_construction',88,'{"area_m2":[60,65],"bedrooms":[2,3],"suites":1,"bathrooms":2,"parking":1,"total_units":20,"floors":4,"price_specific_unit_brl":235000,"specific_listing":"AP0390-FAJN","delivery_estimate":"2026-11","availability":"last_units_advertised_not_confirmed"}'::jsonb,'Prazo anunciado já passou; confirmar habite-se, estoque e preço atual.'),
 ('Verona Residence','Rua Antenor Navarro, Palmeira, Campina Grande/PB','completed',80,'{"area_m2":[64,66.65],"bedrooms":2,"suites":1,"bathrooms":2,"parking":1,"floors":3,"stock":"not_confirmed"}'::jsonb,'Pronto para morar; confirmar unidades novas remanescentes do incorporador.'),
 ('Village Sudoeste','BR-138, Alça Sudoeste, Campina Grande/PB','completed',85,'{"official_developer":"Andrade Marinho LMF","land_area_ha":20,"infrastructure_progress":{"paving":99,"common_areas":100,"sewage_station":100},"stock":"not_confirmed","project_kind":"condominium_or_lot_requires_classification"}'::jsonb,'Confirmar se há unidades novas do incorporador ou apenas revendas.')
) v(name,address,stage,confidence,claims,note)
where c.candidate_name=v.name
and c.source_id=(select id from public.data_sources where base_url='https://portal.kenlo.com.br/imoveis/novos/campina-grande');

update public.discovery_candidates c set review_status='rejected',confidence=95,
 reviewer_notes=coalesce(c.reviewer_notes,'')||' Excluído do escopo: fontes independentes indicam condomínio construído em 2019 e não demonstram estoque primário novo disponível.',
 raw_claims=c.raw_claims||'{"scope_rejection_reason":"built_in_2019_no_primary_unsold_inventory_evidence"}'::jsonb
where c.candidate_name in ('Benvenuto Residenziale','Residencial La Plata');
