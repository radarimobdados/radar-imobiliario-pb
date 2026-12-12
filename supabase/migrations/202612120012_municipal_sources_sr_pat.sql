-- Public municipal research endpoints for Santa Rita and Patos.
insert into public.sources
(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('SANTA_RITA_1DOC_URBANISMO','Santa Rita — Central de Atendimento 1Doc / Certidões e Alvarás','municipal_government','https://santarita.1doc.com.br/verificacao/b.php?pg=o%2Fwp','public_web_portal','to_review',5,'weekly',false,'Portal oficial de atendimento lista categoria Certidões e Alvarás, Licenciamento Ambiental e órgão SEPLAN. A página pública pode ser consultada sem acessar processos privados; não automatizar login, cadastro ou dados pessoais.'),
('SANTA_RITA_SAPL','Santa Rita — SAPL / legislação municipal','municipal_legislation','https://sapl.santarita.pb.leg.br/','public_legislation_portal','to_review',5,'monthly',false,'Sistema oficial da Câmara permite pesquisar normas por tipo, número, ano, assunto, vigência e texto. Usar para localizar leis urbanísticas, parcelamento do solo, alvarás, habite-se e alterações; confirmar vigência e atos do Executivo.')
on conflict (code) do update set
name=excluded.name,category=excluded.category,base_url=excluded.base_url,
access_method=excluded.access_method,permission_status=excluded.permission_status,
reliability_level=excluded.reliability_level,default_frequency=excluded.default_frequency,
is_active=false,notes=excluded.notes,updated_at=now();

insert into public.source_endpoints
(source_id,code,endpoint_url,method,format,is_enabled,access_notes)
select s.id,v.code,v.url,'GET',v.fmt,false,v.notes
from (values
('SANTA_RITA_1DOC_URBANISMO','santa_rita_1doc_central_publica','https://santarita.1doc.com.br/verificacao/b.php?pg=o%2Fwp','html','Somente catálogo público de serviços. Não autenticar, não consultar processos privados e não coletar dados pessoais.'),
('SANTA_RITA_SAPL','santa_rita_sapl_legislacao','https://sapl.santarita.pb.leg.br/','html','Pesquisa de legislação pública. Revisar API/documentação e limites antes de automatizar.'),
('PATOS_SERVICOS','patos_diario_oficial_paginado','https://patos.pb.gov.br/servicos/diario-oficial','html','Listagem pública de Jornais Oficiais, com links a documentos por data. Testar paginação, PDFs e termos antes de automatizar.')
) as v(source_code,code,url,fmt,notes)
join public.sources s on s.code=v.source_code
on conflict (source_id,code) do update set
endpoint_url=excluded.endpoint_url,method=excluded.method,format=excluded.format,
is_enabled=false,access_notes=excluded.access_notes;

insert into public.connector_registry
(code,name,source_id,connector_type,implementation_key,status,configuration)
select v.code,v.name,s.id,'web_public',v.implementation,'planned',v.config::jsonb
from (values
('santa_rita_1doc_public_catalog','Santa Rita 1Doc — catálogo público de serviços','SANTA_RITA_1DOC_URBANISMO','radar_worker.santa_rita_1doc', '{"scope":"public_service_catalog_only","auth":"none","enabled":false}'),
('santa_rita_sapl_public_laws','Santa Rita SAPL — legislação pública','SANTA_RITA_SAPL','radar_worker.santa_rita_sapl', '{"scope":"public_laws_only","auth":"none","enabled":false}'),
('patos_diario_oficial','Patos Diário Oficial — índice de PDFs','PATOS_SERVICOS','radar_worker.patos_diario_oficial', '{"scope":"public_pdf_index_only","auth":"none","enabled":false}')
) as v(code,name,source_code,implementation,config)
join public.sources s on s.code=v.source_code
on conflict (code) do update set
name=excluded.name,source_id=excluded.source_id,connector_type=excluded.connector_type,
implementation_key=excluded.implementation_key,status='planned',configuration=excluded.configuration;
