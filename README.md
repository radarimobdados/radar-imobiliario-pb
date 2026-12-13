# Radar Imobiliário — Campina Grande–PB

Plataforma de inteligência imobiliária com foco exclusivo em Campina Grande, Paraíba (IBGE 2504009). O projeto mantém Flutter Web, PostgreSQL/Supabase, evidências documentais, catálogo de fontes e coletores públicos.

## Escopo vigente

- Município único: Campina Grande–PB.
- Imóveis novos para venda: residenciais verticais e horizontais, comerciais, terrenos, loteamentos e condomínios.
- Não incluir João Pessoa, Santa Rita, Bayeux, Patos, Cabedelo ou qualquer outro município.
- Não misturar aluguel, imóveis usados, pistas comerciais e empreendimentos confirmados.
- Preservar URL de origem, data de captura, competência, evidências, confiança e histórico.
- Só publicar empreendimento após validação documental e autorização de divulgação.

## Estado confirmado no Supabase (13/12/2026)

- 1 município ativo: Campina Grande (2504009).
- 3 empreendimentos cadastrados.
- 7 empresas associadas à cidade.
- 89 candidatos de descoberta preservados para revisão.
- 7 observações de indicadores de mercado vinculadas à cidade.
- 2 agendas de coleta ativas: PNCP Campina Grande e BCB SGS semanal.
- Rotinas PNCP das outras quatro cidades foram removidas da agenda.

Essas contagens não significam que todos os candidatos sejam empreendimentos confirmados. O catálogo público exibe somente empreendimentos que cumpram as regras de publicação.

## Backup e preservação

Antes da limpeza, os dados das 42 tabelas públicas foram copiados para o schema radar_backup_20261213, com manifesto em radar_backup_20261213._manifest. Essa cópia de dados não substitui um backup externo gerenciado pelo provedor. Não apagar esse schema enquanto a reorganização não for validada.

As migrations históricas foram preservadas para rastreabilidade. Elas descrevem a evolução anterior do produto e não devem ser reexecutadas em um banco já migrado.

## Estrutura e execução

- app/: aplicativo Flutter.
- backend/: worker Python e testes.
- supabase/migrations/: histórico de schema, políticas, views e dados de referência.
- docs/: contratos de dados, fontes e operação.

Na pasta app, execute: flutter pub get, flutter analyze, flutter test e flutter run -d chrome com SUPABASE_URL e SUPABASE_ANON_KEY via dart-define.

Nunca colocar service_role ou segredo de coletor no Flutter, navegador ou repositório. O app usa somente chave publishable/anon.

## Segurança e qualidade

- O acesso operacional depende de sessão autorizada e RLS.
- EXECUTE em public.is_staff() e public.is_admin() foi concedido a authenticated para uso nas políticas/views protegidas.
- Fontes com login, CAPTCHA, autorização ou termos não validados ficam fora da coleta automática.
- PNCP é sinal de contratação/obra pública, não prova automática de lançamento privado.
- Não gerar unidades fictícias a partir de totais declarados.
- Não inventar preço, disponibilidade, endereço, licença, registro de incorporação ou estágio de obra.

## Próximas validações

1. Executar flutter pub get, flutter analyze e flutter test no CI.
2. Testar login e acesso staff/admin às views internas.
3. Testar leitura anônima/autenticada do catálogo público.
4. Validar os 3 empreendimentos e os 89 candidatos de Campina Grande antes de qualquer publicação.
5. Desenvolver e testar conectores por fonte, com idempotência, evidências e limites de acesso.
