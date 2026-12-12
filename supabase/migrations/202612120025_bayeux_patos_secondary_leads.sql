-- Separate secondary discovery sources for Bayeux and Patos; candidates remain unverified.
insert into public.sources
(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('BAYEUX_CNPJ_DISCOVERY','Bayeux — diretório secundário de incorporadoras','secondary_business_directory','https://cnpj.lazydata.com.br/empresas/paraiba/bayeux/incorporadoras/','public_web_portal','to_review',1,'monthly',false,'Somente pistas de nomes de SPEs/filiais e CNAE; validar na Receita e em fonte primária.'),
('PATOS_CNPJ_DISCOVERY','Patos — diretório secundário de incorporadoras','secondary_business_directory','https://cnpj.lazydata.com.br/empresas/paraiba/patos/incorporadoras/','public_web_portal','to_review',1,'monthly',false,'Somente pistas de nomes de SPEs/filiais e CNAE; validar na Receita e em fonte primária.')
on conflict (code) do update set
name=excluded.name,category=excluded.category,base_url=excluded.base_url,
access_method=excluded.access_method,permission_status=excluded.permission_status,
reliability_level=excluded.reliability_level,default_frequency=excluded.default_frequency,
is_active=false,notes=excluded.notes,updated_at=now();

insert into public.source_endpoints
(source_id,code,endpoint_url,method,format,is_enabled,access_notes)
select id,lower(code)||'_incorporadoras','https://cnpj.lazydata.com.br/empresas/paraiba/'||lower(replace(code,'_CNPJ_DISCOVERY',''))||'/incorporadoras/','GET','html',false,
'Diretório secundário, apenas para descoberta. Não tratar como registro oficial nem importar CNPJ sem validação na Receita.'
from public.sources where code in ('BAYEUX_CNPJ_DISCOVERY','PATOS_CNPJ_DISCOVERY')
on conflict (source_id,code) do update set
endpoint_url=excluded.endpoint_url,method=excluded.method,format=excluded.format,
is_enabled=false,access_notes=excluded.access_notes;

insert into public.connector_registry
(code,name,source_id,connector_type,implementation_key,status,configuration)
select lower(replace(code,'_CNPJ_DISCOVERY',''))||'_cnpj_secondary_discovery',
       name||' — pistas secundárias',id,'web_public',
       'radar_worker.'||lower(replace(code,'_CNPJ_DISCOVERY',''))||'_cnpj_secondary_discovery',
       'planned','{"scope":"discovery_leads_only","auth":"none","enabled":false}'::jsonb
from public.sources where code in ('BAYEUX_CNPJ_DISCOVERY','PATOS_CNPJ_DISCOVERY')
on conflict (code) do update set
name=excluded.name,source_id=excluded.source_id,connector_type=excluded.connector_type,
implementation_key=excluded.implementation_key,status='planned',configuration=excluded.configuration;

with leads(municipality_code,source_code,external_id,candidate_name,neighborhood_hint,company_hint) as (
 values
 ('2501807','BAYEUX_CNPJ_DISCOVERY','toque_final_viii','Residencial Toque Final VIII','Jardim Aeroporto','Construtora Toque Final Ltda.'),
 ('2501807','BAYEUX_CNPJ_DISCOVERY','toque_final_vii','Residencial Toque Final VII','Jardim Aeroporto','Construtora Toque Final Ltda.'),
 ('2501807','BAYEUX_CNPJ_DISCOVERY','goncalves_lvi','Condomínio Residencial Gonçalves LVI',null,'Dagon Construtora e Incorporadora Ltda.'),
 ('2501807','BAYEUX_CNPJ_DISCOVERY','consintec','Residencial Consintec',null,'Dagon Construtora e Incorporadora Ltda.'),
 ('2501807','BAYEUX_CNPJ_DISCOVERY','saint_george_city','Condomínio Residencial Saint George City',null,'Construtora Monte Cumora Ltda.'),
 ('2501807','BAYEUX_CNPJ_DISCOVERY','mirante_do_sol','Condomínio Residencial Mirante do Sol',null,'JC Ferraz Construções e Incorporações Ltda.'),
 ('2501807','BAYEUX_CNPJ_DISCOVERY','toque_final_iv','Edifício Toque Final IV',null,'Construtora Toque Final Ltda.'),
 ('2501807','BAYEUX_CNPJ_DISCOVERY','toque_final_v','Residencial Toque Final V',null,'Construtora Toque Final Ltda.'),
 ('2510808','PATOS_CNPJ_DISCOVERY','almeida_residence_2','Almeida Residence 2','Belo Horizonte','Almeida de Lucena Incorporadora SPE Ltda.'),
 ('2510808','PATOS_CNPJ_DISCOVERY','nossa_senhora_daguia','Nossa Senhora d’Águia',null,'Imoguia Empreendimento Imobiliário Nossa Senhora d’Águia Ltda.'),
 ('2510808','PATOS_CNPJ_DISCOVERY','rb_campusville','RB Campusville',null,'RB Campusville SPE Ltda.'),
 ('2510808','PATOS_CNPJ_DISCOVERY','luzieta_palmeira','Empresarial Luzieta Palmeira',null,'Empresarial JLP SPE Ltda.'),
 ('2510808','PATOS_CNPJ_DISCOVERY','terraco_oliveiras','Residencial Terraço das Oliveiras','Sete Casas',null),
 ('2510808','PATOS_CNPJ_DISCOVERY','terraco_camelias','Residencial Terraço das Camélias','Sete Casas',null),
 ('2510808','PATOS_CNPJ_DISCOVERY','raizes_martinho_soares','Raízes Martinho Soares',null,'Raízes Martinho Soares SPE Ltda.')
)
insert into public.discovery_candidates
(candidate_type,source_id,external_id,candidate_name,municipality_id,candidate_payload,review_status)
select
 'development',s.id,lower(l.source_code)||'_'||l.external_id,l.candidate_name,m.id,
 jsonb_build_object(
  'source_url',s.base_url,
  'source_type','secondary_cnpj_directory',
  'observed_on','2026-12-12',
  'confidence','D',
  'claim_status','cnae_incorporation_branch_lead_only',
  'neighborhood_hint',l.neighborhood_hint,
  'company_hint',l.company_hint,
  'validation_required',jsonb_build_array(
   'localizar CNPJ e situação cadastral diretamente na base oficial RFB',
   'confirmar identidade e responsabilidade da SPE/incorporadora',
   'buscar alvará, registro de incorporação, aprovação municipal ou documento equivalente',
   'confirmar que se trata de produto novo e se existem unidades efetivamente à venda'
  )
 ),
 'needs_review'
from leads l
join public.sources s on s.code=l.source_code
join public.municipalities m on m.ibge_code=l.municipality_code
where not exists (
 select 1 from public.discovery_candidates d
 where d.source_id=s.id and d.external_id=lower(l.source_code)||'_'||l.external_id
);
