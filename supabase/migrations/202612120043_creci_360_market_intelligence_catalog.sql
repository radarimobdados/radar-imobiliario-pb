insert into public.sources (code,name,category,base_url,access_method,terms_url,permission_status,reliability_level,default_frequency,is_active,notes)
values ('CRECI_PB_INDICE_360','CRECI-PB — Índice CRECI 360° (relatórios mensais)','market_index','https://creci-pb.gov.br/indicecreci360/','official_monthly_reports','https://creci-pb.gov.br/indicecreci360/','to_review',4,'monthly',false,'Relatórios públicos com estatísticas mensais de lançamentos, vendas, estoque, tipologia, bairros e valores para João Pessoa e Cabedelo. Revisar termos, metodologia e permissões antes de ativar coleta automatizada.')
on conflict(code) do update set name=excluded.name,category=excluded.category,base_url=excluded.base_url,access_method=excluded.access_method,terms_url=excluded.terms_url,permission_status='to_review',reliability_level=4,default_frequency='monthly',is_active=false,notes=excluded.notes,updated_at=now();
insert into public.market_indicators (code,name,category,unit,provider,frequency,description,source_id,is_active)
select v.code,v.name,v.category,v.unit,'CRECI-PB — Índice CRECI 360°','monthly',v.description,s.id,false
from public.sources s cross join (values
('CRECI360_DEVELOPERS','Construtoras monitoradas — CRECI 360','other','count','Contagem da base estatística do relatório; não equivale ao total de empresas ativas.'),
('CRECI360_DEVELOPMENTS','Empreendimentos monitorados — CRECI 360','supply','count','Quantidade de empreendimentos presentes na base estatística.'),
('CRECI360_TOTAL_UNITS','Unidades imobiliárias monitoradas — CRECI 360','supply','count','Total de unidades da base; distinguir do estoque disponível à venda.'),
('CRECI360_LAUNCHES','Unidades lançadas no período — CRECI 360','supply','count','Unidades lançadas na referência mensal.'),
('CRECI360_SALES','Unidades comercializadas no período — CRECI 360','demand','count','Unidades vendidas na referência mensal.'),
('CRECI360_VGL','Valor Global de Lançamentos — CRECI 360','transactions','BRL','Valor dos lançamentos no período conforme metodologia da fonte.'),
('CRECI360_VGV','Valor Global de Vendas — CRECI 360','transactions','BRL','Valor das vendas no período conforme metodologia da fonte.'),
('CRECI360_VSO','Velocidade de Vendas sobre Oferta — CRECI 360','demand','percent','VSO publicado; preservar denominador e metodologia em metadata.'),
('CRECI360_AVERAGE_PRICE_M2','Preço médio por metro quadrado — CRECI 360','transactions','BRL_per_m2','Preço médio conforme recorte e metodologia publicados.'),
('CRECI360_AVERAGE_AREA','Área média das unidades — CRECI 360','other','m2','Área média conforme recorte do relatório.')
) v(code,name,category,unit,description)
where s.code='CRECI_PB_INDICE_360'
on conflict(code) do update set name=excluded.name,category=excluded.category,unit=excluded.unit,provider=excluded.provider,frequency=excluded.frequency,description=excluded.description,source_id=excluded.source_id,is_active=false,updated_at=now();
insert into public.connector_registry (code,name,source_id,connector_type,implementation_key,status,auth_method,schedule_cron,configuration)
select 'creci_pb_indice_360_monthly','CRECI-PB — coletor de relatórios mensais CRECI 360',s.id,'web_public','creci_pb_indice_360_monthly','planned','public_report_review_required','0 8 5 * *',
jsonb_build_object('landing_page','https://creci-pb.gov.br/indicecreci360/','formats',jsonb_build_array('pdf','html'),'expected_geographies',jsonb_build_array('João Pessoa'),'cabedelo_context_only',true,'requires_terms_review',true,'requires_human_validation',true,'metric_codes',jsonb_build_array('CRECI360_DEVELOPERS','CRECI360_DEVELOPMENTS','CRECI360_TOTAL_UNITS','CRECI360_LAUNCHES','CRECI360_SALES','CRECI360_VGL','CRECI360_VGV','CRECI360_VSO','CRECI360_AVERAGE_PRICE_M2','CRECI360_AVERAGE_AREA'))
from public.sources s where s.code='CRECI_PB_INDICE_360'
on conflict(code) do update set name=excluded.name,source_id=excluded.source_id,connector_type=excluded.connector_type,implementation_key=excluded.implementation_key,status='planned',auth_method=excluded.auth_method,schedule_cron=excluded.schedule_cron,configuration=excluded.configuration,updated_at=now();
insert into public.source_municipality_coverage(source_id,municipality_id,coverage_scope,coverage_status,coverage_notes,evidence_url,configuration)
select s.id,m.id,'monthly_market_statistics','mapped','CRECI 360 publica recortes de João Pessoa e Cabedelo. Cabedelo fica apenas como contexto regional e não deve ser atribuído a outro município.','https://creci-pb.gov.br/indicecreci360/',jsonb_build_object('report_city','João Pessoa','regional_context_city','Cabedelo','data_level','monthly_aggregate','access_tested',false)
from public.sources s cross join public.municipalities m where s.code='CRECI_PB_INDICE_360' and m.name='João Pessoa'
on conflict do nothing;