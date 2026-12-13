insert into public.sources(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
 ('BCB_SELIC_SGS','Banco Central do Brasil — Meta Selic (SGS série 432)','economic_indicator','https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom','public_api','public_allowed',5,'daily',false,'Fonte oficial aberta. Série 432 representa meta Selic em percentual ao ano. Respeitar filtros e limites documentados da API; ativar conector após teste de endpoint e licença.'),
 ('FGV_INCC_M','FGV IBRE — INCC-M','economic_indicator','https://portal.fgv.br/noticias/incc-m-2026','public_web','to_review',5,'monthly',false,'Indicador nacional de custo da construção residencial, com abrangência geográfica de sete capitais; não é índice específico da Paraíba. Usar somente como contexto macro, preservando metodologia e período de coleta.'),
 ('SINDUSCON_PB_CUB','Sinduscon-PB — CUB/m² e indicadores de construção','economic_indicator','https://sindusconjp.com.br/pesquisas-e-indices/','public_web','to_review',5,'monthly',false,'Fonte estadual de CUB-PB e indicadores de preço da construção. Confirmar padrão, desoneração, norma, mês de referência e comparabilidade entre séries antes de automatizar.'),
 ('IBGE_IPCA_SIDRA','IBGE — IPCA / SIDRA','economic_indicator','https://sidra.ibge.gov.br/','public_api','public_allowed',5,'monthly',false,'Fonte oficial de estatísticas de inflação. Registrar série, tabela, abrangência geográfica e período de referência; não confundir índice nacional com variação municipal.'),
 ('ABECIP_SBPE','ABECIP — estatísticas de financiamento imobiliário SBPE','market_index','https://abecip.org.br/financiamento-imobiliario','public_web','to_review',4,'monthly',false,'Séries públicas de unidades e valores financiados com recursos SBPE. Distinguir aquisição de imóveis novos/usados e construção; indicador nacional, não vendas do Radar por município.'),
 ('FIPEZAP_RESIDENTIAL','FipeZAP / Fipe — índice de preços anunciados residenciais','market_index','https://www.fipe.org.br/pt-br/indices/fipezap/','public_web','to_review',4,'monthly',false,'Índice baseado em anúncios, não em transações concluídas. Cobertura varia por cidade; usar somente cidades efetivamente cobertas, sem extrapolar para municípios sem série.')
on conflict (code) do update set name=excluded.name,category=excluded.category,base_url=excluded.base_url,
 access_method=excluded.access_method,permission_status=excluded.permission_status,reliability_level=excluded.reliability_level,
 default_frequency=excluded.default_frequency,is_active=excluded.is_active,notes=excluded.notes,updated_at=now();

update public.market_indicators mi set source_id=s.id
from public.sources s
where (mi.code='SELIC_META' and s.code='BCB_SELIC_SGS')
   or (mi.code='INCC_M' and s.code='FGV_INCC_M')
   or (mi.code='CUB_PB' and s.code='SINDUSCON_PB_CUB')
   or (mi.code='IPCA' and s.code='IBGE_IPCA_SIDRA')
   or (mi.code='SBPE_FINANCING' and s.code='ABECIP_SBPE')
   or (mi.code='FIPEZAP_SALE' and s.code='FIPEZAP_RESIDENTIAL');
