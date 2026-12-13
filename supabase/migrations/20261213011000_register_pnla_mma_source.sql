-- Registra o Portal Nacional de Licenciamento Ambiental como fonte candidata.
-- Mantém desativado até validar cobertura PB e interface de dados automatizável.
insert into public.sources
(code,name,category,base_url,access_method,terms_url,permission_status,reliability_level,default_frequency,is_active,notes)
values
('PNLA_MMA_LICENCIAMENTO','MMA — Portal Nacional de Licenciamento Ambiental (PNLA)','national_environmental','https://pnla.mma.gov.br/','public_web_portal','https://pnla.mma.gov.br/','to_review',4,'weekly',false,
'Fonte nacional oficial para consulta pública de empreendimentos licenciados ou em licenciamento. O serviço federal informa consulta sem cadastro a dados básicos, tipo de licença, órgão responsável e situação. O PNLA informa integração com sistemas de 26 unidades da Federação, mas a cobertura efetiva da Paraíba ainda precisa ser testada. A interface de pesquisa é uma aplicação Vaadin/JavaScript em https://pnla2.mma.gov.br/pnla/pesquisa-licenciamentos/; não foi identificado endpoint público documentado nem confirmada consulta automatizada. Usar apenas como pista de descoberta ambiental, nunca como prova isolada de empreendimento residencial/comercial novo ou estoque à venda.')
on conflict (code) do update set
 name=excluded.name, category=excluded.category, base_url=excluded.base_url, access_method=excluded.access_method,
 terms_url=excluded.terms_url, permission_status='to_review', reliability_level=excluded.reliability_level,
 default_frequency='weekly', is_active=false, notes=excluded.notes;

insert into public.source_endpoints(source_id,code,endpoint_url,method,format,schedule_cron,is_enabled,access_notes)
select id,'pesquisa_licenciamentos','https://pnla2.mma.gov.br/pnla/pesquisa-licenciamentos/','GET','html',null,false,
'Serviço oficial de consulta pública sem cadastro, porém interface é Vaadin/JavaScript. Cobertura de Paraíba e endpoint de dados/API não verificados. Não automatizar até identificar integração pública documentada e validar os registros retornados para PB.'
from public.sources where code='PNLA_MMA_LICENCIAMENTO'
on conflict do nothing;

insert into public.connector_registry
(code,name,source_id,connector_type,implementation_key,status,auth_method,secret_reference,schedule_cron,configuration)
select 'PNLA_MMA_DISCOVERY','PNLA MMA — descoberta de processos de licenciamento',id,'web_public','radar_worker.source_discovery.pnla_mma','planned','none',null,null,
'{"enabled":false,"read_only":true,"scope_municipalities":["2507507","2504009","2513703","2510808","2501807"],"requires_pb_coverage_test":true,"requires_documented_public_data_endpoint":true,"candidate_only":true}'
from public.sources where code='PNLA_MMA_LICENCIAMENTO'
on conflict (code) do update set status='planned',schedule_cron=null,configuration=excluded.configuration;
