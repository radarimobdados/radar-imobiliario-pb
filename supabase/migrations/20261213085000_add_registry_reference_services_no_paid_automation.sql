insert into public.data_sources(name,source_type,base_url,access_method,terms_url,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select '1º Registro de Imóveis de Campina Grande - portal e serviços (CNS 071548)',
'official_public_record','https://www.registrodeimoveis.org.br/primeirocg','manual_reference',
'https://www.registrodeimoveis.org.br/orientacoes/editais-online',
'Portal oficial da serventia. Referência para identificação do cartório e acesso aos serviços de certidão, matrícula online e mapa registral. Não é coletor automático de dados de empreendimentos.',
false,'on_demand',0.95,
'{"municipality":"Campina Grande","state":"PB","cns":"071548","reference_only":true,"paid_certificate_requests_disabled":true,"requires_explicit_approval_for_fees":true}'::jsonb
where not exists(select 1 from public.data_sources where name='1º Registro de Imóveis de Campina Grande - portal e serviços (CNS 071548)');
insert into public.data_sources(name,source_type,base_url,access_method,terms_url,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'RI Digital - certidão de matrícula e pesquisa qualificada',
'official_public_record','https://www.ridigital.org.br/CertidaoDigital/frmPedidosCertidao.aspx?digital=1&from=menu','manual_paid',
'https://www.ridigital.org.br/Auth/frmTermosAcessoUnico.aspx',
'Serviço nacional de certidões e pesquisas registrais por matrícula, endereço ou CPF/CNPJ. Pode gerar emolumentos; não executar pedidos pagos nem monitoramento sem aprovação explícita.',
false,'on_demand',0.98,
'{"municipality":"Campina Grande","state":"PB","reference_only":true,"paid_service":true,"automated_paid_requests":false,"requires_explicit_approval_for_fees":true}'::jsonb
where not exists(select 1 from public.data_sources where name='RI Digital - certidão de matrícula e pesquisa qualificada');