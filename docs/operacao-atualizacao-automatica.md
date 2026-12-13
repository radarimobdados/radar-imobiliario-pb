# Operação automática do Radar Imobiliário PB

## Cadência

- GitHub Actions executa a verificação toda segunda-feira às 09h15 (horário de Brasília).
- A rotina consulta somente metadados WebDAV da competência pública do CNPJ.
- Se a competência mensal já estiver importada, não baixa ZIPs nem reprocessa empresas.
- Se surgir competência nova, baixa apenas ZIPs de Empresas e Estabelecimentos, filtra os cinco municípios e CNAEs do Radar, importa por lotes e registra a competência no histórico.
- A importação é idempotente: reexecução da mesma competência não duplica empresas, CNAEs gerenciados, registros brutos ou vínculos de origem. A rotina semanal só marca a competência como importada depois de a carga mensal terminar com sucesso; falhas ficam registradas como `failed` e podem ser repetidas.
- Evidências brutas incluem a competência mensal, permitindo histórico por versão.
- A Receita é a fonte de atualização cadastral empresarial; isso não confirma incorporadora, empreendimento, unidade nova ou estoque disponível.

## Limites e proteção operacional

- ZIPs são temporários no runner e removidos após processamento; não são enviados ao Supabase nem armazenados como artefatos.
- A rotina exige tamanho informado pelo WebDAV, limita o conjunto compactado a 9 GiB, reserva 1 GiB de disco e limita a expansão de cada ZIP a 30 GiB. Como os ZIPs são processados sequencialmente e apagados após cada parte, a checagem de espaço considera o maior ZIP individual mais a reserva, não a soma de todos os arquivos.
- Cada download possui até cinco tentativas com espera progressiva, valida o tamanho real contra o catálogo e Content-Length, e o ZIP passa por verificação de integridade antes da leitura.
- Se os limites forem excedidos, faltar espaço, o ZIP estiver inválido/incompleto, faltarem raízes empresariais ou houver erro no Supabase, a execução falha sem marcar a competência como importada.
- Uma execução parcial pode ser repetida: os upserts e chaves de idempotência protegem contra duplicação.
- O worker não contorna autenticação, CAPTCHA, bloqueio ou paywall. CNO continua fora da automação.
- Fontes municipais, SUDEMA, CRECI e portfólios comerciais permanecem desativados até validação individual de permissão, estabilidade e formato. Não fingir que a Receita substitui essas fontes.

## Configuração única do GitHub

No repositório, acesse **Settings → Secrets and variables → Actions → New repository secret** e cadastre:

- `SUPABASE_URL`: URL do projeto Supabase.
- `SUPABASE_SECRET_KEY`: chave de backend do projeto. Nunca colocar em Flutter, código versionado ou mensagens.

`RFB_SHARE_TOKEN`: token do compartilhamento WebDAV público da Receita. A raiz de navegação do compartilhamento é `https://arquivos.receitafederal.gov.br/public.php/webdav/`; não acrescentar pastas internas fixas à raiz. Obrigatório para consulta e download; fica somente nos secrets do GitHub Actions e não existe fallback gravado no código.

A chave secreta do Supabase tem privilégios elevados. Restrinja acesso administrativo ao repositório e nunca a exponha em logs. A automação falha explicitamente se qualquer um dos três secrets obrigatórios não estiver configurado.

## Ativação

O workflow **Radar PB - atualização semanal de fontes** já está integrado à branch `main`. A execução semanal está agendada para segunda-feira às 09h15 (Brasília), e o workflow permite execução manual em **Actions → Radar PB - atualização semanal de fontes → Run workflow**. A primeira execução de produção deve confirmar a rota WebDAV e a importação antes de considerar a automação operacional.

## Histórico no banco

- `collection_runs`: cada verificação semanal e importação mensal.
- `connector_registry`: cron, última execução e último erro.
- `source_endpoints`: última verificação do endpoint WebDAV.
- `raw_records`: snapshots cadastrais versionados por competência.
- `company_source_records`: vínculo entre empresa e evidência da Receita.

## Critério de atualização do produto

A cadência semanal é para descobrir alterações. A carga cadastral da Receita é mensal e só roda quando a competência muda. Preços e disponibilidade de unidades devem ter cadência própria, mais curta, mas só poderão ser automatizados quando houver fonte comercial autorizada e estrutura estável. Não marcar disponibilidade como confirmada com base apenas em anúncio antigo.


## Estado da implantação em 2026-12-12

- V006 foi integrada à branch `main`.
- O workflow semanal foi incluído na branch padrão e a execução automática está configurada.
- A primeira execução real confirmou que os três secrets estão disponíveis, mas a rota WebDAV antiga retornou HTTP 404. A raiz foi corrigida para `/public.php/webdav/` e os testes foram ajustados; executar novamente manualmente para validar o endpoint real.
- Não considerar a coleta RFB concluída até uma execução manual terminar com sucesso e `collection_runs`/`companies`/`raw_records` confirmarem a gravação.


## Painéis, aprovações e indicadores

As views operacionais de BI foram criadas para o Flutter: `app_dashboard_overview`, `app_municipality_market_summary`, `app_source_monitoring`, `app_offer_freshness`, `app_market_price_benchmarks`, `app_lead_pipeline_summary`, `app_development_data_quality` e `app_market_indicator_latest`. São views `security_invoker`, restritas à equipe autenticada.

O banco também possui cadastro estruturado de aprovações/licenças, histórico de eventos de aprovação, parcelas/terrenos e séries temporais de indicadores de mercado. O catálogo de indicadores foi pré-cadastrado sem observações artificiais. Nenhum índice, preço ou taxa deve ser apresentado como atual sem uma observação rastreável.
