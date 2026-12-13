create table if not exists public.source_municipality_coverage (
 id uuid primary key default gen_random_uuid(),
 source_id uuid not null references public.sources(id) on delete cascade,
 municipality_id uuid not null references public.municipalities(id) on delete cascade,
 coverage_scope text not null,
 coverage_status text not null default 'not_assessed' check (coverage_status in ('not_assessed','mapped','accessible','partial','blocked','no_data','not_applicable','retired')),
 coverage_notes text,evidence_url text,last_checked_at timestamptz,last_success_at timestamptz,
 configuration jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(),updated_at timestamptz not null default now(),
 constraint source_municipality_scope_unique unique(source_id,municipality_id,coverage_scope),
 constraint source_municipality_configuration_object check (jsonb_typeof(configuration) = 'object')
);
create index if not exists source_municipality_coverage_city_idx on public.source_municipality_coverage(municipality_id,coverage_status);
create index if not exists source_municipality_coverage_source_idx on public.source_municipality_coverage(source_id,coverage_status);
alter table public.source_municipality_coverage enable row level security;
create policy source_municipality_coverage_staff_read on public.source_municipality_coverage for select to authenticated using ((select public.is_staff()));
create policy source_municipality_coverage_admin_manage on public.source_municipality_coverage for all to authenticated using ((select public.is_admin())) with check ((select public.is_admin()));
grant select,insert,update,delete on public.source_municipality_coverage to authenticated;
create trigger source_municipality_coverage_touch_updated_at before update on public.source_municipality_coverage for each row execute function public.touch_updated_at();

