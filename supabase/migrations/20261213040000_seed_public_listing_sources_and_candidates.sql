-- Idempotent catalog registration for the public sources used in the December 2026 data review.
insert into public.sources(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('VIEIRA_SILVA_IMOB_WEB','Vieira & Silva Imobiliária — lançamentos e anúncios novos','market_discovery','https://imobvieiraesilva.com.br/','public_website','to_review',2,'weekly',false,'Anúncios de imóveis novos em Campina Grande. Preços são snapshots de anúncio, não ofertas ao vivo; termos e automação pendentes.'),
('COLINAS_ENGENHARIA_WEB','Colinas Engenharia — portfólio de lançamentos','developer_website','https://colinasengenharia.com.br/empreendimentos-lancamentos/','public_website','to_review',3,'weekly',false,'Portfólio institucional de projetos em Patos e Campina Grande; automação pendente.'),
('GRUVIA_PB_CITY_INTELLIGENCE','Gruvia — indicadores municipais de obras e mercado','market_index','https://gruvia.com.br/sobre','public_website','to_review',3,'monthly',false,'Fonte secundária agregada. Combina registros oficiais e métodos próprios; obras declaradas podem conter atrasos/erros; preço financiado é apenas crédito popular. Sem automação até validar termos/parser.')
on conflict(code) do update set name=excluded.name,notes=excluded.notes,updated_at=now();

-- Preserve broker-reported prices and delivery dates as claims, not verified stock.
update public.discovery_candidates c
set candidate_payload=c.candidate_payload || v.patch,
    review_notes=concat_ws(' | ',nullif(c.review_notes,''),'Preço/entrega divulgados em página pública de corretor; fotografia em 2026-12-12; confirmar disponibilidade e entrega.')
from (values
('Prestige Residence',jsonb_build_object('advertised_price_from_brl',191600,'expected_delivery','2026-09','price_status','advertised_by_broker','observed_on','2026-12-12','status_note','Entrega estimada já vencida; verificar conclusão e estoque novo.')),
('Trend Residence',jsonb_build_object('advertised_price_from_brl',265411.75,'expected_delivery','2027-12','price_status','advertised_by_broker','observed_on','2026-12-12')),
('Nóz',jsonb_build_object('advertised_price_from_brl',321844,'expected_delivery','2027-12','price_status','advertised_by_broker','observed_on','2026-12-12')),
('Neo Partner Flats',jsonb_build_object('advertised_price_from_brl',160860,'expected_delivery','2028-12','price_status','advertised_by_broker','observed_on','2026-12-12')),
('Concept Garden',jsonb_build_object('advertised_price_from_brl',161524,'expected_delivery','2029-12','price_status','advertised_by_broker','observed_on','2026-12-12','property_type','unclear'))
) v(nm,patch)
where c.candidate_name=v.nm and c.source_id=(select id from public.sources where code='FABRICIO_PEREIRA_WEB');

-- New candidate rows are intentionally kept in needs_review; raw snapshots/evidence are stored separately.
insert into public.discovery_candidates(candidate_type,source_id,external_id,candidate_name,municipality_id,candidate_payload,review_status,review_notes)
select 'development',s.id,v.ext,v.nm,m.id,v.payload,'needs_review','Candidato extraído de anúncio público; preço/estoque/regularidade precisam ser confirmados antes de publicar.'
from (values
('VIEIRA_SILVA_IMOB_WEB','779536','Mirante da Serra','Campina Grande','Dinamérica','https://imobvieiraesilva.com.br/imovel/apartamento-a-venda-no-dinamerica-campina-grande-779536-e36521e0',211490,230000,43,2,'2028-12-30','Lançamento'),
('VIEIRA_SILVA_IMOB_WEB','533855','Reserva Jardins','Campina Grande','Portal Sudoeste','https://imobvieiraesilva.com.br/imovel/apartamento-a-venda-no-portal-sudoeste-campina-grande-533855-e36521e0',171490,174502,43.31,2,'2027-04-30','Em construção'),
('VIEIRA_SILVA_IMOB_WEB','639225','Vista Catole','Campina Grande','Catolé','https://imobvieiraesilva.com.br/imovel/apartamento-a-venda-no-catole-campina-grande-639225-e36521e0',300990,498490,66.4,3,'2029-04-30','Em construção'),
('VIEIRA_SILVA_IMOB_WEB','628475','Lets Catole','Campina Grande','Catolé','https://imobvieiraesilva.com.br/imovel/apartamento-a-venda-no-catole-campina-grande-628475-e36521e0',200000,222000,40.93,2,'2027-12-30','Lançamento'),
('VIEIRA_SILVA_IMOB_WEB','561528','Viva Bela Vista','Campina Grande','Bela Vista','https://imobvieiraesilva.com.br/imovel/apartamento-a-venda-em-campina-grande-pb-561528-e36521e0',168900,193000,40.53,2,'2027-10-30','Lançamento')
) v(src,ext,nm,city,hood,url,pmin,pmax,area,beds,delivery,stage)
join public.sources s on s.code=v.src join public.municipalities m on m.name=v.city
where not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_id=v.ext);

insert into public.discovery_candidates(candidate_type,source_id,external_id,candidate_name,municipality_id,candidate_payload,review_status,review_notes)
select 'development',s.id,v.ext,v.nm,m.id,v.payload,'needs_review','Portfólio institucional público; registro e status comercial precisam de validação documental.'
from (values
('colinas-oliveiras','Terraço das Oliveiras','Patos','Jardim Floresta','https://colinasengenharia.com.br/empreendimentos-lancamentos/',jsonb_build_object('registry_reference','R-3-72861','address_hint','Bairro do Português, Patos-PB','sales_open',true,'price_status','not_published')),
('colinas-mirante-serra','Mirante da Serra','Patos','Dinamérica','https://colinasengenharia.com.br/empreendimentos-lancamentos/',jsonb_build_object('registry_reference','R-3-193407','address_hint','Rua Maria da Guia Pires Pina, 448, Dinamérica, Patos-PB','sales_open',true,'price_status','not_published')),
('colinas-camelias','Terraço das Camélias','Patos','Jardim Floresta','https://colinasengenharia.com.br/empreendimentos-lancamentos/',jsonb_build_object('registry_reference','R-3-72.861','bedrooms',2,'features',jsonb_build_array('suíte','varanda','opção com terraço'),'sales_open',true,'price_status','not_published')),
('colinas-lavandas','Jardins das Lavandas','Patos','Bento','https://colinasengenharia.com.br/empreendimentos-lancamentos/',jsonb_build_object('registry_reference','R-2-188.504','bedrooms',2,'features',jsonb_build_array('varanda','lazer'),'sales_open',true,'price_status','not_published')),
('colinas-azaleias','Jardins das Azaleias','Patos','Bento','https://colinasengenharia.com.br/empreendimentos-lancamentos/',jsonb_build_object('registry_reference','R-3-188.505','bedrooms',2,'features',jsonb_build_array('varanda','lazer','piscina'),'sales_open',true,'price_status','not_published')),
('colinas-mirante-vale','Mirante do Vale','Campina Grande','Dinamérica','https://colinasengenharia.com.br/empreendimentos-lancamentos/',jsonb_build_object('registry_reference','R-8-117.931','bedrooms',2,'cehap_partnership',true,'state_subsidy_up_to_brl',28000,'price_status','not_published'))
) v(ext,nm,city,hood,url,payload)
join public.sources s on s.code='COLINAS_ENGENHARIA_WEB' join public.municipalities m on m.name=v.city
where not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_id=v.ext);
