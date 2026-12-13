update public.discovery_candidates
set review_status='accepted',
review_notes='Triagem automatizada: existência/identificação do projeto aceita como candidato com base em portfólio oficial da incorporadora. Não equivale a validação independente do registro imobiliário, alvará, situação da obra ou estoque comercial.',
candidate_payload=candidate_payload || jsonb_build_object('triage_result','candidate_identity_accepted','legal_verification','pending','live_availability','not_verified')
where source_id=(select id from public.sources where code='COLINAS_ENGENHARIA_WEB')
and candidate_type='development'
and candidate_name in ('Jardins das Azaleias','Jardins das Lavandas','Mirante da Serra','Mirante do Vale','Terraço das Camélias','Terraço das Oliveiras')
and review_status='needs_review';

update public.discovery_candidates
set review_status='accepted',
review_notes='Triagem aceita somente como anúncio público de corretora/imobiliária. Faixa de preço é preço anunciado e não cotação de unidade individual; disponibilidade atual e documentação legal pendentes.',
candidate_payload=candidate_payload || jsonb_build_object('triage_result','advertised_candidate_accepted','legal_verification','pending','live_availability','not_verified')
where source_id=(select id from public.sources where code='VIEIRA_SILVA_IMOB_WEB')
and candidate_type='development'
and candidate_name in ('Reserva Jardins','Vista Catole','Lets Catole','Viva Bela Vista','Mirante da Serra')
and review_status='needs_review';

update public.discovery_candidates
set review_status='accepted',
review_notes='Identidade do projeto aceita como candidato a partir do portfólio público do próprio construtor. Alegações de fase de obra, quantidade de unidades e comercialização ainda dependem de evidência documental e confirmação atual.',
candidate_payload=candidate_payload || jsonb_build_object('triage_result','developer_claim_candidate_accepted','legal_verification','pending','live_availability','not_verified')
where source_id=(select id from public.sources where code='DVA_CONSTRUTORA_WEB')
and candidate_type='development'
and candidate_name in ('DVA Bayeux Residence Club','DVA Cristo Redentor Residence Club','DVA Home Lux')
and review_status='needs_review';