insert into public.developers(legal_name,trade_name,cnpj,identity_key,website_url,sales_phone,sales_email,address,notes)
values('CONSTRUTORA EVER LTDA','Construtora EVER','14.024.536/0001-51','cnpj:14024536001051','https://linktr.ee/everconstrutora','(83) 3322-2962','danielever@hotmail.com','Rua Índios Cariris, 363, Sala 01, Centro, Campina Grande/PB','CNPJ e contatos em bases públicas; validação via BrasilAPI.')
on conflict(identity_key) do update set trade_name=excluded.trade_name,cnpj=excluded.cnpj,website_url=excluded.website_url,sales_phone=excluded.sales_phone,sales_email=excluded.sales_email,address=excluded.address,updated_at=now();

insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select v.name,v.kind,v.url,'public_web',v.notes,true,'weekly',v.score,'{"city":"Campina Grande"}'::jsonb
from (values
 ('Construtora EVER - Linktree institucional','developer_official_site','https://linktr.ee/everconstrutora','Canal institucional da Construtora EVER.',85),
 ('Mercado dos Imóveis - Mirai Live MI-730656','broker_listing','https://mercadodosimoveis.com/property/mirai-live/','Ficha de Mirai Live com preço, RI e estágio na planta.',80),
 ('Mercado dos Imóveis - Mirai Live MI-854622','broker_listing','https://mercadodosimoveis.com/property/empreendimento-mirai-live-no-mirante-campina-grande-2/','Anúncio de Mirai Live com preço e status pronto para morar; possível divergência.',75),
 ('Mercado dos Imóveis - Mirai Live MI-902716','broker_listing','https://mercadodosimoveis.com/property/apartamento-2-suites-no-mirante-campina-grande-17/','Anúncio atualizado em 29/11/2026, estágio lançamento e registro R-3-193.449.',80)
) v(name,kind,url,notes,score)
where not exists(select 1 from public.data_sources d where d.base_url=v.url);

update public.discovery_candidates c set proposed_developer_id=(select id from public.developers where identity_key='cnpj:14024536001051'),proposed_developer='Construtora EVER (parceria anunciada com CB3)',raw_claims=c.raw_claims||'{"developer_cnpj":"14.024.536/0001-51","co_developer":"CB3 Construtora e Incorporadora"}'::jsonb
where c.candidate_name='Vision Residence' and c.source_id=(select id from public.data_sources where base_url='https://portal.kenlo.com.br/imoveis/novos/campina-grande');

update public.discovery_candidates c set raw_claims=c.raw_claims||'{"stage_conflict":true,"stage_conflict_sources":["Pré-lançamento/na planta - Premiè e Mercado dos Imóveis MI-730656","Pronto para morar - Mercado dos Imóveis MI-854622","Lançamento - Mercado dos Imóveis MI-902716"],"must_resolve_stage_before_canonicalization":true}'::jsonb,
 reviewer_notes=coalesce(c.reviewer_notes,'')||' Divergência importante de fase; confirmar se são fases/unidades distintas antes de consolidar.'
where c.candidate_name='Mirai Live' and c.source_id=(select id from public.data_sources where base_url='https://portal.kenlo.com.br/imoveis/novos/campina-grande');
