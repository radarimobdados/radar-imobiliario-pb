# Automação BCB/SGS — Radar Imobiliário PB
Atualizado em 2026-12-13.

## Implementado
- Edge Function `radar-bcb-sgs-collector` implantada no Supabase.
- Token aleatório protegido no Supabase Vault; não está no repositório.
- RPC SECURITY DEFINER valida o token; somente service_role pode executar.
- Coleta apenas endpoints JSON habilitados e fontes `public_allowed`, limitada às séries SGS 432 e 433.
- Registra `collection_runs`, snapshots em `raw_records`, observações em `market_indicator_observations`, hashes SHA-256 e `last_checked_at`.
- Idempotência validada: segunda rodada não duplicou os 6 pontos IPCA.
- Datas futuras são rejeitadas; execução fica `partial`.

## Agendamento
- Cron `radar-bcb-sgs-weekly-edge`, `0 11 * * 1` UTC = segunda-feira 08:00 America/Fortaleza.
- Job ativo no banco.

## Teste ponta a ponta em 2026-12-13
- IPCA BCB: success, 6 pontos vistos e gravados; segunda execução: 6 vistos, 0 novos.
- Meta Selic: HTTP 200, mas API retornou datas de 18 a 27/01/2027, futuras em relação a 13/12/2026. Proteção rejeitou 10 pontos e manteve 0 observações futuras.
- Estado validado: IPCA 6 observações; Selic 0 observações até que a API retorne datas válidas.

## Limites
Não significa que todas as 69 fontes estejam automatizadas. Somente duas séries públicas e autorizadas estão agendadas. Outras fontes exigem API/exportação pública, permissão e adaptador específico testado. Portais com login/CAPTCHA/restrição não serão raspados. CNPJ não é consultado em massa.
