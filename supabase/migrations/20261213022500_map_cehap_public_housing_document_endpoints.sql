-- Map CEHAP public chamamentos index and the homologation document used for discovery leads.
update public.sources
set base_url='https://cehap.pb.gov.br/sitecehap/transparencia/chamamentos-publicos/',
    notes=concat_ws(E'\n',nullif(notes,''),'Ato de homologação do Chamamento Público 001/2026 registra empreendimentos urbanos privados a produzir ou em produção e unidades disponibilizadas à CEHAP. Isso não equivale a estoque geral atual para venda ao consumidor. Revisar licenças, incorporação, status atual e termos antes de automatizar.'),
    updated_at=now()
where code='CEHAP_PB_HABITACAO';

insert into public.source_endpoints(source_id,code,endpoint_url,method,format,is_enabled,access_notes)
select id,'indice_chamamentos_publicos','https://cehap.pb.gov.br/sitecehap/transparencia/chamamentos-publicos/','GET','html',false,
 'Página pública de chamamentos e links para editais/atas/homologações. Endpoint mapeado; automação permanece desativada até revisão de termos e teste de coleta.'
from public.sources where code='CEHAP_PB_HABITACAO'
on conflict (source_id,code) do update set endpoint_url=excluded.endpoint_url,method=excluded.method,format=excluded.format,is_enabled=false,access_notes=excluded.access_notes;

insert into public.source_endpoints(source_id,code,endpoint_url,method,format,is_enabled,access_notes)
select id,'homologacoes_chamamento_001_2026','https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf','GET','pdf',false,
 'Documento oficial de homologação/adjudicação usado para candidatos preliminares. Monitorar mudanças somente após revisão de termos; dados não confirmam disponibilidade atual ao consumidor.'
from public.sources where code='CEHAP_PB_HABITACAO'
on conflict (source_id,code) do update set endpoint_url=excluded.endpoint_url,method=excluded.method,format=excluded.format,is_enabled=false,access_notes=excluded.access_notes;
