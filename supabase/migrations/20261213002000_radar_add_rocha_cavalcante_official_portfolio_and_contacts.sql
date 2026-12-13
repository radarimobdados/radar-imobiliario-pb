insert into public.data_sources(name,source_type,base_url,access_method,coverage_notes,enabled,collection_frequency,reliability_score,configuration)
select 'Grupo Rocha Cavalcante - Site oficial','developer_official_site','https://gruporochacavalcante.com.br/empresa','public_web','Fonte primária para portfólio, histórico e contatos da construtora. Projetos precisam de confirmação de estoque e documentação por empreendimento.',true,'weekly',90,'{"developer":"Construtora Rocha Cavalcante","city":"Campina Grande"}'::jsonb
where not exists(select 1 from public.data_sources where name='Grupo Rocha Cavalcante - Site oficial');

update public.developers set website_url='https://gruporochacavalcante.com.br/',sales_phone='(83) 3314-1471',sales_email='contato@gruporochacavalcante.com.br',address='Rua Álvaro de Araújo Pereira, 255, Jardim Tavares, Campina Grande/PB',notes=coalesce(notes,'')||' Contato do site institucional; diretórios públicos também listam (83) 3341-1471 e (83) 3322-6933, divergência mantida para reconfirmação.'
where cnpj='09.323.098/0001-92';

insert into public.discovery_candidates(municipality_id,source_id,external_key,candidate_name,proposed_developer,claimed_stage,source_url,review_status,confidence,raw_claims,reviewer_notes)
select m.id,s.id,x.ext,x.nm,'Construtora Rocha Cavalcante',x.stage,'https://gruporochacavalcante.com.br/empresa','needs_validation',85,
jsonb_build_object('official_portfolio',true,'claimed_stage',x.stage,'sales_stock','not_confirmed','source_type','developer_official_site'),
'Empreendimento citado no portfólio institucional; verificar se ainda existe estoque novo disponível para venda.'
from public.municipalities m cross join public.data_sources s
cross join (values
('sierra-eco-resort-official','Sierra Eco Resort','unknown'),
('jardins-da-serra','Jardins da Serra','unknown'),
('campina-residence-club-original','Campina Residence Club','unknown')
) x(ext,nm,stage)
where m.ibge_code='2504009' and s.name='Grupo Rocha Cavalcante - Site oficial'
and not exists(select 1 from public.discovery_candidates c where c.source_id=s.id and c.external_key=x.ext);

insert into public.source_records(source_id,external_id,entity_type,source_url,payload,payload_hash)
select s.id,'candidate:'||c.external_key,'development_candidate',c.source_url,
jsonb_build_object('candidate_name',c.candidate_name,'claimed_stage',c.claimed_stage,'raw_claims',c.raw_claims,'source_type','developer_official_site'),
md5(c.candidate_name||'|rocha-cavalcante-official')
from public.discovery_candidates c join public.data_sources s on s.id=c.source_id
where s.name='Grupo Rocha Cavalcante - Site oficial'
and not exists(select 1 from public.source_records sr where sr.source_id=s.id and sr.external_id='candidate:'||c.external_key);