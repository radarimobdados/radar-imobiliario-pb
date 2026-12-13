-- Curated discovery leads captured from publicly accessible commercial and secondary pages.
-- These remain needs_review and must not be displayed as verified developments or stock.
with leads as (
 select * from (values
 ('fp-cg-prestige-residence','Prestige Residence','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Jardim Paulistano','Lançamento; em construção; previsão dez/2026; preço anunciado R$ 191.600,00.'),
 ('fp-cg-trend-residence','Trend Residence','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Sandra Cavalcante','Lançamento; em construção; previsão dez/2027; preço anunciado R$ 265.411,75.'),
 ('fp-cg-noz','Nóz','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Catolé','Lançamento; em construção; previsão dez/2027; preço anunciado R$ 321.844,00.'),
 ('fp-cg-leidson-farias','Residencial Leidson Farias','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Jardim Tavares','Lançamento; em construção; previsão jun/2028; preço anunciado R$ 883.870,00.'),
 ('fp-cg-neo-partner-flats','Neo Partner Flats','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Mirante','Lançamento; em construção; previsão dez/2028; preço anunciado R$ 160.860,00.'),
 ('fp-cg-concept-garden','Concept Garden','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Itararé','Lançamento; em construção; previsão dez/2029; preço anunciado R$ 161.524,00.'),
 ('fp-cg-san-gardeno','San Gardeno Residence','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Mirante','Lançamento; em construção; previsão set/2025; preço anunciado R$ 364.545,00.'),
 ('fp-cg-sirius','Sirius Residence','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Catolé','Lançamento; em construção; previsão dez/2025; preço anunciado R$ 214.900,00.'),
 ('fp-cg-mansoes-mirante','Mansões Mirante','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Mirante','Lançamento; em construção; previsão dez/2025; preço anunciado R$ 2.204.425,00.'),
 ('fp-cg-dreams-itarare','Residencial Dreams Itararé','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Itararé','Últimas unidades; em construção; previsão dez/2025; preço anunciado R$ 199.700,00.'),
 ('fp-cg-uni-501','Uni 501','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Jardim Tavares','Pronto para morar; página informa previsão dez/2025; preço anunciado R$ 481.323,00.'),
 ('fp-cg-nexus','Nexus Residence','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Catolé','Lançamento; em construção; previsão jun/2026; preço anunciado R$ 467.315,44.'),
 ('fp-cg-zuhaus','Zuhaus Club Residence','FABRICIO_PEREIRA_WEB','https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios','Campina Grande','Sandra Cavalcante','Lançamento; em construção; previsão set/2026; preço anunciado R$ 389.640,00.'),
 ('wanderley-cg-lets-bela-vista','Let’s Bela Vista','WANDERLEY_CONSTRUCOES_WEB','https://wanderleyconstrucoes.com.br/','Campina Grande','Bela Vista','Página oficial da construtora classifica como lançamento; 2 quartos; 1 vaga.'),
 ('wanderley-cg-celebra-liberdade','Celebra Liberdade','WANDERLEY_CONSTRUCOES_WEB','https://wanderleyconstrucoes.com.br/','Campina Grande','Liberdade','Página oficial da construtora classifica como lançamento; 2 quartos; 1 vaga.'),
 ('wanderley-cg-lets-catole','Let’s Catolé','WANDERLEY_CONSTRUCOES_WEB','https://wanderleyconstrucoes.com.br/','Campina Grande','Catolé','Página oficial da construtora classifica como lançamento; 2 quartos; 1 vaga.'),
 ('sr-cnpj-ipanema-residence','Ipanema Residence','SANTA_RITA_CNPJ_DISCOVERY','https://cnpjdados.com/empresas/pb/santa-rita/incorporadoras','Santa Rita','Loteamento Nice','Nome empresarial/cadastral secundário associado a incorporadora e endereço local; não comprova projeto, licença ou obra.'),
 ('sr-cnpj-residencial-rubi','Residencial Rubi','SANTA_RITA_CNPJ_DISCOVERY','https://cnpjdados.com/empresas/pb/santa-rita/incorporadoras','Santa Rita','Conjunto Eytel Santiago','Nome empresarial/cadastral secundário associado a incorporadora e endereço local; não comprova projeto, licença ou obra.'),
 ('sr-cnpj-plano-de-vida-lote-1226','Santa Rita Lote 1226','SANTA_RITA_CNPJ_DISCOVERY','https://cnpjdados.com/empresas/pb/santa-rita/incorporadoras','Santa Rita','Portal de Tibiri','Nome cadastral relacionado a loteamento em Santa Rita; pista secundária, não comprova novo estoque disponível.'),
 ('patos-residencial-ysis','Residencial Ysis','PATOS_ONLINE_MERCADO','https://www.patosonline.com/noticia/269209/patosonline-visita-obras-do-residencial-ysis-novo-empreendimento-da-souza-e-araujo-incorporadora-em-patos','Patos','Luar de Angelita','Reportagem visitou o canteiro e identificou Souza e Araújo Incorporadora; evidência jornalística de obra em 06/10/2025, precisa atualização e validação documental.')
 ) as t(external_id,candidate_name,source_code,source_url,city,neighborhood,details)
),
resolved as (
 select l.*,s.id as source_id,m.id as municipality_id
 from leads l join public.sources s on s.code=l.source_code
 join public.municipalities m on m.name=l.city
),
raw_ins as (
 insert into public.raw_records(source_id,external_id,record_type,source_url,payload,payload_hash,captured_at,processing_status)
 select r.source_id,r.external_id,'public_discovery_lead',r.source_url,
 jsonb_build_object('name',r.candidate_name,'municipality',r.city,'neighborhood',r.neighborhood,'details',r.details,'captured_at','2026-12-13'),
 md5(jsonb_build_object('name',r.candidate_name,'municipality',r.city,'neighborhood',r.neighborhood,'details',r.details)::text),now(),'processed'
 from resolved r where not exists(select 1 from public.raw_records x where x.source_id=r.source_id and x.external_id=r.external_id)
 returning id,source_id,external_id
),
all_raw as (
 select id,source_id,external_id from raw_ins
 union all
 select x.id,x.source_id,x.external_id from public.raw_records x join resolved r on r.source_id=x.source_id and r.external_id=x.external_id
)
insert into public.discovery_candidates(candidate_type,source_id,raw_record_id,external_id,candidate_name,municipality_id,candidate_payload,review_status,review_notes)
select case when r.city='Santa Rita' then 'other' else 'development' end,r.source_id,ar.id,r.external_id,r.candidate_name,r.municipality_id,
jsonb_build_object('source_url',r.source_url,'neighborhood',r.neighborhood,'source_claim',r.details,'capture_date','2026-12-13','classification','discovery_lead','not_verified','Não é confirmação de licença, obra, incorporação, estoque ou preço atual.'),
'needs_review',r.details
from resolved r join all_raw ar on ar.source_id=r.source_id and ar.external_id=r.external_id
on conflict(source_id,external_id) do update set raw_record_id=excluded.raw_record_id,candidate_name=excluded.candidate_name,candidate_payload=excluded.candidate_payload,review_notes=excluded.review_notes;
