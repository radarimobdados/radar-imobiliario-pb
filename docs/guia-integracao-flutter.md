# Guia de integração Flutter — Radar Imobiliário PB

## Configuração segura

- Flutter usa apenas a Supabase URL e a chave pública `anon` no cliente.
- Nunca incluir `service_role`, `sb_secret_` ou credenciais do GitHub Actions no app.
- Toda escrita feita pelo app é validada por RLS; a importação RFB roda exclusivamente no worker de backend.
- Paginar listagens e aplicar filtros por município, status e tipo. Não baixar tabelas completas sem necessidade.

## Papéis e permissões atuais

| Papel | Leitura | Escrita |
|---|---|---|
| `owner` / `admin` | Todo o catálogo e monitoramento administrativo | CRUD do catálogo e configuração de fontes/conectores |
| `commercial_manager` | Todo o catálogo operacional | CRUD de empresas, empreendimentos e unidades; inclusão de ofertas/progresso/evidências e revisão de candidatos |
| `broker` | Catálogo operacional e histórico permitido | Enviar observações de campo para revisão; não altera dados mestres |
| `analyst` | Catálogo operacional e histórico permitido | Somente leitura |
| `client` | Municípios e empreendimentos publicados | Favoritos próprios e leitura de notificações próprias |

Dados brutos, execução de coletores, vínculos de ingestão e eventos internos permanecem sob controle do backend. O app não deve gravar diretamente em `raw_records`, `collection_runs`, `company_source_records` ou `connector_events`.

## Mapa das entidades

- **Geografia:** `municipalities` — cinco municípios-alvo, identificados pelo código IBGE.
- **Fontes e operação:** `sources`, `source_endpoints`, `connector_registry`, `collection_runs`, `connector_events`.
- **Empresas:** `companies`, `company_cnaes`, `company_relationships`.
- **Descoberta e revisão:** `discovery_candidates`, `entity_match_candidates`, `evidence`, `field_observations`.
- **Empreendimentos:** `developments`, `development_companies`, `development_sources`, `development_documents`, `development_media`, `development_features`, `construction_progress`, `development_status_history`.
- **Unidades e ofertas:** `units`, `unit_offers`, `unit_availability_history`.
- **Experiência do usuário:** `profiles`, `notifications`, `user_favorites`.

## Regras do domínio

- Tipos de empreendimento: `residential`, `commercial`, `land`, `subdivision`, `mixed_use`, `other`.
- Status de venda: `pre_launch`, `launch`, `under_construction`, `ready_new_stock`, `sold_out`, `suspended`, `under_review`.
- Status de obra: `not_started`, `foundation`, `structure`, `finishing`, `completed`, `unknown`.
- Verificação: `unverified`, `partially_verified`, `verified`, `disputed`.
- Disponibilidade de unidade: `available`, `reserved`, `sold`, `unavailable`, `unknown`.
- O escopo é venda de produto novo: não cadastrar aluguel nem imóvel usado. `ready_new_stock` exige evidência de que o estoque é novo e nunca foi vendido.
- `is_published` só deve ser habilitado após revisão humana e evidência suficiente. A existência de CNPJ/CNAE ou material publicitário não confirma empreendimento ou disponibilidade.
- Preço e disponibilidade são fatos temporais: usar `unit_offers.observed_at` e `unit_availability_history.observed_at`; nunca mostrar informação antiga como atual sem indicar a data.
- Corretores submetem observações em `field_observations`; gerente/admin valida antes de alterar os dados mestres. Ofertas, progresso e histórico de status são fatos temporais: o app inclui novos registros, não edita nem apaga observações antigas. O histórico de disponibilidade é escrito pelo trigger ao alterar uma unidade.

## Telas que podem consumir o banco

1. **Painel:** totais de empresas, candidatos, empreendimentos por status, unidades e últimas execuções.
2. **Empresas:** filtro por município, CNAE, situação cadastral e estado de revisão.
3. **Fila de candidatos:** aceite, rejeição, duplicidade e vínculo com empresa/empreendimento.
4. **Empreendimentos:** cadastro, responsáveis, tipologia, localização, estágio, documentação e evidências.
5. **Unidades e ofertas:** características, preço, condições, disponibilidade e data de observação.
6. **Fontes e automação:** fontes, permissões, endpoints, agenda, última execução e erros — somente admin/owner.
7. **Observações:** entrada de dados de campo por corretores e validação por gerente.

