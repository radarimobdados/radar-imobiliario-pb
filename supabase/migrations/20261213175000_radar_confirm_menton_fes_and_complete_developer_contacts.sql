
insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
values('Construtora F&S - Site oficial de empreendimentos','developer_official_site','https://construtorafes.com.br/empreendimentos/','public_web',
'Fonte primária da incorporadora F&S. Confirma Menton Residencial em lançamento, Gerson Reis Residencial Clube e Residencial Bordeaux; dados comerciais e técnicos sujeitos a conferência por empreendimento.',true,'weekly',95,
'{"municipality":"Campina Grande","developer":"Construtora F&S","scope":"new_developments_for_sale","source_role":"primary_developer"}'::jsonb)
on conflict(name) do update set base_url=excluded.base_url,enabled=true,source_type=excluded.source_type,
 access_method=excluded.access_method,coverage_notes=excluded.coverage_notes,collection_frequency='weekly',
 reliability_score=excluded.reliability_score,configuration=excluded.configuration,updated_at=now();

insert into public.developers(legal_name,trade_name,cnpj,website_url,sales_phone,sales_whatsapp,sales_email,address,notes,identity_key)
values('CONSTRUTORA F&S LTDA','Residencial Menton','09.256.162/0004-02','https://construtorafes.com.br/','(83) 3322-2769','(83) 3322-2769','construtorafes@gmail.com','Av. Rio Branco, Prata, Campina Grande/PB',
'Estabelecimento filial identificado como Residencial Menton. Contatos de atendimento publicados no site oficial da Construtora F&S; confirmar canal específico de vendas do Menton.',
'cnpj:09256162000402')
on conflict(identity_key) do update set
 legal_name=excluded.legal_name,trade_name=excluded.trade_name,website_url=excluded.website_url,
 sales_phone=excluded.sales_phone,sales_whatsapp=excluded.sales_whatsapp,sales_email=excluded.sales_email,
 address=excluded.address,notes=excluded.notes,updated_at=now();

update public.developers
set website_url='https://construtorafes.com.br/',sales_phone='(83) 3322-2769',sales_whatsapp='(83) 3322-2769',
 sales_email='construtorafes@gmail.com',address='Av. Rio Branco, Prata, Campina Grande/PB',
 notes=coalesce(notes,'')||' Contato e endereço comercial publicados no site oficial da Construtora F&S.',
 updated_at=now()
where identity_key='cnpj:09256162000321';

update public.developments
set developer_id=(select id from public.developers where identity_key='cnpj:09256162000402'),
 address='Rua Franklin Araújo, 893, Alto Branco, Campina Grande, PB, Brazil',
 neighborhood='Alto Branco',
 construction_stage='launch',
 verification_status='partially_verified',
 updated_at=now()
where canonical_key='campina-grande|menton-residence' or lower(name)='menton residence';

update public.developments
set total_towers=2,total_units=161,floors_per_tower=23,
 developer_id=(select id from public.developers where identity_key='cnpj:09256162000321'),
 updated_at=now()
where lower(name)='gerson reis residencial clube';

with src as (
 select id from public.data_sources where name='Construtora F&S - Site oficial de empreendimentos'
), mun as (
 select id from public.municipalities where ibge_code='2504009'
), dev as (
 select id from public.developers where identity_key='cnpj:09256162000402'
), development as (
 select id from public.developments where lower(name)='menton residence' limit 1
), candidate as (
 insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,proposed_developer_id,
  claimed_stage,claimed_address,source_url,review_status,confidence,raw_claims,canonical_development_id,reviewer_notes)
 select mun.id,src.id,'official:menton-residencial','Menton Residencial','Construtora F&S',dev.id,
  'launch','Rua Franklin Araújo, 893 - Alto Branco - Campina Grande/PB',
  'https://construtorafes.com.br/empreendimentos/','accepted',98,
  jsonb_build_object('official_name','Menton Residencial','official_developer','Construtora F&S','official_stage','launch',
   'official_sales_claim','lançamento; obras a iniciar em breve','official_address_from_cnpj_branch','Rua Franklin Araújo, 893 - Alto Branco - Campina Grande/PB',
   'source_url','https://construtorafes.com.br/empreendimentos/','cnpj','09.256.162/0004-02',
   'identity_confirmed_by','official_developer_site_and_cnpj_branch_listing'),
  development.id,'Identidade confirmada no site oficial da incorporadora; endereço de estabelecimento conferido em base CNPJ secundária, pendente de validação direta na Receita/registro imobiliário.')
 from src,mun,dev,development
 on conflict(source_id,external_key) do update set
  candidate_name=excluded.candidate_name,proposed_developer=excluded.proposed_developer,proposed_developer_id=excluded.proposed_developer_id,
  claimed_stage=excluded.claimed_stage,claimed_address=excluded.claimed_address,source_url=excluded.source_url,
  review_status='accepted',confidence=98,raw_claims=excluded.raw_claims,canonical_development_id=excluded.canonical_development_id,
  reviewer_notes=excluded.reviewer_notes,last_seen_at=now()
 returning id,source_id,source_url,raw_claims,canonical_development_id
)
insert into public.development_candidate_matches(candidate_id,development_id,match_status,match_method,confidence,source_id,evidence,verified_at)
select c.id,c.canonical_development_id,'confirmed','official_developer_site_and_cnpj_branch_identity',98,c.source_id,
 jsonb_build_object('official_developer_site','https://construtorafes.com.br/empreendimentos/','official_project_name','Menton Residencial',
  'cnpj_branch','09.256.162/0004-02','address_claim','Rua Franklin Araújo, 893 - Alto Branco - Campina Grande/PB',
  'limitations','Confirma identidade do empreendimento e vínculo com a incorporadora. Estoque, preços e registro de incorporação seguem pendentes de confirmação primária.')
 ,now()
