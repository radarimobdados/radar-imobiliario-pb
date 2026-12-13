-- Register the official Paraíba Digital Empresas establishment licensing lookup.
-- It is an on-demand enrichment source only; no automated access is enabled.
insert into public.sources
(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('PB_REDESIM_LICENCIAMENTO_CNPJ','Paraíba Digital Empresas — consulta de licenciamento por estabelecimento (CNPJ)','government_registry','https://www.redesim.pb.gov.br/','public_web_form','to_review',4,'on_demand',false,
 'Fonte oficial estadual. A página pública apresenta consulta de licenciamento por estabelecimento via CNPJ. Registrar como enriquecimento sob demanda de empresas já identificadas; não usar como descoberta autônoma nem automatizar até validar endpoint, termos e limites.')
on conflict (code) do update set
 name=excluded.name, category=excluded.category, base_url=excluded.base_url,
 access_method=excluded.access_method, permission_status=excluded.permission_status,
 reliability_level=excluded.reliability_level, default_frequency=excluded.default_frequency,
 is_active=false, notes=excluded.notes, updated_at=now();

insert into public.source_endpoints
(source_id,code,endpoint_url,method,format,is_enabled,access_notes)
select id,'consulta_licenciamento_estabelecimento','https://www.redesim.pb.gov.br/','GET','html',false,
 'Interface pública identificada. Campo CNPJ e botão Consultar visíveis. Endpoint de backend ainda não validado; uso manual/on-demand apenas. Não automatizar até teste técnico e revisão de permissões.'
from public.sources where code='PB_REDESIM_LICENCIAMENTO_CNPJ'
on conflict (source_id,code) do update set
 endpoint_url=excluded.endpoint_url,method=excluded.method,format=excluded.format,
 is_enabled=false,access_notes=excluded.access_notes;
