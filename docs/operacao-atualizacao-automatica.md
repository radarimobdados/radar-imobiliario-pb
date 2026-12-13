# Operação automática do Radar Imobiliário PB

## Cadência

- O workflow de enriquecimento RFB está **manual (`workflow_dispatch`)**, sem cron semanal. Não existe atualmente um coletor de descoberta imobiliária semanal validado.
- A rotina RFB só deve ser acionada pontualmente para validar/enriquecer CNPJ de responsável já identificado em fonte de empreendimento; não é descoberta de imóveis e não deve baixar a base nacional em rotina.
- Os conectores de fontes municipais, CEHAP, SUDEMA, PNLA e Paraíba Digital estão registrados como planejados/desativados até a validação de endpoint, permissão, cobertura e extração.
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

O workflow RFB **Radar PB - enriquecimento cadastral RFB (manual)** está integrado à branch `main` e só permite execução manual em **Actions → Radar PB - enriquecimento cadastral RFB (manual) → Run workflow**. Não existe cron ativo. A primeira execução manual deve confirmar a rota WebDAV e a importação antes de considerar o enriquecimento operacional. Não ativar rotina semanal até existir ao menos um coletor de descoberta de empreendimentos autorizado e testado.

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


## Correção de estado operacional — 12/12/2026

A documentação anterior descrevia uma agenda semanal RFB, mas isso foi desativado para evitar importação nacional indiscriminada. O estado real da branch `main` prevalece: o workflow `.github/workflows/radar-weekly-source-refresh.yml` é manual-only. A cadência semanal do produto é um requisito futuro para conectores de descoberta imobiliária, não uma rotina ativa hoje.

O PNLA/MMA foi cadastrado como fonte candidata. O serviço oficial informa que qualquer pessoa pode consultar sem cadastro dados básicos de licenciamento; a aplicação de pesquisa carrega em iframe e depende de JavaScript/Vaadin. A cobertura específica da Paraíba e uma API/endpoint de dados acessível ao worker ainda não foram comprovadas. Portanto, o conector PNLA permanece `planned`, sem cron e desativado.


## CRECI 360° — verificação pública e indicadores incorporados (12/12/2026)

A página pública do CRECI-PB disponibiliza PDFs mensais do Índice CRECI 360° e deixa explícito que a versão completa é exclusiva para corretores inscritos. O Radar utiliza apenas notícia e relatório PDF publicamente acessíveis, sem acessar ou contornar a área restrita.

- Edição setembro/2026: https://creci-pb.gov.br/wp-content/uploads/2026/11/Indice-CRECI-360_setembro_2026.pdf
- Edição outubro/2026: https://creci-pb.gov.br/wp-content/uploads/2026/12/Indice-CRECI-360_outubro_2026.pdf
- Página de edições: https://creci-pb.gov.br/indicecreci360/

Foram registrados indicadores públicos agregados de setembro e outubro/2026 em `market_indicator_observations`, com URL, período de referência, confiança e metadata para preservar geografia e escopo. Outubro/2026: base do painel João Pessoa/Cabedelo com 179 construtoras, 401 empreendimentos e 8.982 unidades; resumo com 367 lançamentos e 346 vendas. A página municipal de João Pessoa discrimina 282 vendas e VGV mensal de R$ 199,31 milhões. Quando o PDF não permite atribuição municipal inequívoca, o dado é mantido como agregado João Pessoa + Cabedelo. Unidades da base não equivalem a estoque disponível; contagem de lançamentos não é cadastro individual de projetos.

A fonte continua inativa para coleta automática. O conector não tem cron até validação de termos, teste repetível de extração e regras de uso. O acesso completo restrito nunca será automatizado. Indicadores públicos podem ser incorporados manualmente com proveniência; a automação futura deve monitorar apenas arquivos e notícias públicos.
