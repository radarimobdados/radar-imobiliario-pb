insert into public.connector_registry
(code,name,source_id,connector_type,implementation_key,status,schedule_cron,configuration)
select x.code,x.name,s.id,x.connector_type,x.implementation_key,'planned',x.schedule_cron,x.configuration::jsonb
from (values
 ('bcb_selic_meta_sgs','Coletor Meta Selic — Banco Central','BCB_SELIC_SGS','api','radar_worker.market_indicators.bcb_selic_sgs','0 12 * * 1-5','{"series_code":"432","unit":"percent_per_year"}'),
 ('fgv_incc_m','Coletor INCC-M — FGV IBRE','FGV_INCC_M','web_public','radar_worker.market_indicators.fgv_incc_m','0 12 26 * *','{"coverage":"national_seven_capitals","local_proxy":false}'),
 ('sinduscon_pb_cub','Coletor CUB-PB — Sinduscon-PB','SINDUSCON_PB_CUB','web_public','radar_worker.market_indicators.sinduscon_pb_cub','0 12 10 * *','{"coverage":"paraiba","requires_standard_and_deoneration_dimension":true}'),
 ('ibge_ipca_sidra','Coletor IPCA — IBGE SIDRA','IBGE_IPCA_SIDRA','api','radar_worker.market_indicators.ibge_ipca_sidra','0 12 15 * *','{"coverage":"series_dependent","must_store_table_and_variable":true}'),
 ('abecip_sbpe','Coletor financiamento SBPE — ABECIP','ABECIP_SBPE','web_public','radar_worker.market_indicators.abecip_sbpe','0 12 20 * *','{"coverage":"national","separate_new_used_construction":true}'),
 ('fipezap_residential','Coletor FipeZAP residencial — Fipe','FIPEZAP_RESIDENTIAL','web_public','radar_worker.market_indicators.fipezap_residential','0 12 5 * *','{"coverage":"city_dependent","asking_prices_not_transactions":true}')
) as x(code,name,source_code,connector_type,implementation_key,schedule_cron,configuration)
join public.sources s on s.code=x.source_code
on conflict (code) do nothing;
