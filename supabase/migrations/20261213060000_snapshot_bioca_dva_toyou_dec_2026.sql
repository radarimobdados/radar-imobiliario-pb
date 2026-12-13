
with snapshots(code,external_id,record_type,url,payload) as (values
('BIOCASA_JP_WEB','biocasa-jp-catalog-2026-12-13','portal_catalog_snapshot','https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&faixa=-1000000',
jsonb_build_object('municipality','João Pessoa','filtered_listings',49,'page_count',2,'sample_listings',jsonb_build_array(
jsonb_build_object('name','Oikos Bessa','starting_price_brl',251991,'area_m2','21-30','bedrooms','1','delivery','2028-12-01'),
jsonb_build_object('name','Lumière Bessa','starting_price_brl',318041,'area_m2','22-23','bedrooms','1','delivery','2029-11-30'),
jsonb_build_object('name','Vicenzo Residencial','starting_price_brl',609475,'area_m2','48-123','bedrooms','2-3','delivery','2029-12-20'),
jsonb_build_object('name','Velaris','starting_price_brl',299012,'area_m2','22-63','bedrooms','1-2','delivery','2030-06-30'),
jsonb_build_object('name','Canoa','starting_price_brl',370779,'area_m2','20-34','bedrooms','1','delivery','2029-06-30'),
jsonb_build_object('name','Oásis Urban Design','starting_price_brl',700003,'area_m2','38-132','bedrooms','1-2','delivery','2030-03-31'),
jsonb_build_object('name','Eloy Residence','starting_price_brl',337200,'area_m2','55-89','bedrooms','2-3','delivery','2029-01-31'),
jsonb_build_object('name','Samá Poesia','starting_price_brl',676784,'area_m2','75','bedrooms','3','delivery','2027-12-31'),
jsonb_build_object('name','Hausen Mares','starting_price_brl',642593,'area_m2','73-115','bedrooms','2-3','delivery','2028-06-30')),
'capture_date','2026-12-13','limitations','Preço inicial de portal; não é cotação de unidade, disponibilidade ou confirmação do incorporador.')),
('DVA_CONSTRUTORA_WEB','dva-portfolio-2026-12-13','official_portfolio_snapshot','https://www.dvaconstrutora.com.br/',
jsonb_build_object('declared_portfolio_totals',jsonb_build_object('delivered',11,'ongoing_or_launches',7,'portfolio_total',18),
'projects',jsonb_build_array(
jsonb_build_object('name','DVA Bayeux Residence Club','municipality','Bayeux','neighborhood','Centro','declared_status','Lançamento / em breve','declared_units',96),
jsonb_build_object('name','DVA Cristo Redentor Residence Club','municipality','João Pessoa','neighborhood','Cristo Redentor','declared_status','Lançamento / fundação'),
jsonb_build_object('name','DVA Home Lux','municipality','João Pessoa','neighborhood','Tambauzinho','declared_status','Lançamento / acabamento'),
jsonb_build_object('name','DVA Camboinha Residence Club','municipality','Cabedelo','neighborhood','Camboinha','declared_status','Lançamento / estrutura'),
jsonb_build_object('name','DVA Paradiso Resort Club','municipality','Cabedelo','neighborhood','Recanto do Poço','declared_status','Lançamento / em breve')),
'capture_date','2026-12-13','limitations','Dados declarados no site institucional; números globais de portfólio não foram auditados. Cabedelo fora das cinco cidades-alvo.')),
('TOYOU_JP','toyou-listings-2026-12-13','broker_catalog_snapshot','https://www.toyouimobiliaria.com.br/lancamentos',
jsonb_build_object('municipality','João Pessoa e Cabedelo','declared_listing_count',27,
'sample_listings',jsonb_build_array(
jsonb_build_object('name','Vertus Fascinna','municipality','João Pessoa','neighborhood','Jardim Oceania','availability_claim','42 unidades','starting_price_brl',873238,'delivery','2031-08'),
jsonb_build_object('name','Artus Vivence','municipality','João Pessoa','neighborhood','Cabo Branco','availability_claim','20 unidades','starting_price_brl',2430938,'delivery','2027-11'),
jsonb_build_object('name','Artus Blanc','municipality','João Pessoa','neighborhood','Altiplano','availability_claim','34 unidades','starting_price_brl',1720073,'delivery','2030-02'),
jsonb_build_object('name','Wind','municipality','João Pessoa','neighborhood','Manaíra','availability_claim','12 unidades','starting_price_brl',598000,'delivery','2027-04'),
jsonb_build_object('name','The Diamond','municipality','João Pessoa','neighborhood','Cabo Branco','availability_claim','57 unidades','starting_price_brl',626000,'delivery','2030-12')),
'capture_date','2026-12-13','limitations','Contagem, preços e disponibilidade são declarações de imobiliária e precisam de confirmação com incorporadora/unidade.'))
), inserted as (
 insert into public.raw_records(source_id,external_id,record_type,source_url,payload,payload_hash,processing_status)
 select s.id,x.external_id,x.record_type,x.url,x.payload,md5(x.code||':'||x.external_id||':2026-12-13'),'processed'
 from snapshots x join public.sources s on s.code=x.code
 where not exists(select 1 from public.raw_records r where r.source_id=s.id and r.external_id=x.external_id)
 returning id,source_id,external_id,record_type,source_url,payload
)
insert into public.evidence(source_id,raw_record_id,evidence_type,title,source_url,verification_status,metadata)
select i.source_id,i.id,i.record_type,i.external_id,i.source_url,'unverified',
jsonb_build_object('capture_date','2026-12-13','verification_note','Snapshot de portal/site; declarações não equivalem a estoque ou cotação confirmada.')
from inserted i
where not exists(select 1 from public.evidence e where e.raw_record_id=i.id);
