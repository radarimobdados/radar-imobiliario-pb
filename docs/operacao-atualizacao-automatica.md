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
- A rotina exige tamanho informado pelo WebDAV, limita o conjunto compactado a 9 GiB, reserva 1 GiB de disco e limita a expansão de cada ZIP a 30 GiB.
- Se os limites forem excedidos, faltar espaço, o ZIP estiver inválido, faltarem raízes empresariais ou houver erro no Supabase, a execução falha sem marcar a competência como importada.
- Uma execução parcial pode ser repetida: os upserts e chaves de idempotência protegem contra duplicação.
- O worker não contorna autenticação, CAPTCHA, bloqueio ou paywall. CNO continua fora da automação.
- Fontes municipais, SUDEMA, CRECI e portfólios comerciais permanecem desativados até validação individual de permissão, estabilidade e formato. Não fingir que a Receita substitui essas fontes.

## Configuração única do GitHub

No repositório, acesse **Settings → Secrets and variables → Actions → New repository secret** e cadastre:

- `SUPABASE_URL`: URL do projeto Supabase.
- `SUPABASE_SECRET_KEY`: chave de backend do projeto. Nunca colocar em Flutter, código versionado ou mensagens.

`RFB_SHARE_TOKEN`: token do compartilhamento WebDAV público da Receita. Obrigatório para consulta e download; fica somente nos secrets do GitHub Actions e não existe fallback gravado no código.

A chave secreta do Supabase tem privilégios elevados. Restrinja acesso administrativo ao repositório e nunca a exponha em logs. A automação falha explicitamente se qualquer um dos três secrets obrigatórios não estiver configurado.

## Ativação

O agendamento do GitHub Actions só passa a funcionar depois que o workflow estiver na branch padrão do repositório. Enquanto a alteração estiver apenas no branch de trabalho/PR, o cron não dispara automaticamente. Depois de integrar o PR, confirme a presença do workflow **Radar PB - atualização semanal de fontes** em Actions e faça uma execução manual controlada.

## Histórico no banco

- `collection_runs`: cada verificação semanal e importação mensal.
- `connector_registry`: cron, última execução e último erro.
- `source_endpoints`: última verificação do endpoint WebDAV.
- `raw_records`: snapshots cadastrais versionados por competência.
- `company_source_records`: vínculo entre empresa e evidência da Receita.

## Critério de atualização do produto

A cadência semanal é para descobrir alterações. A carga cadastral da Receita é mensal e só roda quando a competência muda. Preços e disponibilidade de unidades devem ter cadência própria, mais curta, mas só poderão ser automatizados quando houver fonte comercial autorizada e estrutura estável. Não marcar disponibilidade como confirmada com base apenas em anúncio antigo.
