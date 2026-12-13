update public.connector_registry
set status='authorization_required',
 auth_method='public_catalog_only_until_access_terms_confirmed',
 configuration=coalesce(configuration,'{}'::jsonb)||jsonb_build_object(
 'automation_enabled',false,'public_metadata_only',true,
 'reason','Portal oficial documenta serviço/processo, mas não foi identificado endpoint público estruturado de consulta em lote; não automatizar acesso autenticado ou dados pessoais.',
 'next_gate','Confirmar endpoint público/API/exportação e termos de uso antes de implementar adaptador.'),
 updated_at=now()
where code in ('JP_APROVA_DIGITAL_DISCOVERY','CG_1DOC_HABITESE_DISCOVERY','BAYEUX_HABITESE_DISCOVERY','BAYEUX_LIC_AMBIENTAL_DISCOVERY','santa_rita_1doc_public_catalog','PATOS_SERVICOS_DISCOVERY');

update public.source_municipality_coverage c
set coverage_notes=case s.code
 when 'JP_APROVA_DIGITAL' then 'Carta de Serviços 2026 confirma protocolo e acompanhamento pelo Aprova Digital; entrada exige login. Sem endpoint público de consulta em lote identificado. Somente metadados públicos; coleta de processos autenticados desativada.'
 when 'JP_APROVA_DIGITAL_PUBLIC' then 'Carta de Serviços 2026 confirma acompanhamento via Aprova Digital e login para abertura. Acesso público em lote não comprovado; manter sem automação de processos.'
 when 'CG_1DOC_DNR_PUBLIC' then 'Prefeitura confirma serviços DNR via 1Doc, incluindo pré-análise, licenciamento e Habite-se. Não foi identificado feed público estruturado; processos individualizados não serão raspados.'
 when 'CG_1DOC_HABITESE' then 'Serviço oficial confirmado. Automatização de processos exige endpoint público estruturado e análise de termos; não acessar dados privados.'
 when 'BAYEUX_HABITESE_PUBLIC' then 'Página municipal de licenciamento ambiental publica checklists e requerimentos. Não equivale a base pública de alvarás/habite-se; coleta de processos não ativada.'
 when 'BAYEUX_LIC_AMBIENTAL' then 'Página pública oferece checklists e requerimentos; sem catálogo de licenças emitidas ou endpoint de dados em lote identificado.'
 when 'SANTA_RITA_1DOC_URBANISMO' then 'Central 1Doc identificada; confirmar catálogo público estruturado e condições de acesso antes de automatizar. Não acessar processos privados.'
 when 'PATOS_SERVICOS' then 'Portal municipal de serviços/Diário Oficial identificado; estrutura de consulta pública em lote ainda não validada.'
 when 'PATOS_TRANSPARENCIA_PUBLIC' then 'Portal oficial identificado; endpoint de dados de licenciamento/obras em lote não validado.'
 else c.coverage_notes end,
 last_checked_at=now(),updated_at=now()
from public.sources s
where s.id=c.source_id and s.code in ('JP_APROVA_DIGITAL','JP_APROVA_DIGITAL_PUBLIC','CG_1DOC_DNR_PUBLIC','CG_1DOC_HABITESE','BAYEUX_HABITESE_PUBLIC','BAYEUX_LIC_AMBIENTAL','SANTA_RITA_1DOC_URBANISMO','PATOS_SERVICOS','PATOS_TRANSPARENCIA_PUBLIC');