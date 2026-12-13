with source as (select id from public.data_sources where name='CEHAP-PB - Homologações de empreendimentos 2026'),
companies(legal_name,trade_name,cnpj,identity_key,notes) as (values
('LMF CONSTRUÇÕES SPE LTDA','LMF Construções','59.666.035/0001-07','cnpj:59666035000107','Empresa listada pela CEHAP como responsável pelo Condomínio Residencial Vibe 01; homologação pública de 2026.'),
('CONSTRUTORA ROCHA CAVALCANTE LTDA','Rocha Cavalcante','09.323.098/0001-92','cnpj:09323098000192','Empresa listada pela CEHAP como responsável pelo Campina Residence Club II; homologação pública de 2026.'),
('PLANO INCORPORAÇÕES LTDA','Plano Incorporações','33.957.708/0001-94','cnpj:33957708000194','Empresa listada pela CEHAP como responsável pelo Inspire Itararé Residence I; homologação pública de 2026.')
),
ins as (
insert into public.developers(legal_name,trade_name,cnpj,identity_key,notes)
select c.legal_name,c.trade_name,c.cnpj,c.identity_key,c.notes from companies c
where not exists(select 1 from public.developers d where d.identity_key=c.identity_key)
returning id,legal_name,cnpj
)
insert into public.evidence_records(source_id,field_name,field_value,source_url,confidence,is_current)
select source.id,'developer_cnpj',jsonb_build_object('legal_name',d.legal_name,'cnpj',d.cnpj),
'https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf',95,true
from ins d cross join source
where not exists(select 1 from public.evidence_records e where e.source_id=source.id and e.field_name='developer_cnpj' and e.field_value->>'cnpj'=d.cnpj);