## Critérios de publicação

Um empreendimento deve permanecer em revisão enquanto identidade, município, localização ou responsável não estiverem sustentados por evidência. Para publicar, registrar fontes e documentos, validar que é produto novo e definir estado comercial com data de observação. Unidades e preços podem permanecer desconhecidos; não inventar nem preencher por inferência.


## Uploads e Storage

Dois buckets privados foram criados:

- `development-media`: imagens JPEG, PNG, WebP e AVIF, até 10 MiB por arquivo. O app pode ler apenas mídia marcada `is_public=true` vinculada a empreendimento publicado. Upload, alteração e exclusão ficam restritos a gerente/admin/owner.
- `development-documents`: PDFs até 25 MiB. Leitura respeita `access_level`: `public` apenas em empreendimento publicado/verificado, `staff` para equipe e `admin` somente owner/admin; upload, alteração e exclusão somente gerente/admin/owner.

O caminho do objeto deve começar pelo UUID do empreendimento: `<development_id>/<arquivo>`. Grave o mesmo caminho em `development_media.storage_path` ou `development_documents.storage_path`. Para documentos `staff` e `admin`, não use URL pública; o app deve solicitar acesso autenticado ou URL assinada de curta duração conforme a tela. Documentos `public` só podem ser exibidos para empreendimentos publicados e verificados.

Não tornar buckets públicos e não guardar arquivos binários em colunas do PostgreSQL.


## Validações obrigatórias do banco

O PostgreSQL rejeita publicação de empreendimento marcado como imóvel usado, rejeita estoque pronto sem indicação de produto novo e impede que unidades sejam cadastradas como usadas. Também valida faixas de área/quartos/banheiros, coordenadas geográficas e valores não negativos. Campos desconhecidos devem permanecer `null`; não preencher por estimativa.


## Catálogo público pronto para consumo

A view `app_published_developments` é a leitura recomendada para a vitrine pública. Ela já retorna o empreendimento com nome do município e código IBGE, localização, tipologia, situação comercial/obra, áreas, quartos, vagas e datas relevantes. A view usa `security_invoker`, respeita RLS e só contém empreendimentos publicados, novos e verificados.

No Flutter, usar paginação e filtros por `municipality_ibge_code`, `development_type`, `sales_status` e `neighborhood`. Não consultar tabelas de candidatos ou dados internos na experiência pública.


### Unidades e ofertas na vitrine pública

- `app_public_development_units`: unidades novas de empreendimentos publicados e verificados.
- `app_public_development_offers`: preços/condições observados nos últimos 30 dias para empreendimentos publicados e verificados.

Ofertas com mais de 30 dias não aparecem na vitrine pública; a equipe ainda pode consultar o histórico interno. Sempre mostrar a data de observação junto ao preço. A disponibilidade é uma informação comercial sujeita a confirmação, não uma reserva garantida.


### Fila de revisão interna

A view `app_candidate_review_queue` reúne candidatos, município, fonte, URL, confiança, data observada, pistas de bairro/empresa e validações pendentes. Ela é exclusiva para usuários autenticados da equipe e respeita RLS. A tela de revisão deve permitir aceitar, rejeitar, marcar duplicidade e vincular a empresa/empreendimento; a promoção deve manter a evidência original e registrar usuário/data/notas da revisão.


## Engajamento e CRM do cliente

- `saved_searches`: filtros salvos por usuário e frequência de alertas (nenhum, instantâneo, diário ou semanal).
- `user_notification_preferences`: preferências individuais de push/e-mail/WhatsApp, alertas de busca, preço e disponibilidade, marketing e horário silencioso.
- `lead_inquiries`: contatos de interessados em empreendimento/unidade, canal de origem, consentimento de contato, status comercial e responsável. O formulário público só aceita empreendimento publicado, novo e verificado, exige consentimento explícito e contato por e-mail ou telefone.
- `lead_activity_events`: trilha append-only de atividades do atendimento, restrita à equipe.
- `property_visit_requests`: solicitação/agendamento de visita vinculada a empreendimento, unidade e lead; cliente autenticado solicita, equipe confirma e atualiza.

As tabelas de engajamento foram adicionadas nas migrations 029–031. O app deve usar as policies RLS, não expor dados de leads entre clientes e nunca enviar mensagens de marketing sem consentimento específico.
