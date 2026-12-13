-- Seed verified September 2026 CRECI-PB market indicators.
-- Values are published in the CRECI 360 report; aggregated JP+Cabedelo values
-- are intentionally stored without municipality_id and explicitly scoped in metadata.
update public.sources
set permission_status='public_allowed', is_active=true,
    notes=coalesce(notes,'') || E'\nRelatórios mensais públicos. Dados históricos de setembro/2026 carregados com validação manual; coleta automática do PDF ainda não validada.'
where id='e0ace28d-e798-4bb8-8033-be53a8b2f642';

update public.market_indicators
set is_active=true
where code in ('CRECI360_LAUNCHES','CRECI360_VGL','CRECI360_SALES','CRECI360_VGV','CRECI360_DEVELOPMENTS','CRECI360_TOTAL_UNITS');

insert into public.market_indicator_observations
(indicator_id,municipality_id,observed_date,reference_period,value,source_id,source_url,confidence,metadata)
values
('f96c5d0b-c998-43f9-a1cf-58ed5a4a0386','31440c3f-143d-4c5a-8be5-3f2bd979cdae','2026-11-25','2026-09',316,'e0ace28d-e798-4bb8-8033-be53a8b2f642','https://creci-pb.gov.br/lancamentos-imobiliarios-em-joao-pessoa-batem-recorde-do-ano-em-setembro-aponta-indice-creci-360/','official',jsonb_build_object('scope','João Pessoa','metric_definition','unidades novas lançadas no mês','report_release_date','2026-11-25','source_document','Índice CRECI 360 setembro/2026','capture_method','manual_verified','note','Dado publicado pela fonte; não identifica individualmente cada empreendimento.')),
('bf225c35-aaf9-406f-a99e-f5b0cdfaeff4','31440c3f-143d-4c5a-8be5-3f2bd979cdae','2026-11-25','2026-09',231130000,'e0ace28d-e798-4bb8-8033-be53a8b2f642','https://creci-pb.gov.br/lancamentos-imobiliarios-em-joao-pessoa-batem-recorde-do-ano-em-setembro-aponta-indice-creci-360/','official',jsonb_build_object('scope','João Pessoa','metric_definition','VGL em BRL','report_release_date','2026-11-25','source_document','Índice CRECI 360 setembro/2026','capture_method','manual_verified')),
('03c17c2d-9679-419c-a019-1c4d22e28577','31440c3f-143d-4c5a-8be5-3f2bd979cdae','2026-11-25','2026-09',300,'e0ace28d-e798-4bb8-8033-be53a8b2f642','https://creci-pb.gov.br/lancamentos-imobiliarios-em-joao-pessoa-batem-recorde-do-ano-em-setembro-aponta-indice-creci-360/','official',jsonb_build_object('scope','João Pessoa','metric_definition','unidades comercializadas no mês','report_release_date','2026-11-25','source_document','Índice CRECI 360 setembro/2026','capture_method','manual_verified')),
('f5fc4f1f-a8a9-4762-85b7-d5515b9f88ef','31440c3f-143d-4c5a-8be5-3f2bd979cdae','2026-11-25','2026-09',242460000,'e0ace28d-e798-4bb8-8033-be53a8b2f642','https://creci-pb.gov.br/lancamentos-imobiliarios-em-joao-pessoa-batem-recorde-do-ano-em-setembro-aponta-indice-creci-360/','official',jsonb_build_object('scope','João Pessoa','metric_definition','VGV em BRL','report_release_date','2026-11-25','source_document','Índice CRECI 360 setembro/2026','capture_method','manual_verified')),
('69b34b15-9cc2-4344-ace8-57f278d4e499',null,'2026-11-25','2026-09',385,'e0ace28d-e798-4bb8-8033-be53a8b2f642','https://creci-pb.gov.br/wp-content/uploads/2026/11/Indice-CRECI-360_setembro_2026.pdf','official',jsonb_build_object('scope','João Pessoa + Cabedelo','metric_definition','empreendimentos na base CRECI 360','report_release_date','2026-11-25','capture_method','manual_verified','note','Agregado inclui Cabedelo, fora das cinco cidades do Radar; não é estoque à venda.')),
('7a6c03c8-8ce6-4b95-ab54-482260409cd6',null,'2026-11-25','2026-09',8277,'e0ace28d-e798-4bb8-8033-be53a8b2f642','https://creci-pb.gov.br/wp-content/uploads/2026/11/Indice-CRECI-360_setembro_2026.pdf','official',jsonb_build_object('scope','João Pessoa + Cabedelo','metric_definition','unidades imobiliárias na base CRECI 360','report_release_date','2026-11-25','capture_method','manual_verified','note','Agregado inclui Cabedelo, fora das cinco cidades do Radar; não representa disponibilidade atual.'))
on conflict (indicator_id,(coalesce(municipality_id,'00000000-0000-0000-0000-000000000000'::uuid)),observed_date,(coalesce(reference_period,'')))
do update set value=excluded.value,source_id=excluded.source_id,source_url=excluded.source_url,confidence=excluded.confidence,metadata=excluded.metadata;
