-- Seed projects with primary-source confirmation. Keep them unpublished until editorial review.
update public.sources set permission_status='public_allowed',is_active=true,
 notes=coalesce(notes,'') || E'\nFonte oficial estadual de habitação. Publicação aberta da CEHAP de 13/06/2026 com empreendimentos MCMV-FAR e quantitativos por município.'
where code='CEHAP_PB_HABITACAO';
update public.sources set permission_status='public_allowed',is_active=true,
 notes=coalesce(notes,'') || E'\nPágina pública oficial da incorporadora; usada para confirmar o pré-lançamento Bayeux Residence Club. Sem coleta automática habilitada.'
where code='DVA_CONSTRUTORA_WEB';
update public.sources set permission_status='public_allowed',is_active=true,
 notes=coalesce(notes,'') || E'\nSite oficial público da incorporadora; confirma o portfólio e acompanhamento da obra Atlantis Reserva Cabo Branco.'
where code='ATLANTIS_JP';

insert into public.sources(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values('JP_DIARIO_OFICIAL_LICENCAS','Diário Oficial de João Pessoa — licenças urbanísticas','government_publication','https://www.joaopessoa.pb.gov.br/diario-oficial/','public_web','public_allowed',5,'daily',true,'Publicações oficiais de licenciamento; cada ato deve ser associado ao empreendimento e não prova estoque comercial.')
on conflict(code) do update set is_active=true,permission_status='public_allowed',notes=excluded.notes;

insert into public.developments
(name,slug,development_type,subtype,sales_status,construction_status,municipality_id,neighborhood,address_text,total_units,bedrooms_min,bedrooms_max,private_area_min_m2,private_area_max_m2,is_new_property,is_published,verification_status,description)
select p.name,p.slug,'residential',p.subtype,p.sales_status,p.construction_status,m.id,p.neighborhood,p.address,p.total_units,p.bedrooms_min,p.bedrooms_max,p.area_min,p.area_max,true,false,'verified',p.description
from (values
('Residenciais São Sebastião I e II','residenciais-sao-sebastiao-i-ii-patos','MCMV-FAR','under_construction','unknown','Patos','São Sebastião','Rua Euclides Gouveia, s/n',496,2,2,46.99::numeric,46.99::numeric,'496 unidades em construção; 2 quartos; 46,99 m²; empreendimento público habitacional do MCMV-FAR.'),
('Residencial Cruz da Menina','residencial-cruz-da-menina-patos','MCMV-FAR','under_construction','unknown','Patos','Novo Horizonte','BR-230, Km 337',192,2,2,53.39::numeric,55.18::numeric,'192 apartamentos; 2 quartos; áreas de 53,39 m² e 55,18 m²; empreendimento público habitacional do MCMV-FAR.'),
('Residencial Top Life I','residencial-top-life-i-bayeux','MCMV-FAR','under_construction','unknown','Bayeux','Mário Andreazza','Avenida Vereador Genival Guedes de Menezes',144,2,2,40.00::numeric,40.00::numeric,'144 apartamentos em construção; 2 quartos; 40 m²; empreendimento público habitacional do MCMV-FAR.')
) as p(name,slug,subtype,sales_status,construction_status,city,neighborhood,address,total_units,bedrooms_min,bedrooms_max,area_min,area_max,description)
join public.municipalities m on m.name=p.city
on conflict(slug) do update set total_units=excluded.total_units,bedrooms_min=excluded.bedrooms_min,bedrooms_max=excluded.bedrooms_max,
 private_area_min_m2=excluded.private_area_min_m2,private_area_max_m2=excluded.private_area_max_m2,
 verification_status='verified',sales_status=excluded.sales_status,description=excluded.description;

insert into public.developments
(name,slug,development_type,subtype,sales_status,construction_status,municipality_id,neighborhood,address_text,total_units,is_new_property,is_published,verification_status,description)
select 'DVA Bayeux Residence Club','dva-bayeux-residence-club','residential','Condomínio clube','pre_launch','unknown',m.id,'Centro',
'Av. Liberdade, ao lado da UPA 24h — referência provisória; endereço exato do terreno ainda não confirmado pela incorporadora.',96,true,false,'verified',
'Pré-lançamento divulgado no site oficial da DVA Construtora. A incorporadora informa 96 unidades, Centro de Bayeux, lista VIP aberta e plantas/condições ainda em breve.'
from public.municipalities m where m.ibge_code='2501807'
on conflict(slug) do update set total_units=excluded.total_units,sales_status=excluded.sales_status,neighborhood=excluded.neighborhood,address_text=excluded.address_text,verification_status='verified',description=excluded.description;

insert into public.developments
(name,slug,development_type,subtype,sales_status,construction_status,municipality_id,neighborhood,address_text,bedrooms_min,bedrooms_max,is_new_property,is_published,verification_status,description,building_permit)
select 'Atlantis Reserva Cabo Branco','atlantis-reserva-cabo-branco','residential','Habitação multifamiliar','under_construction','finishing',m.id,'Cabo Branco',
'Avenida Cabo Branco; Diário Oficial lista nº 4576; página da incorporadora indica nº 4380 — divergência de numeração a validar.',2,2,true,false,'partially_verified',
'Empreendimento identificado em licença ambiental municipal LAI 13434-25-JP-LAI e no portfólio oficial da incorporadora. A página da empresa publica acompanhamento de obra com etapas de acabamento em 2026. Endereço apresenta divergência entre fontes.', 'LAI 13434-25-JP-LAI'
from public.municipalities m where m.ibge_code='2507507'
on conflict(slug) do update set verification_status='partially_verified',sales_status='under_construction',construction_status='finishing',building_permit=excluded.building_permit,description=excluded.description,address_text=excluded.address_text;

insert into public.evidence(development_id,source_id,evidence_type,title,issuer,issue_date,source_url,verification_status,metadata)
select d.id,s.id,'official_publication','CEHAP — confirmação de empreendimento habitacional e quantitativo','Companhia Estadual de Habitação Popular da Paraíba','2026-06-13',
'https://cehap.pb.gov.br/sitecehap/cehap-abre-selecao-para-1-128-moradias-da-faixa-1-do-minha-casa-minha-vida-em-patos-sousa-e-bayeux/','verified',
jsonb_build_object('source_scope','MCMV-FAR public housing','verified_fields',jsonb_build_array('name','municipality','total_units','address_or_neighborhood','unit_area','bedrooms'),'note','Empreendimentos públicos habitacionais; não são oferta privada de estoque.')
from public.developments d join public.sources s on s.code='CEHAP_PB_HABITACAO'
where d.slug in ('residenciais-sao-sebastiao-i-ii-patos','residencial-cruz-da-menina-patos','residencial-top-life-i-bayeux')
and not exists(select 1 from public.evidence e where e.development_id=d.id and e.source_id=s.id);

insert into public.evidence(development_id,source_id,evidence_type,title,issuer,issue_date,source_url,verification_status,metadata)
select d.id,s.id,'developer_portfolio','DVA Bayeux Residence Club — página oficial do pré-lançamento','DVA Construtora',current_date,
'https://www.dvaconstrutora.com.br/empreendimentos/dva-bayeux','verified',
jsonb_build_object('verified_fields',jsonb_build_array('development_name','municipality','neighborhood','unit_count','pre_launch_status'),'unit_count',96,'location_note','Endereço exato do terreno indicado como referência provisória pela incorporadora.')
from public.developments d join public.sources s on s.code='DVA_CONSTRUTORA_WEB'
where d.slug='dva-bayeux-residence-club'
and not exists(select 1 from public.evidence e where e.development_id=d.id and e.source_url='https://www.dvaconstrutora.com.br/empreendimentos/dva-bayeux');

insert into public.evidence(development_id,source_id,evidence_type,title,document_number,issuer,issue_date,expiration_date,source_url,verification_status,metadata)
select d.id,s.id,'municipal_license','Licença ambiental de instalação — habitação multifamiliar','13434-25-JP-LAI','Secretaria Municipal de Meio Ambiente de João Pessoa','2025-12-11','2028-12-11',
'https://www.joaopessoa.pb.gov.br/wp-content/uploads/2026/01/2026_Diario_927_05-01.pdf','verified',
jsonb_build_object('address_in_license','Avenida Cabo Branco, 4576','neighborhood','Cabo Branco','license_category','H3 - Habitação Multifamiliar','validity_years',3,'note','Confirma ato de licenciamento para a SPE; não confirma estoque comercial.')
from public.developments d join public.sources s on s.code='JP_DIARIO_OFICIAL_LICENCAS'
where d.slug='atlantis-reserva-cabo-branco'
and not exists(select 1 from public.evidence e where e.development_id=d.id and e.document_number='13434-25-JP-LAI');

insert into public.evidence(development_id,source_id,evidence_type,title,issuer,issue_date,source_url,verification_status,metadata)
select d.id,s.id,'developer_portfolio','Atlantis Reserva Cabo Branco — portfólio e acompanhamento de obra','Construtora Atlantis',current_date,
'https://construtoraatlantis.com.br/empreendimento/atlantis-reserva-cabo-branco/','verified',
jsonb_build_object('verified_fields',jsonb_build_array('development_name','municipality','neighborhood','unit_type','construction_progress'),'construction_status_as_published','finishing','note','A página da incorporadora indica endereço nº 4380, diferente do nº 4576 do Diário Oficial; confirmar endereço.')
from public.developments d join public.sources s on s.code='ATLANTIS_JP'
where d.slug='atlantis-reserva-cabo-branco'
and not exists(select 1 from public.evidence e where e.development_id=d.id and e.source_url='https://construtoraatlantis.com.br/empreendimento/atlantis-reserva-cabo-branco/');
