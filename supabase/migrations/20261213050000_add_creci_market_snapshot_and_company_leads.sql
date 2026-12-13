
insert into public.sources(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('CRECI_PB_INDICE_360','CRECI-PB — Índice CRECI 360°','market_report','https://creci-pb.gov.br/lancamentos-imobiliarios-em-joao-pessoa-batem-recorde-do-ano-em-setembro-aponta-indice-creci-360/','public_web','to_review',5,'monthly',false,'Indicadores setoriais publicados pelo conselho; escopo geográfico e metodologia devem acompanhar cada snapshot.'),
('X CNPJ CNAE 4110700 PB','Diretório secundário de empresas CNAE 4110700 — Paraíba','company_directory','https://xcnpj.com.br/segmento/cnae-4110700?uf=PB','public_web','to_review',2,'monthly',false,'Somente pista de prospecção empresarial. Não substitui comprovante oficial da Receita Federal nem prova de atividade/obra.')
on conflict(code) do nothing;

with s as (select id from public.sources where code='CRECI_PB_INDICE_360'),
r as (
 insert into public.raw_records(source_id,external_id,record_type,source_url,payload,payload_hash,processing_status)
 select s.id,'indice-creci360-2026-09-jp-cabedelo','market_indicator_snapshot',
 'https://creci-pb.gov.br/lancamentos-imobiliarios-em-joao-pessoa-batem-recorde-do-ano-em-setembro-aponta-indice-creci-360/',
 jsonb_build_object(
 'reference_month','2026-09','publication_date','2026-11-25','geography',jsonb_build_array('João Pessoa','Cabedelo'),
 'joao_pessoa',jsonb_build_object('new_launch_units',316,'launch_global_value_brl',231130000,'sales_global_value_brl',242460000,'sales_over_offer_pct',4.67,'leading_launch_neighborhood','Cabo Branco','leading_neighborhood_launch_units',144,'sold_price_band_brl','350000-700000','sold_price_band_share_pct',58),
 'cabedelo',jsonb_build_object('sold_units',72,'sales_global_value_brl',70620000,'sales_over_offer_pct',4.31,'launches',0),
 'combined',jsonb_build_object('sold_units',372,'sales_global_value_brl',313080000,'sales_over_offer_pct',4.60),
 'sample',jsonb_build_object('builders',170,'developments',385,'units',8277),
 'scope_note','Relatório cobre João Pessoa e Cabedelo; não representa as cinco cidades-alvo. Indicadores agregados de mercado, não inventário nominal de unidades disponíveis.',
 'capture_date','2026-12-13'
 ),md5('creci360:2026-09:jp-cabedelo'),'processed'
 from s where not exists(select 1 from public.raw_records x where x.source_id=s.id and x.external_id='indice-creci360-2026-09-jp-cabedelo')
 returning id,source_id,external_id,payload,source_url
)
insert into public.evidence(source_id,raw_record_id,evidence_type,title,issuer,issue_date,source_url,verification_status,metadata)
select source_id,id,'market_report','Índice CRECI 360° — setembro/2026','CRECI-PB','2026-11-25',source_url,'partially_verified',
jsonb_build_object('verified_claims',jsonb_build_array('316 lançamentos em João Pessoa em setembro de 2026','VGL de R$ 231,13 milhões em João Pessoa','amostra de 170 construtoras, 385 empreendimentos e 8.277 unidades'),'limitations','Dados agregados; não confirmam projetos ou unidades individuais; não cobrem todas as cidades do Radar.')
from r
where not exists(select 1 from public.evidence e where e.raw_record_id=r.id);

with company_leads(nome,cidade,bairro,cnpj,external_id) as (values
('FLS Construtora e Incorporadora Ltda','Santa Rita','Portal de Tibiri','43.822.270/0002-71','fls-43822270000271'),
('DCP Construções e Serviços Ltda','Santa Rita','Portal de Tibiri','14.532.476/0002-69','dcp-14532476000269'),
('Alpha Engenharia, Construção e Incorporação Ltda','Santa Rita','Plano de Vida 5','59.303.027/0002-87','alpha-59303027000287'),
('VNS Construtora e Incorporadora Ltda','Santa Rita','Portal Tibiri','27.798.547/0003-00','vns-27798547000300'),
('Vivat Construções e Engenharia Ltda','Campina Grande','Serrotão','37.661.797/0005-01','vivat-37661797000501'),
('Construtora Toque Final Ltda','Bayeux','Jardim Aeroporto','53.285.158/0006-26','toque-final-53285158000626'),
('Agmarinho Construções Ltda','Patos','Maternidade','70.007.413/0001-83','agmarinho-70007413000183'),
('Plano Incorporações Ltda','Campina Grande','Jardim Itararé','33.957.708/0011-66','plano-33957708001166')
), src as (select id from public.sources where code='X CNPJ CNAE 4110700 PB'),
raw as (
 insert into public.raw_records(source_id,external_id,record_type,source_url,payload,payload_hash,processing_status)
 select src.id,c.external_id,'secondary_company_directory_lead','https://xcnpj.com.br/segmento/cnae-4110700?uf=PB',
 jsonb_build_object('company_name',c.nome,'municipality',c.cidade,'neighborhood_or_address_hint',c.bairro,'cnpj_as_listed',c.cnpj,'source_type','secondary_directory','verification_status','unverified','capture_date','2026-12-13','warning','CNPJ, situação cadastral, matriz/filial e endereço precisam ser validados em fonte oficial RFB antes de qualquer associação operacional.'),
 md5('xcnpj:'||c.external_id),'processed'
 from company_leads c cross join src
 where not exists(select 1 from public.raw_records x where x.source_id=src.id and x.external_id=c.external_id)
 returning id,source_id,external_id,payload,source_url
)
insert into public.discovery_candidates(candidate_type,source_id,raw_record_id,external_id,candidate_name,municipality_id,candidate_payload,review_status,review_notes)
select 'company',r.source_id,r.id,r.external_id,r.payload->>'company_name',
case r.payload->>'municipality'
 when 'João Pessoa' then '31440c3f-143d-4c5a-8be5-3f2bd979cdae'::uuid
 when 'Campina Grande' then '45df6a68-4a4f-4f7d-8ce9-06613bb61d8b'::uuid
 when 'Santa Rita' then '51d467ad-d6de-4b37-85ce-76f6da9de61b'::uuid
 when 'Bayeux' then '7dc139f7-b7ac-4498-be8b-83ba128dc4f5'::uuid
 when 'Patos' then 'c335640e-91cd-4c56-96f0-a3359f6cde6b'::uuid end,
r.payload,'needs_review','Lead de diretório secundário. Não verificado na RFB; não tratar como empresa ativa confirmada nem associar a empreendimento até validação documental.'
from raw r
where not exists(select 1 from public.discovery_candidates c where c.source_id=r.source_id and c.external_id=r.external_id);

insert into public.evidence(source_id,raw_record_id,evidence_type,title,source_url,verification_status,metadata)
select r.source_id,r.id,'secondary_company_directory_listing',r.payload->>'company_name',r.source_url,'unverified',
jsonb_build_object('capture_date','2026-12-13','cnpj_as_listed',r.payload->>'cnpj_as_listed','municipality',r.payload->>'municipality','warning','Diretório secundário; validar na RFB. Não prova empreendimento, licença ou situação cadastral atual.')
from public.raw_records r join public.sources s on s.id=r.source_id
where s.code='X CNPJ CNAE 4110700 PB'
and not exists(select 1 from public.evidence e where e.raw_record_id=r.id);
