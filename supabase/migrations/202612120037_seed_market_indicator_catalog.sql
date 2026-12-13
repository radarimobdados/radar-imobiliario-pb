insert into public.market_indicators(code,name,category,unit,provider,frequency,description)
values
 ('SELIC_META','Taxa Selic — meta','interest_rate','percent_per_year','Banco Central do Brasil','daily','Taxa básica de juros de referência nacional. Registrar cada observação com data efetiva e fonte oficial; não inferir taxas locais.'),
 ('INCC_M','Índice Nacional de Custo da Construção — M','construction_cost','index_points','FGV IBRE','monthly','Índice de custos da construção civil. Usar série e metodologia oficiais, preservando período de referência e data de publicação.'),
 ('CUB_PB','Custo Unitário Básico da Construção — Paraíba','construction_cost','BRL_per_m2','Sinduscon-PB','monthly','Indicador estadual de custo unitário da construção. Registrar padrão/projeto de referência em metadata quando a fonte publicar desagregação.'),
 ('IPCA','Índice Nacional de Preços ao Consumidor Amplo','inflation','index_points','IBGE','monthly','Indicador oficial de inflação nacional, útil como contexto macroeconômico.'),
 ('SBPE_FINANCING','Crédito imobiliário SBPE','credit','BRL','ABECIP / Banco Central do Brasil','monthly','Indicador de concessões/financiamento imobiliário. Especificar métrica e período no reference_period e metadata.'),
 ('FIPEZAP_SALE','Índice FipeZAP de venda residencial','transactions','index_points','FipeZAP','monthly','Indicador de preços anunciados residenciais. Tratar como preço pedido, não preço efetivo de transação nem estoque confirmado.')
on conflict (code) do update set name=excluded.name,category=excluded.category,unit=excluded.unit,
 provider=excluded.provider,frequency=excluded.frequency,description=excluded.description,updated_at=now();
