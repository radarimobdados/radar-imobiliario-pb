-- Reprodutibilidade da rodada de fontes de construtoras e imobiliárias (13/12/2026)
-- Todas as fontes permanecem desativadas e em revisão de permissões.
insert into public.sources(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('WANDERLEY_CONSTRUCOES_WEB','Wanderley Construções — empreendimentos em Campina Grande','developer_website','https://wanderleyconstrucoes.com.br/','public_web','to_review',5,'weekly',false,'Site oficial apresenta lançamentos e obras; não prova estoque atual.'),
('BIOCASA_LANCAMENTOS_JP','BIOCASA Imob — catálogo de lançamentos João Pessoa','commercial_listing','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','public_web','to_review',3,'weekly',false,'Portal declara 60 lançamentos; anúncios sujeitos a confirmação com incorporadoras.'),
('MH_CONSTRUTORA_CG','MH Construtora e Incorporadora — Campina Grande','developer_website','https://mhconstrutora.com.br/','public_web','to_review',4,'weekly',false,'Domínio e portfólio requerem validação independente.'),
('PLANTA_CONSTRUTORA_CG','Planta Construtora — Campina Grande','developer_website','https://plantaconstrutora.com.br/','public_web','to_review',4,'weekly',false,'Domínio e portfólio requerem validação independente.'),
('NORDESTE_INCORPORACOES_JP','Nordeste Incorporações — João Pessoa','developer_website','https://nordesteincorporacoes.com.br/','public_web','to_review',4,'weekly',false,'Domínio e portfólio requerem validação independente.'),
('PORTOMAR_JP','Portomar Construtora — João Pessoa','developer_website','https://portomar.com.br/','public_web','to_review',4,'weekly',false,'Domínio e portfólio requerem validação independente.'),
('MGA_CONSTRUCOES_JP','MGA Construções — João Pessoa','developer_website','https://mgaconstrucoes.com.br/','public_web','to_review',4,'weekly',false,'Domínio e portfólio requerem validação independente.'),
('TROPICAL_CONSTRUTORA_JP','Construtora Tropical — João Pessoa','developer_website','https://construtoratropical.com.br/','public_web','to_review',4,'weekly',false,'Domínio e portfólio requerem validação independente.')
on conflict(code) do nothing;

with item(source_code,external_id,candidate_name,municipality,neighborhood,source_url,details) as (values
('WANDERLEY_CONSTRUCOES_WEB','lets-bela-vista','Let’s Bela Vista','Campina Grande','Bela Vista','https://wanderleyconstrucoes.com.br/','Site oficial: lançamento; 2 quartos e 1 vaga.'),
('WANDERLEY_CONSTRUCOES_WEB','celebra-liberdade','Celebra Liberdade','Campina Grande','Liberdade','https://wanderleyconstrucoes.com.br/','Site oficial: lançamento; 2 quartos e 1 vaga.'),
('WANDERLEY_CONSTRUCOES_WEB','lets-catole','Let’s Catolé','Campina Grande','Catolé','https://wanderleyconstrucoes.com.br/','Site oficial: lançamento; 2 quartos e 1 vaga.'),
('WANDERLEY_CONSTRUCOES_WEB','arben-residencial','Arben Residencial','Campina Grande',null,'https://wanderleyconstrucoes.com.br/','Listado na seção de obras; status comercial atual pendente.'),
('MH_CONSTRUTORA_CG','mirante-golden','Mirante Golden Residence','Campina Grande','Mirante','https://mhconstrutora.com.br/','Atribuição à MH ainda precisa confirmação em fonte primária e registro.'),
('PLANTA_CONSTRUTORA_CG','uni-501','UNI 501','Campina Grande','Jardim Tavares','https://plantaconstrutora.com.br/','Projeto divulgado em Jardim Tavares; endereço citado Rua Arquilino de Souza Guimarães, 501.'),
('PLANTA_CONSTRUTORA_CG','noz-catole','Nóz','Campina Grande','Catolé','https://plantaconstrutora.com.br/','Projeto divulgado na Rua Aluísio Cunha Lima, 535; deduplicar com outras vitrines.'),
('BIOCASA_LANCAMENTOS_JP','oikos-bessa','Oikos Bessa','João Pessoa','Bessa','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','A partir de R$ 251.991; 21–30 m²; 1 dormitório; entrega anunciada dez/2028.'),
('BIOCASA_LANCAMENTOS_JP','lumiere-bessa','Lumière Bessa','João Pessoa','Bessa','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','A partir de R$ 318.041; 22–23 m²; 1 dormitório; entrega anunciada nov/2029.'),
('BIOCASA_LANCAMENTOS_JP','elevare-altiplano','Elevare Altiplano','João Pessoa','Altiplano Cabo Branco','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','A partir de R$ 1.475.400; 125–350 m²; 3–4 dormitórios; entrega anunciada dez/2031.'),
('BIOCASA_LANCAMENTOS_JP','vicenzo-cabo-branco','Vicenzo Residencial','João Pessoa','Cabo Branco','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','A partir de R$ 609.475; 48–123 m²; 2–3 dormitórios; entrega anunciada dez/2029.'),
('BIOCASA_LANCAMENTOS_JP','velaris-bessa','Velaris','João Pessoa','Bessa','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','A partir de R$ 299.012; 22–63 m²; 1–2 dormitórios; entrega anunciada jun/2030.'),
('BIOCASA_LANCAMENTOS_JP','ciel-domo','Ciel Domo','João Pessoa','Jardim Oceania','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','Preço sob consulta; 51–69 m²; 2–3 dormitórios; entrega anunciada jan/2027.'),
('BIOCASA_LANCAMENTOS_JP','eloy-residence','Eloy Residence','João Pessoa','Bancários','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','A partir de R$ 337.200; 55–89 m²; 2–3 dormitórios; entrega anunciada jan/2029.'),
('BIOCASA_LANCAMENTOS_JP','sama-poesia','Samá Poesia','João Pessoa','Bessa','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','A partir de R$ 676.784; 75 m²; 3 dormitórios; entrega anunciada dez/2027.'),
('BIOCASA_LANCAMENTOS_JP','hausen-mares','Hausen Mares','João Pessoa','Bessa','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB','A partir de R$ 642.593; 73–115 m²; 2–3 dormitórios; entrega anunciada jun/2028.')
), raw_insert as (
 insert into public.raw_records(source_id,external_id,record_type,source_url,payload,payload_hash,processing_status)
 select s.id,i.external_id,'public_listing_snapshot',i.source_url,
 jsonb_build_object('candidate_name',i.candidate_name,'municipality',i.municipality,'neighborhood',i.neighborhood,'source_details',i.details,'capture_date','2026-12-13','verification_note','Snapshot público; não comprova estoque ou preço de unidade específica.'),
 md5(s.code||':'||i.external_id),'processed'
 from item i join public.sources s on s.code=i.source_code
 where not exists(select 1 from public.raw_records r where r.source_id=s.id and r.external_id=i.external_id)
 returning id,source_id,external_id,payload,source_url
), candidate_insert as (
 insert into public.discovery_candidates(candidate_type,source_id,raw_record_id,external_id,candidate_name,municipality_id,candidate_payload,review_status,review_notes)
 select 'development',r.source_id,r.id,r.external_id,r.payload->>'candidate_name',
 case r.payload->>'municipality' when 'João Pessoa' then '31440c3f-143d-4c5a-8be5-3f2bd979cdae'::uuid when 'Campina Grande' then '45df6a68-4a4f-4f7d-8ce9-06613bb61d8b'::uuid end,
 r.payload,'needs_review','Candidato de portfólio ou vitrine pública; revisar duplicidade, incorporador, endereço, registro de incorporação, licenças e disponibilidade.'
 from raw_insert r
 where not exists(select 1 from public.discovery_candidates c where c.source_id=r.source_id and c.external_id=r.external_id)
 returning raw_record_id
)
insert into public.evidence(source_id,raw_record_id,evidence_type,title,source_url,verification_status,metadata)
select r.source_id,r.id,case when s.category='developer_website' then 'official_developer_portfolio_snapshot' else 'commercial_listing_snapshot' end,
r.payload->>'candidate_name',r.source_url,'unverified',
jsonb_build_object('capture_date','2026-12-13','availability_verified',false,'price_is_unit_quote',false,'notes','Snapshot público; necessita validação independente.')
from public.raw_records r join public.sources s on s.id=r.source_id
where s.code in ('WANDERLEY_CONSTRUCOES_WEB','BIOCASA_LANCAMENTOS_JP','MH_CONSTRUTORA_CG','PLANTA_CONSTRUTORA_CG','NORDESTE_INCORPORACOES_JP','PORTOMAR_JP','MGA_CONSTRUCOES_JP','TROPICAL_CONSTRUTORA_JP')
and r.record_type='public_listing_snapshot'
and not exists(select 1 from public.evidence e where e.raw_record_id=r.id);
