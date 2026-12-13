# Automação recorrente — diagnóstico e etapa de infraestrutura

Data: 2026-12-13

## Objetivo
Eliminar trabalho manual na recorrência das atualizações. A atualização deve ser executada por serviços de nuvem, com histórico no Supabase e versionamento no GitHub.

## O que foi efetivamente realizado
- Atualizada a automação semanal do ChatGPT para ampliar fontes, comparar rodadas, deduplicar e registrar evidências.
- Instaladas as extensões PostgreSQL `pg_cron 1.6.4` e `http 1.6` no Supabase.
- Criados indicadores BCB SGS para IPCA série 433 (nacional) e endpoint para Selic meta série 432.
- Criada função inicial `public.collect_bcb_weekly()` e job semanal de teste para segunda-feira 08:00 America/Fortaleza (11:00 UTC).

## Resultado do teste
A primeira execução síncrona excedeu o timeout HTTP de 5 segundos do banco. O job foi imediatamente desagendado e os endpoints foram desativados para impedir falhas recorrentes. Nenhuma coleta BCB foi confirmada. A função permanece como protótipo, não como coletor operacional.

## Próximo passo técnico obrigatório
Implementar e testar um coletor Supabase Edge Function assíncrono, com autenticação de serviço via segredo armazenado no Vault, allowlist de endpoints aprovados, limites de tamanho/tempo, parsing por fonte, idempotência, snapshots brutos, observações normalizadas, logs de execução e alertas de falha. Só depois disso criar o cron semanal definitivo.

## Limites de automação
Nem todas as 69 fontes podem ser ativadas automaticamente hoje: 66+ estão em revisão de termos/acesso, há portais dinâmicos e serviços com autenticação. A automação recorrente não deve contornar login/captcha nem raspar páginas sem permissão. O pipeline deve automatizar todas as fontes que tenham acesso público permitido e interface estável; fontes sem API pública documentada precisam de alternativa formal (API/exportação autorizada) ou permanecer explicitamente indisponíveis.

## Regra operacional
Nenhum passo humano rotineiro deve ser necessário após a implantação. A configuração inicial de credenciais/permissões, quando inevitável, é uma etapa única. Não afirmar que o coletor está ativo até executar teste end-to-end e observar ao menos uma execução agendada bem-sucedida.
