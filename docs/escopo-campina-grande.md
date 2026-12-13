# Escopo operacional — Campina Grande–PB

A partir de 13/12/2026, o Radar atende exclusivamente Campina Grande–PB (IBGE 2504009).

## Dados preservados após limpeza

- 3 empreendimentos.
- 7 empresas.
- 89 candidatos de descoberta.
- 7 observações de indicadores de mercado.
- Estruturas, fontes gerais, endpoints reutilizáveis, conectores, perfis, políticas e views foram mantidos.
- As demais cidades estão inativas; seus registros operacionais foram removidos da base ativa.

## Coleta agendada

- PNCP Campina Grande: job radar-pncp-campina.
- BCB SGS semanal: job radar-bcb-sgs-weekly-edge.
- Jobs PNCP de João Pessoa, Santa Rita, Bayeux e Patos foram removidos.

## Backup

Cópia dos dados das tabelas públicas em radar_backup_20261213; manifesto em radar_backup_20261213._manifest.

## Segurança

EXECUTE em public.is_staff() e public.is_admin() concedido a authenticated, mantendo RLS e views com security_invoker.
