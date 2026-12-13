
insert into public.sources(code,name,category,base_url,access_method,permission_status,reliability_level,default_frequency,is_active,notes)
values
('MAIS_INCORPORADORA_OFICIAL','Mais Incorporadora — portfólio oficial de lançamentos e obras','developer_website','https://maisincorporadora.com/','public_web','to_review',5,'weekly',false,'Site oficial informa estágio de obra, bairro, metragem e previsão; estoque e preço devem ser confirmados.')
on conflict(code) do nothing;

with items(ext,nome,cidade,bairro,detalhes) as (values
('bloom-living','Bloom Living','João Pessoa','Aeroclube','Lançamento; 54–71 m²; 2–3 quartos; obra declarada 10% concluída em out/2026; conclusão prevista dez/2027.'),
('emaar','Emaar','Cabedelo','Ponta de Campina','Lançamento; 28–61 m²; 1–2 quartos; obra declarada 9% concluída em out/2026; conclusão prevista dez/2028. Fora das cinco cidades-alvo.'),
('mais-garden','Mais Garden','João Pessoa','Bessa','Em obras; 53–69 m²; 2–3 quartos; obra declarada 80% concluída em out/2026; conclusão prevista dez/2026.')
), raw as (
 insert into public.raw_records(source_id,external_id,record_type,source_url,payload,payload_hash,processing_status)
 select s.id,i.ext,'official_portfolio_snapshot','https://maisincorporadora.com/',
 jsonb_build_object('candidate_name',i.nome,'municipality',i.cidade,'neighborhood',i.bairro,'source_details',i.detalhes,'capture_date','2026-12-13','verification_note','Informação declarada no portfólio oficial; percentuais e previsão não são inspeção independente nem confirmação de estoque.'),
 md5('MAIS_INCORPORADORA_OFICIAL:'||i.ext),'processed'
 from items i join public.sources s on s.code='MAIS_INCORPORADORA_OFICIAL'
 where not exists(select 1 from public.raw_records r where r.source_id=s.id and r.external_id=i.ext)
 returning id,source_id,external_id,payload,source_url
)
insert into public.discovery_candidates(candidate_type,source_id,raw_record_id,external_id,candidate_name,municipality_id,candidate_payload,review_status,review_notes)
select 'development',r.source_id,r.id,r.external_id,r.payload->>'candidate_name',
case r.payload->>'municipality' when 'João Pessoa' then '31440c3f-143d-4c5a-8be5-3f2bd979cdae'::uuid end,
r.payload,'needs_review','Portfólio oficial da incorporadora; validar registro de incorporação, endereço, licenças e estoque. Cabedelo não integra as cinco cidades-alvo.'
from raw r
where r.payload->>'municipality'='João Pessoa'
and not exists(select 1 from public.discovery_candidates c where c.source_id=r.source_id and c.external_id=r.external_id);

insert into public.evidence(source_id,raw_record_id,evidence_type,title,source_url,verification_status,metadata)
select r.source_id,r.id,'official_developer_portfolio_snapshot',r.payload->>'candidate_name',r.source_url,'unverified',
jsonb_build_object('capture_date','2026-12-13','availability_verified',false,'progress_independently_inspected',false,'notes','Dados de portfólio declarados pelo incorporador.')
from public.raw_records r join public.sources s on s.id=r.source_id
where s.code='MAIS_INCORPORADORA_OFICIAL'
and not exists(select 1 from public.evidence e where e.raw_record_id=r.id);
