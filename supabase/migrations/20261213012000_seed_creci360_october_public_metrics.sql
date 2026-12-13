-- Registra apenas indicadores públicos agregados do relatório CRECI 360° de outubro/2026.
-- Não são registros de imóveis nem estoque disponível. Geografia agregada é preservada quando o PDF não permite atribuição municipal inequívoca.
with vals(code,municipality_id,value,metadata) as (
 values
 ('CRECI360_DEVELOPERS',null::uuid,179::numeric,'{"geography":"João Pessoa + Cabedelo","period":"2026-10","scope":"companies_in_creci360_database"}'::jsonb),
 ('CRECI360_DEVELOPMENTS',null::uuid,401::numeric,'{"geography":"João Pessoa + Cabedelo","period":"2026-10","scope":"developments_in_creci360_database"}'::jsonb),
 ('CRECI360_TOTAL_UNITS',null::uuid,8982::numeric,'{"geography":"João Pessoa + Cabedelo","period":"2026-10","scope":"units_in_creci360_database_not_available_stock"}'::jsonb),
 ('CRECI360_LAUNCHES',null::uuid,367::numeric,'{"geography":"João Pessoa + Cabedelo","period":"2026-10","scope":"monthly_launches_report_summary","geography_assignment":"aggregate_only_due_report_layout"}'::jsonb),
 ('CRECI360_SALES',null::uuid,346::numeric,'{"geography":"João Pessoa + Cabedelo","period":"2026-10","scope":"monthly_sales_report_summary"}'::jsonb),
 ('CRECI360_SALES',(select id from public.municipalities where ibge_code='2507507'),282::numeric,'{"municipality":"João Pessoa","period":"2026-10","scope":"units_sold_in_month"}'::jsonb),
 ('CRECI360_VGV','31440c3f-143d-4c5a-8be5-3f2bd979cdae'::uuid,199310000::numeric,'{"municipality":"João Pessoa","period":"2026-10","scope":"global_sales_value","currency":"BRL"}'::jsonb),
 ('CRECI360_VGL',null::uuid,310080000::numeric,'{"geography":"João Pessoa + Cabedelo","period":"2026-10","scope":"global_launch_value_monthly","geography_assignment":"aggregate_only_due_report_layout","currency":"BRL"}'::jsonb)
)
insert into public.market_indicator_observations
(indicator_id,municipality_id,observed_date,reference_period,value,source_id,source_url,confidence,metadata)
select mi.id,v.municipality_id,date '2026-12-12','2026-10',v.value,s.id,
'https://creci-pb.gov.br/wp-content/uploads/2026/12/Indice-CRECI-360_outubro_2026.pdf','high',v.metadata
from vals v
join public.market_indicators mi on mi.code=v.code
join public.sources s on s.code='CRECI_PB_INDICE_360'
on conflict (indicator_id,(coalesce(municipality_id,'00000000-0000-0000-0000-000000000000'::uuid)),observed_date,(coalesce(reference_period,'')))
do update set value=excluded.value,source_id=excluded.source_id,source_url=excluded.source_url,
confidence=excluded.confidence,metadata=excluded.metadata,captured_at=now();

update public.sources
set notes=notes || E'\n\nValidação pública em 12/12/2026: edição de outubro/2026 disponível em PDF público. O resumo informa 179 construtoras, 401 empreendimentos, 8.982 unidades, 367 lançamentos e 346 vendas no painel João Pessoa/Cabedelo. Páginas municipais discriminam parte dos indicadores. Relatório completo restrito a corretores; não automatizar acesso autenticado.'
where code='CRECI_PB_INDICE_360';

update public.connector_registry
set status='planned',schedule_cron=null,
configuration=configuration || jsonb_build_object(
'public_only',true,'full_report_access_restricted',true,'automation_enabled',false,
'verified_public_pdf','https://creci-pb.gov.br/wp-content/uploads/2026/12/Indice-CRECI-360_outubro_2026.pdf',
'verified_reference_period','2026-10'
)
where code='creci_pb_indice_360_monthly';
