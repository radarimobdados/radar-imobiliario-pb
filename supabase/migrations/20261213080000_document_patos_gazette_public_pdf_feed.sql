update public.connector_registry
set configuration = configuration || jsonb_build_object(
  'verified_public_index_url', 'https://patos.pb.gov.br/servicos/portal_da_transparencia/publicacoes/p16_sectionid/390',
  'verified_sample_pdf_url', 'https://patos.pb.gov.br/images/arquivos/documentos/1793359162.pdf',
  'verified_at', '2026-12-13',
  'technical_status', 'public_daily_pdf_index_confirmed_parser_pilot_pending',
  'automation_enabled', false,
  'enabled', false,
  'next_gate', 'Testar extração de PDF em amostra representativa, validar paginação/links históricos, termos de uso e persistência idempotente antes de ativar coleta.'
), updated_at = now()
where code = 'patos_diario_oficial';
