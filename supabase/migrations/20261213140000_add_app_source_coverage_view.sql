create or replace view public.app_radar_source_coverage
with (security_invoker=true, security_barrier=true) as
select c.id as coverage_id,m.id as municipality_id,m.ibge_code,m.name as municipality_name,
s.id as source_id,s.code as source_code,s.name as source_name,s.category as source_category,
c.coverage_scope,c.coverage_status,c.coverage_notes,c.evidence_url,c.last_checked_at,c.last_success_at,c.configuration,
s.permission_status,s.is_active as source_active
from public.source_municipality_coverage c
join public.municipalities m on m.id=c.municipality_id
join public.sources s on s.id=c.source_id
where m.is_active=true;

insert into public.source_municipality_coverage
(source_id,municipality_id,coverage_scope,coverage_status,coverage_notes,evidence_url,last_checked_at,configuration)
values
('e0ace28d-e798-4bb8-8033-be53a8b2f642','45df6a68-4a4f-4f7d-8ce9-06613bb61d8b','market_index_program','mapped',
'CRECI-PB anunciou expansão do Índice CRECI 360 para Campina Grande em parceria com Sinduscon-PB (11/08/2025). A edição pública mensal consultada em dezembro/2026 ainda apresenta dados de João Pessoa e Cabedelo; não usar esses números como se fossem de Campina Grande.',
'https://creci-pb.gov.br/indice-creci-360o-inovacao-e-profissionalismo-no-mapeamento-do-mercado-imobiliario-paraibano/',now(),jsonb_build_object('public_monthly_metrics_verified',false,'last_reviewed','2026-12-13'))
on conflict do nothing;