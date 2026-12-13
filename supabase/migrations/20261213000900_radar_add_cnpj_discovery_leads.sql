with src as (select id from public.data_sources where name='CNPJDato - CNAE 4110-7/00 Campina Grande'), mun as (select id from public.municipalities where ibge_code='2504009'),
leads(ext,nm,dev,cnpj) as (values
('vibe-02','Condomínio Residencial Vibe 02','LMF Construções SPE Ltda','59.682.696/0002-07'),
('residencial-novo-bosque-xv','Residencial Novo Bosque XV','Construtora MNB Ltda','39.556.222/0011-00'),
('residencial-executar-xxii','Residencial Executar XXII','Executar Construções e Engenharia Ltda','18.805.373/0020-68'),
('residencial-mirante-dos-bosques-2','Residencial Mirante dos Bosques 2','Construtora Santa Sofia','64.521.957/0002-47'),
('reserva-do-vale-unita','Reserva do Vale Unita','Reserva do Vale Unita Incorporações SPE Ltda','69.154.944/0001-10'),
('paradise-residence','Paradise Residence','Dutra Construções e Empreendimentos Ltda','14.793.179/0010-87')
)
insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,source_url,review_status,confidence,raw_claims,reviewer_notes)
select mun.id,src.id,leads.ext,leads.nm,leads.dev,'https://cnpjdato.com/municipio/pb/campina-grande/cnae/4110700','needs_validation',20,
jsonb_build_object('registration_trade_name',leads.nm,'branch_cnpj',leads.cnpj,'cnae','4110-7/00','evidence_type','secondary business registry index','sales_status','unknown'),
'Pista de descoberta baseada em nome fantasia/CNAE de filial; não comprova incorporação registrada, obra em andamento, unidades novas à venda ou estoque.'
from leads cross join src cross join mun
where not exists(select 1 from public.discovery_candidates d where d.source_id=src.id and d.external_key=leads.ext);