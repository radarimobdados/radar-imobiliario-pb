-- 20261213041000_radar_seed_cehap_2026_campina_candidate_pipeline.sql
-- Idempotent evidence-backed discovery seed. CEHAP allocation is not public-market stock.
with developers(legal_name,trade_name,cnpj,identity_key,notes) as (
 values
 ('VIVA BELLAGIO EMPREENDIMENTOS IMOBILIÁRIOS SPE LTDA','Viva Bellagio Empreendimentos SPE','61.700.433/0001-44','cnpj:61700433000144','CNPJ cited by CEHAP 2026.'),
 ('CB3 CONSTRUTORA E INCORPORADORA LTDA','CB3 Construtora e Incorporadora','46.254.705/0001-36','cnpj:46254705000136','CNPJ cited by CEHAP 2026.'),
 ('MIRANTE DA SERRA EMPREENDIMENTOS IMOBILIÁRIOS SPE LTDA','Mirante da Serra Empreendimentos SPE','65.355.036/0001-33','cnpj:65355036000133','CNPJ cited by CEHAP 2026.'),
 ('VIBE 02 AM LMF CONSTRUÇÕES SPE LTDA','Vibe 02 AM LMF Construções SPE','59.682.696/0001-26','cnpj:59682696000126','CNPJ cited by CEHAP 2026.'),
 ('MIRANTE DOS BOSQUES EMPREENDIMENTOS IMOBILIÁRIOS SPE LTDA','Mirante dos Bosques Empreendimentos SPE','65.665.454/0001-27','cnpj:65665454000127','CNPJ cited by CEHAP 2026.'),
 ('DIJUAN & ALTHIS CONSTRUÇÕES SPE LTDA','Dijuan & Althis Construções SPE','55.457.227/0001-52','cnpj:55457227000152','CNPJ cited by CEHAP 2026.'),
 ('SMART E ADVICE CONSTRUÇÃO, INCORPORAÇÃO SPE LTDA','Smart e Advice Construção e Incorporação SPE','63.450.735/0001-37','cnpj:63450735000137','CNPJ cited by CEHAP 2026.'),
 ('LET''S CATOLÉ EMPREENDIMENTOS IMOBILIÁRIOS SPE LTDA','Let''s Catolé Empreendimentos SPE','57.523.639/0001-79','cnpj:57523639000179','CNPJ cited by CEHAP 2026.'),
 ('GO BELA VISTA EMPREENDIMENTOS IMOBILIÁRIOS SPE LTDA','Go Bela Vista Empreendimentos SPE','62.648.594/0001-07','cnpj:62648594000107','CNPJ cited by CEHAP 2026.')
),
dev_upsert as (
 insert into public.developers(legal_name,trade_name,cnpj,identity_key,notes)
 select legal_name,trade_name,cnpj,identity_key,notes from developers
 on conflict(identity_key) do update set updated_at=now()
 returning id,cnpj
),
leads(external_key,name,cnpj,address,units,process_no,cehap_status) as (
 values
 ('cehap-2026-00911-vibe-01','Condomínio Residencial Vibe 01','59.666.035/0001-07','Rua Engenheiro Lourival Andrade, 1805, Dinamérica, Campina Grande/PB, CEP 58432-000',216,'CHP-PCR-2026/00911','selected_for_agreement'),
 ('cehap-2026-00925-campina-residence-club-ii','Campina Residence Club II','09.323.098/0001-92','Rua Geógrafo Milton Almeida dos Santos, s/n, Aluízio Campos, Campina Grande/PB, CEP 58412-280',560,'CHP-PCR-2026/00925','selected_for_agreement'),
 ('cehap-2026-00959-viva-bellagio','Viva Bellagio Residence','61.700.433/0001-44','Rua Professor José da Mata Bonfim, 170, Três Irmãs, Campina Grande/PB, CEP 58423-147',80,'CHP-PCR-2026/00959','selected_for_agreement'),
 ('cehap-2026-00994-residencial-dinamerica','Residencial Dinamérica','46.254.705/0001-36','Rua Francisco da Costa Chaves, 183, Santa Cruz, Campina Grande/PB, CEP 58417-075',60,'CHP-PCR-2026/00994','selected_for_agreement'),
 ('cehap-2026-01275-mirante-da-serra','Residencial Mirante da Serra','65.355.036/0001-33','Rua Argemiro Cândido do Nascimento, 551, Dinamérica, Campina Grande/PB, CEP 58432-300',384,'CHP-PCR-2026/01275','term_agreement_published'),
 ('cehap-2026-01290-jardins-da-serra-01','Residencial Jardins da Serra - Módulo 01','09.323.098/0001-92','Rua Projetada, 15, Alvorada, Campina Grande/PB',100,'CHP-PCR-2026/01290','term_agreement_published'),
 ('cehap-2026-00921-vibe-02','Condomínio Residencial Vibe 02','59.682.696/0001-26','Rua Engenheiro Lourival Andrade, 1805, Dinamérica, Campina Grande/PB, CEP 58432-000',216,'CHP-PCR-2026/00921','term_agreement_published'),
 ('cehap-2026-00931-inspire-ii','Inspire Itararé Residence II','33.957.708/0001-94','Rua José Maria Filho, 1129, Jardim Itararé, Campina Grande/PB, CEP 58411-073',256,'CHP-PCR-2026/00931','term_agreement_published'),
 ('cehap-2026-01279-mirante-dos-bosques','Residencial Mirante dos Bosques','65.665.454/0001-27','Rua Argemiro Cândido do Nascimento, 551, Dinamérica, Campina Grande/PB, CEP 58432-300',384,'CHP-PCR-2026/01279','selected_for_agreement'),
 ('cehap-2026-01292-jardins-da-serra-02','Residencial Jardins da Serra - Módulo 02','09.323.098/0001-92','Rua Projetada, 15, Alvorada, Campina Grande/PB',95,'CHP-PCR-2026/01292','selected_for_agreement'),
 ('cehap-2026-01303-living-catole','Residencial Living Catolé','15.674.200/0001-05','Rua Manoel Alves de Oliveira, s/n, Catolé, Campina Grande/PB, CEP 58410-575',160,'CHP-PCR-2026/01303','selected_for_agreement'),
 ('cehap-2026-01150-park-home-santo-antonio','Park Home Santo Antônio','55.457.227/0001-52','Rua Leontina Tavares de Macedo, 40, Monte Castelo, Campina Grande/PB, CEP 58406-870',96,'CHP-PCR-2026/01150','selected_for_agreement'),
 ('cehap-2026-01315-viva-alpha-bellagio','Residencial Viva Alpha Bellagio','15.674.200/0001-05','Rua Maria Pombo de Farias, s/n, Três Irmãs, Campina Grande/PB, CEP 58424-198',224,'CHP-PCR-2026/01315','selected_for_agreement'),
 ('cehap-2026-01314-skyline','Residencial Skyline','63.450.735/0001-37','Rua Genaro Cavalcante Queiroz, s/n, Alto Branco, Campina Grande/PB, CEP 58401-686',92,'CHP-PCR-2026/01314','selected_for_agreement'),
 ('cehap-2026-00954-lets-catole','Residencial Let''s Catolé','57.523.639/0001-79','Rua Fernando Gomes de Araújo, 550, Itararé, Campina Grande/PB, CEP 58411-018',256,'CHP-PCR-2026/00954','selected_for_agreement'),
 ('cehap-2026-00973-go-bela-vista','Residencial Go Bela Vista','62.648.594/0001-07','Rua Cônego Pequeno, 900, Bela Vista, Campina Grande/PB, CEP 58428-740',176,'CHP-PCR-2026/00973','selected_for_agreement')
),
seed as (
 insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_address,source_url,review_status,confidence,raw_claims,proposed_developer_id,reviewer_notes)
 select m.id,s.id,l.external_key,l.name,d.trade_name,l.address,'https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf','needs_validation',92,
 jsonb_build_object('document','CEHAP Chamamento Público 001/2026','cnpj',l.cnpj,'units_declared',l.units,'process_number',l.process_no,'cehap_status',l.cehap_status,'commercial_stock','not_proven','scope_note','Candidate only; CEHAP allocation does not prove general-market availability or broker commission.'),
 d.id,'Fonte oficial CEHAP. Confirmar mercado aberto, canal comercial, preços e estoque antes de publicar.'
 from leads l join public.municipalities m on m.ibge_code='2504009'
 join public.data_sources s on s.name='CEHAP-PB - Homologações de empreendimentos 2026'
 left join public.developers d on regexp_replace(d.cnpj,'[^0-9]','','g')=regexp_replace(l.cnpj,'[^0-9]','','g')
 on conflict(source_id,external_key) do update set last_seen_at=now(),claimed_address=excluded.claimed_address,raw_claims=public.discovery_candidates.raw_claims||excluded.raw_claims
 returning id,candidate_name,raw_claims,proposed_developer_id
)
insert into public.evidence_records(source_id,candidate_id,developer_id,field_name,field_value,source_url,observed_at,confidence,is_current)
select s.id,c.id,c.proposed_developer_id,'official_cehap_candidate',jsonb_build_object('name',c.candidate_name,'claims',c.raw_claims),'https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf',now(),92,true
from seed c join public.data_sources s on s.name='CEHAP-PB - Homologações de empreendimentos 2026'
where not exists(select 1 from public.evidence_records e where e.candidate_id=c.id and e.field_name='official_cehap_candidate' and e.is_current=true);
