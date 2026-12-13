insert into public.data_sources(name,source_type,base_url,access_method,terms_url,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select
 'Registro de Imóveis do Brasil - Diário Registral (Campina Grande CNS 071548)',
 'official_public_record',
 'https://www.registrodeimoveis.org.br/diario-registral',
 'public_web',
 'https://www.registrodeimoveis.org.br/orientacoes/editais-online',
 'Editais registrais eletrônicos. Filtrar Campina Grande/PB, CNS 071548; priorizar loteamento/desmembramento, registro de incorporação, retificações e editais que mencionem SPE/incorporadora. O HTML público exige JavaScript e o coletor atual só registra snapshot estático; nenhuma publicação registral foi convertida em candidato até o momento. Certidões de matrícula/inteiro teor são serviço separado e podem gerar emolumentos.',
 true,'weekly',0.9,
 '{"municipality":"Campina Grande","state":"PB","cns":"071548","candidate_discovery":true,"discovery_method":"weekly_html_snapshot_and_heading_scan","requires_browser_js":true,"collector_limitation":"static_html_snapshot_only_no_editais_parsed_yet","event_filters":["loteamento","desmembramento","registro de incorporação","retificação administrativa"],"do_not_assume_stock":true,"paid_certificate_requests_disabled":true,"evidence_class":"official_registry_public_notice"}'::jsonb
where not exists(select 1 from public.data_sources where name='Registro de Imóveis do Brasil - Diário Registral (Campina Grande CNS 071548)');