insert into public.source_municipality_coverage(source_id,municipality_id,coverage_scope,coverage_status,coverage_notes,evidence_url)
select s.id,m.id,x.scope,x.status,x.notes,x.evidence_url
from (values
 ('RFB_CNPJ_PUBLICO','2507507','national_company_registry','mapped','Base nacional aberta; filtro por município e CNAE. Cadastro empresarial é pista, não prova de empreendimento.','https://dadosabertos.rfb.gov.br/CNPJ/'),
 ('RFB_CNPJ_PUBLICO','2504009','national_company_registry','mapped','Base nacional aberta; filtro por município e CNAE. Cadastro empresarial é pista, não prova de empreendimento.','https://dadosabertos.rfb.gov.br/CNPJ/'),
 ('RFB_CNPJ_PUBLICO','2513703','national_company_registry','mapped','Base nacional aberta; filtro por município e CNAE. Cadastro empresarial é pista, não prova de empreendimento.','https://dadosabertos.rfb.gov.br/CNPJ/'),
 ('RFB_CNPJ_PUBLICO','2501807','national_company_registry','mapped','Base nacional aberta; filtro por município e CNAE. Cadastro empresarial é pista, não prova de empreendimento.','https://dadosabertos.rfb.gov.br/CNPJ/'),
 ('RFB_CNPJ_PUBLICO','2510808','national_company_registry','mapped','Base nacional aberta; filtro por município e CNAE. Cadastro empresarial é pista, não prova de empreendimento.','https://dadosabertos.rfb.gov.br/CNPJ/'),
 ('JP_APROVA_DIGITAL','2507507','municipal_urban_licensing','mapped','Portal municipal identificado; automação depende de rota pública e permissão.','https://joaopessoa-app.aprova.com.br/'),
 ('CG_1DOC_HABITESE','2504009','municipal_habite_se','mapped','Serviço municipal identificado; não automatizar processos privados.','https://campinagrande.1doc.com.br/'),
 ('SANTA_RITA_1DOC_URBANISMO','2513703','municipal_urban_licensing','mapped','Central de atendimento identificada; confirmar acesso público a cada documento.','https://santarita.1doc.com.br/verificacao/b.php?pg=o%2Fwp'),
 ('BAYEUX_HABITESE','2501807','municipal_habite_se','mapped','Portal municipal e atos de Habite-se identificados; rota de coleta ainda não validada.','https://transparencia.bayeux.pb.gov.br/'),
 ('BAYEUX_LIC_AMBIENTAL','2501807','municipal_environmental_licensing','mapped','Página municipal de licenciamento identificada; licença não comprova oferta imobiliária.','https://bayeux.pb.gov.br/licenciamento-ambiental/'),
 ('PATOS_DIARIO_OFICIAL','2510808','municipal_official_publications','mapped','Diário Oficial municipal identificado; mapear formato e pesquisa de atos.','https://patos.pb.gov.br/servicos/diario-oficial'),
 ('PATOS_SERVICOS','2510808','municipal_services','mapped','Portal de serviços identificado; mapear alvarás e Habite-se públicos.','https://patos.pb.gov.br/servicos/'),
 ('SUDEMA_LICENCAS','2507507','state_environmental_licensing','mapped','Fonte estadual; consultar licenças e documentos que incidam sobre João Pessoa.','https://sudema.pb.gov.br/informacoes-ao-cidadao-1'),
 ('SUDEMA_LICENCAS','2504009','state_environmental_licensing','mapped','Fonte estadual; consultar licenças e documentos que incidam sobre Campina Grande.','https://sudema.pb.gov.br/informacoes-ao-cidadao-1'),
 ('SUDEMA_LICENCAS','2513703','state_environmental_licensing','mapped','Fonte estadual; consultar licenças e documentos que incidam sobre Santa Rita.','https://sudema.pb.gov.br/informacoes-ao-cidadao-1'),
 ('SUDEMA_LICENCAS','2501807','state_environmental_licensing','mapped','Fonte estadual; consultar licenças e documentos que incidam sobre Bayeux.','https://sudema.pb.gov.br/informacoes-ao-cidadao-1'),
 ('SUDEMA_LICENCAS','2510808','state_environmental_licensing','mapped','Fonte estadual; consultar licenças e documentos que incidam sobre Patos.','https://sudema.pb.gov.br/informacoes-ao-cidadao-1'),
 ('BIOCASA_JP_WEB','2507507','commercial_launch_discovery','mapped','Fonte comercial de descoberta para João Pessoa; confirmar cada projeto com incorporador e evidência.','https://biocasaimob.com.br/lancamentos'),
 ('BIOCASA_CG_WEB','2504009','commercial_launch_discovery','mapped','Fonte comercial de descoberta para Campina Grande; confirmar cada projeto com incorporador e evidência.','https://biocasaimob.com.br/lancamentos?cidade=Campina+Grande&uf=PB'),
 ('FABRICIO_PEREIRA_WEB','2504009','commercial_launch_discovery','mapped','Portal comercial de descoberta em Campina Grande; confirmar com fonte primária.','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios'),
 ('PLANO_INCORPORACOES_WEB','2504009','developer_project_portfolio','mapped','Portfólio do incorporador para Campina Grande; situação comercial precisa de confirmação atual.','https://planoincorporacoes.com.br/empreendimentos/'),
 ('MAIS_INCORPORADORA_WEB','2507507','developer_project_portfolio','mapped','Portfólio do incorporador; filtrar projetos dentro de João Pessoa.','https://maisincorporadora.com/empreendimentos/'),
 ('DVA_CONSTRUTORA_WEB','2501807','developer_project_portfolio','mapped','Portfólio comercial cita projeto em Bayeux; confirmar status e documentação.','https://www.dvaconstrutora.com.br/'),
 ('PATOS_ONLINE_MERCADO','2510808','market_news_discovery','mapped','Imprensa local gera pistas; confirmar registro, responsável e disponibilidade.','https://patosonline.com/'),
 ('BCB_SELIC_SGS','2507507','national_macro_context','mapped','Indicador nacional, não indicador municipal.','https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom'),
 ('BCB_SELIC_SGS','2504009','national_macro_context','mapped','Indicador nacional, não indicador municipal.','https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom'),
 ('BCB_SELIC_SGS','2513703','national_macro_context','mapped','Indicador nacional, não indicador municipal.','https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom'),
 ('BCB_SELIC_SGS','2501807','national_macro_context','mapped','Indicador nacional, não indicador municipal.','https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom'),
 ('BCB_SELIC_SGS','2510808','national_macro_context','mapped','Indicador nacional, não indicador municipal.','https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom'),
 ('FGV_INCC_M','2507507','national_construction_cost_context','mapped','INCC-M nacional com abrangência de sete capitais; não representa custo local da Paraíba.','https://portal.fgv.br/noticias/incc-m-2026'),
 ('FGV_INCC_M','2504009','national_construction_cost_context','mapped','INCC-M nacional com abrangência de sete capitais; não representa custo local da Paraíba.','https://portal.fgv.br/noticias/incc-m-2026'),
 ('FGV_INCC_M','2513703','national_construction_cost_context','mapped','INCC-M nacional com abrangência de sete capitais; não representa custo local da Paraíba.','https://portal.fgv.br/noticias/incc-m-2026'),
 ('FGV_INCC_M','2501807','national_construction_cost_context','mapped','INCC-M nacional com abrangência de sete capitais; não representa custo local da Paraíba.','https://portal.fgv.br/noticias/incc-m-2026'),
 ('FGV_INCC_M','2510808','national_construction_cost_context','mapped','INCC-M nacional com abrangência de sete capitais; não representa custo local da Paraíba.','https://portal.fgv.br/noticias/incc-m-2026'),
 ('SINDUSCON_PB_CUB','2507507','state_construction_cost_context','mapped','CUB-PB estadual; preservar padrão construtivo, desoneração e mês de referência.','https://sindusconjp.com.br/pesquisas-e-indices/'),
 ('SINDUSCON_PB_CUB','2504009','state_construction_cost_context','mapped','CUB-PB estadual; preservar padrão construtivo, desoneração e mês de referência.','https://sindusconjp.com.br/pesquisas-e-indices/'),
 ('SINDUSCON_PB_CUB','2513703','state_construction_cost_context','mapped','CUB-PB estadual; preservar padrão construtivo, desoneração e mês de referência.','https://sindusconjp.com.br/pesquisas-e-indices/'),
 ('SINDUSCON_PB_CUB','2501807','state_construction_cost_context','mapped','CUB-PB estadual; preservar padrão construtivo, desoneração e mês de referência.','https://sindusconjp.com.br/pesquisas-e-indices/'),
 ('SINDUSCON_PB_CUB','2510808','state_construction_cost_context','mapped','CUB-PB estadual; preservar padrão construtivo, desoneração e mês de referência.','https://sindusconjp.com.br/pesquisas-e-indices/'),
 ('IBGE_IPCA_SIDRA','2507507','national_inflation_context','mapped','Usar série e abrangência explicitamente identificadas; não assumir IPCA municipal.','https://sidra.ibge.gov.br/'),
 ('IBGE_IPCA_SIDRA','2504009','national_inflation_context','mapped','Usar série e abrangência explicitamente identificadas; não assumir IPCA municipal.','https://sidra.ibge.gov.br/'),
 ('IBGE_IPCA_SIDRA','2513703','national_inflation_context','mapped','Usar série e abrangência explicitamente identificadas; não assumir IPCA municipal.','https://sidra.ibge.gov.br/'),
 ('IBGE_IPCA_SIDRA','2501807','national_inflation_context','mapped','Usar série e abrangência explicitamente identificadas; não assumir IPCA municipal.','https://sidra.ibge.gov.br/'),
 ('IBGE_IPCA_SIDRA','2510808','national_inflation_context','mapped','Usar série e abrangência explicitamente identificadas; não assumir IPCA municipal.','https://sidra.ibge.gov.br/'),
 ('ABECIP_SBPE','2507507','national_mortgage_credit_context','mapped','Indicador nacional de financiamento; separar imóveis novos/usados e construção.','https://abecip.org.br/financiamento-imobiliario'),
 ('ABECIP_SBPE','2504009','national_mortgage_credit_context','mapped','Indicador nacional de financiamento; separar imóveis novos/usados e construção.','https://abecip.org.br/financiamento-imobiliario'),
 ('ABECIP_SBPE','2513703','national_mortgage_credit_context','mapped','Indicador nacional de financiamento; separar imóveis novos/usados e construção.','https://abecip.org.br/financiamento-imobiliario'),
 ('ABECIP_SBPE','2501807','national_mortgage_credit_context','mapped','Indicador nacional de financiamento; separar imóveis novos/usados e construção.','https://abecip.org.br/financiamento-imobiliario'),
 ('ABECIP_SBPE','2510808','national_mortgage_credit_context','mapped','Indicador nacional de financiamento; separar imóveis novos/usados e construção.','https://abecip.org.br/financiamento-imobiliario'),
 ('FIPEZAP_RESIDENTIAL','2507507','city_asking_price_index','mapped','FipeZAP publica série de João Pessoa; preço pedido de anúncios, não preço efetivo de transação.','https://www.fipe.org.br/pt-br/indices/fipezap/'),
 ('FIPEZAP_RESIDENTIAL','2504009','city_asking_price_index','not_applicable','Não assumir cobertura de Campina Grande sem série específica publicada.','https://www.fipe.org.br/pt-br/indices/fipezap/'),
 ('FIPEZAP_RESIDENTIAL','2513703','city_asking_price_index','not_applicable','Não assumir cobertura de Santa Rita sem série específica publicada.','https://www.fipe.org.br/pt-br/indices/fipezap/'),
 ('FIPEZAP_RESIDENTIAL','2501807','city_asking_price_index','not_applicable','Não assumir cobertura de Bayeux sem série específica publicada.','https://www.fipe.org.br/pt-br/indices/fipezap/'),
 ('FIPEZAP_RESIDENTIAL','2510808','city_asking_price_index','not_applicable','Não assumir cobertura de Patos sem série específica publicada.','https://www.fipe.org.br/pt-br/indices/fipezap/')
) as x(source_code,ibge_code,scope,status,notes,evidence_url)
join public.sources s on s.code=x.source_code join public.municipalities m on m.ibge_code=x.ibge_code
on conflict (source_id,municipality_id,coverage_scope) do update
set coverage_status=excluded.coverage_status,coverage_notes=excluded.coverage_notes,evidence_url=excluded.evidence_url,updated_at=now();

create or replace view public.app_source_coverage_summary with (security_invoker = true) as
select m.id as municipality_id,m.ibge_code as municipality_ibge_code,m.name as municipality_name,
 count(*) as source_coverage_items,
 count(*) filter (where c.coverage_status in ('mapped','accessible','partial')) as mapped_or_accessible,
 count(*) filter (where c.coverage_status='accessible') as confirmed_accessible,
 count(*) filter (where c.coverage_status='partial') as partial_coverage,
 count(*) filter (where c.coverage_status='blocked') as blocked_sources,
 count(*) filter (where c.coverage_status='not_assessed') as not_assessed,
 count(*) filter (where c.coverage_status='not_applicable') as not_applicable
from public.source_municipality_coverage c join public.municipalities m on m.id=c.municipality_id
where (select public.is_staff())
group by m.id,m.ibge_code,m.name;
grant select on public.app_source_coverage_summary to authenticated;