from candidate c
on conflict(candidate_id) do update set match_status='confirmed',match_method=excluded.match_method,
 confidence=excluded.confidence,source_id=excluded.source_id,evidence=excluded.evidence,verified_at=now(),updated_at=now();

update public.development_candidate_matches m
set match_status='confirmed',match_method='official_developer_site_and_cnpj_branch_identity',confidence=95,
 verified_at=now(),updated_at=now(),
 evidence=coalesce(m.evidence,'{}'::jsonb)||jsonb_build_object(
  'official_developer_site','https://construtorafes.com.br/empreendimentos/',
  'official_identity_confirmation','Menton Residencial is listed as a current launch by Construtora F&S.',
  'cnpj_branch','09.256.162/0004-02',
  'address_resolution','The Alto Branco address is supported by the CNPJ establishment listing; the Lauritzen address claim remains a conflicting broker listing and is not adopted.',
  'limitations','Identity match only; no current unit stock or price confirmed.'
 )
where m.match_status='proposed'
 and m.development_id=(select id from public.developments where lower(name)='menton residence')
 and m.candidate_id in (select id from public.discovery_candidates where candidate_name in ('Menton Residence','Residencial Menton'));

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select ds.id,d.id,dev.id,'official_developer_project_identity',
 jsonb_build_object('name','Menton Residencial','stage','launch','construction_status','obras a iniciar em breve',
  'developer','Construtora F&S','official_page','https://construtorafes.com.br/empreendimentos/'),
 'https://construtorafes.com.br/empreendimentos/',98,now(),true
from public.data_sources ds,public.developments d,public.developers dev
where ds.name='Construtora F&S - Site oficial de empreendimentos'
 and lower(d.name)='menton residence' and dev.identity_key='cnpj:09256162000402'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=ds.id and e.field_name='official_developer_project_identity' and e.is_current=true);

insert into public.evidence_records(source_id,development_id,developer_id,field_name,field_value,source_url,confidence,observed_at,is_current)
select ds.id,d.id,dev.id,'official_developer_project_profile',
 jsonb_build_object('name','Gerson Reis Residencial Clube','tower_a_units',69,'tower_b_units',92,'total_units',161,
  'floors_per_tower',23,'bedrooms','2 a 3','parking','1 a 2','official_developer','Construtora F&S'),
 'https://construtorafes.com.br/',98,now(),true
from public.data_sources ds,public.developments d,public.developers dev
where ds.name='Construtora F&S - Site oficial de empreendimentos'
 and lower(d.name)='gerson reis residencial clube' and dev.identity_key='cnpj:09256162000321'
 and not exists(select 1 from public.evidence_records e where e.development_id=d.id and e.source_id=ds.id and e.field_name='official_developer_project_profile' and e.is_current=true);

insert into public.source_records(source_id,external_id,entity_type,source_url,payload,payload_hash,first_seen_at,last_seen_at,last_changed_at)
select ds.id,'official-project-list','developer_portfolio','https://construtorafes.com.br/empreendimentos/',
 jsonb_build_object('developer','Construtora F&S','projects',jsonb_build_array('Menton Residencial','Gerson Reis Residencial Clube','Residencial Bordeaux'),
  'captured_at',now(),'source_classification','official_developer_website'),
 md5('Construtora F&S|Menton Residencial|Gerson Reis Residencial Clube|Residencial Bordeaux'),
 now(),now(),now()
from public.data_sources ds
where ds.name='Construtora F&S - Site oficial de empreendimentos'
and not exists(select 1 from public.source_records sr where sr.source_id=ds.id and sr.external_id='official-project-list');

update public.data_sources
set last_success_at=null,last_attempt_at=null,updated_at=now()
where name='BrasilAPI - Consulta CNPJ (agregador público)';
