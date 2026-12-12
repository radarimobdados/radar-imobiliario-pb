-- Additional João Pessoa development leads from a current broker listing; all remain unverified.
with src as (
  select id from public.sources where code='BIOCASA_JP_WEB'
), mun as (
  select id from public.municipalities where ibge_code='2507507'
), leads(external_id,candidate_name,neighborhood,area_hint,bedrooms_hint,delivery_hint) as (
  values ('eloy-residence','Eloy Residence','Bancários','55 a 89 m²','2 a 3','2029-01-31'),
('sama-poesia','Samá Poesia','Bessa','75 m²','3','2027-12-31'),
('hausen-mares','Hausen Mares','Bessa','73 a 115 m²','2 a 3','2028-06-30'),
('versa','Versa','Bessa','21 m²','1','2028-11-28'),
('burj-lavie','Burj Lavie','Tambauzinho','50 m²','2','2027-03-28'),
('hampton-park','Hampton Park','Jardim Oceania','63 a 80 m²','2 a 3','2027-08-31'),
('omni-life-health','Omni Life & Health','Manaíra','69 a 78 m²','2','2027-05-28'),
('arya-living','Arya Living','Cabo Branco','21 a 94 m²','1','2031-01-31'),
('elevatto-bessa','Elevatto Bessa','Bessa','64 a 234 m²','2 a 3','2030-10-31'),
('ciel-garden','Ciel Garden','Aeroclube','53 a 125 m²','2 a 4','2027-07-28'),
('malama-seixas','Mãlama Seixas','Ponta do Seixas','23 a 130 m²','1 a 3','2031-01-31'),
('loop-manaira','Loop','Manaíra','54 a 64 m²','1','2030-03-01'),
('enseada-isidro-gomes','Enseada Isidro Gomes','Bessa','24 a 155 m²','1 a 2','2030-06-01'),
('get-for-you','Get For You','Jardim Oceania','18 a 30 m²','1','2027-07-30'),
('get-running','Get Running','Jardim Oceania','18 a 28 m²','1','2028-12-30'),
('get-summer','Get Summer','Cabo Branco','18 a 83 m²','1','2028-12-31'),
('get-like','Get Like','Cabo Branco','20 a 70 m²','1 a 2','2029-07-30'),
('soneto','Soneto','Tambaú','65 a 168 m²','2 a 3','2028-08-31'),
('maison-du-parc','Maison Du Parc','Jardim Oceania','79 a 96 m²','3','2027-01-28'),
('my-way','My Way','Jardim Oceania','22 a 64 m²','1 a 2','2027-12-28'),
('sonhare-bessa','Sonhare Bessa','Bessa','53 m²','2','2027-12-31'),
('del-sun','Del Sun','Bessa','120 m²','3','2027-06-30'),
('uniq-stay','Uniq Stay','Cabo Branco','22 a 30 m²','1','2028-12-31'),
('nakhon-manaira','Nakhon Manaíra','Manaíra','35 a 57 m²','1 a 2','2029-05-31'),
('casa-altiplano','Casa Altiplano','Altiplano Cabo Branco','36 a 61 m²','1 a 2','2029-12-31'),
('eco-pulse','Eco Pulse','Miramar','27 a 40 m²','1','2029-08-31'),
('eco-aeropark','Eco Aeropark','Aeroclube','84 a 144 m²','3','2029-11-28'),
('jangada','Jangada','Cabo Branco','60 m²','1','2026-12-30'),
('moss','Moss','Cabo Branco','20 a 42 m²','1','2029-09-30'),
('hits-urban-design','Hits Urban Design','Altiplano Cabo Branco','25 a 41 m²','1','2030-02-28'),
('arte-urban-design','Arte Urban Design','Altiplano Cabo Branco','66 a 93 m²','2 a 3','2030-02-28'),
('caribe-urban-design','Caribe Urban Design','Jardim Oceania','39 a 146 m²','1 a 2','2028-01-30'),
('akua-urban-design','Akua Urban Design','Bessa','23 a 24 m²','1','2026-12-30'),
('chanceler-rolim','Chanceler Rolim','Bessa','28 a 35 m²','1','2027-07-31')
)
insert into public.discovery_candidates
(candidate_type,source_id,external_id,candidate_name,municipality_id,candidate_payload,review_status)
select
  'development',src.id,'biocasa_jp_'||leads.external_id,leads.candidate_name,mun.id,
  jsonb_build_object(
    'source_url','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&estagio=obras&uf=PB',
    'source_type','broker_listing_aggregator',
    'observed_on','2026-12-12',
    'confidence','C',
    'claim_status','listed_as_under_construction_by_broker',
    'neighborhood_hint',leads.neighborhood,
    'private_area_hint',leads.area_hint,
    'bedrooms_hint',leads.bedrooms_hint,
    'delivery_date_hint',leads.delivery_hint,
    'validation_required',jsonb_build_array(
      'confirmar diretamente com incorporadora/construtora',
      'validar nome empresarial e CNPJ na Receita Federal',
      'confirmar estágio e previsão de entrega em fonte primária',
      'confirmar se há unidades novas disponíveis; anúncio não confirma estoque'
    )
  ),
  'needs_review'
from src cross join mun cross join leads
where not exists (
  select 1 from public.discovery_candidates d
  where d.source_id=src.id and d.external_id='biocasa_jp_'||leads.external_id
);
