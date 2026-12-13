# RADAR IMOBILIÁRIO PB — Plataforma de inteligência imobiliária

Plataforma em desenvolvimento para inteligência imobiliária da Paraíba, com aplicativo Flutter (Android, iOS e Web), PostgreSQL/Supabase e backend Python de coleta.

## O que este kit entrega

- Banco PostgreSQL/Supabase com municípios, usuários/perfis, empresas, empreendimentos, vínculos empresariais, unidades, ofertas, fontes, endpoints, execuções, dados brutos, evidências, documentos, observações históricas, progresso de obras, favoritos e notificações.
- RLS inicial: cliente consulta apenas empreendimentos publicados; equipe autenticada consulta a base operacional; papéis administrativos controlam a gestão.
- Cadastro automático de perfil `client` após signup.
- Aplicativo Flutter com login, cadastro de cliente, dashboard, menu responsivo e páginas iniciais dos módulos.
- Backend Python para descoberta da competência pública do CNPJ e importação seletiva mensal, com execução agendada no GitHub Actions; a primeira importação real ainda precisa ser validada ponta a ponta.
- Modelo de configuração e instruções de implantação.

## Ordem obrigatória de implantação

### A. Criar o Supabase
1. Acesse https://supabase.com e crie um projeto.
2. Guarde a senha do banco em local seguro.
3. Abra **SQL Editor**.
4. Em um projeto novo, execute todas as migrations SQL de `supabase/migrations/` em ordem cronológica, uma única vez cada. Não execute somente a migration 001: as políticas, tabelas e views atuais dependem das migrations posteriores.
5. Confira as tabelas em **Table Editor**.
6. Em **Authentication > URL Configuration**, configure a URL local e, depois, as URLs de produção.
7. Em **Project Settings > API**, copie a Project URL e a chave pública `anon`/publishable.

### B. Criar o primeiro usuário proprietário
1. Rode o aplicativo e faça seu cadastro com seu e-mail.
2. No Supabase, abra **Authentication > Users** e copie o UUID do usuário.
3. No SQL Editor, execute, substituindo o UUID:

```sql
update public.profiles
set role = 'owner', is_active = true
where id = 'COLE-O-UUID-DO-USUARIO';
```

Não promova usuários por um formulário público. Somente o proprietário/admin deve conceder os demais papéis.

### C. Configurar o Flutter
Requisitos: Flutter stable, Android Studio (Android) e Xcode em macOS (iOS).

Na pasta `app`:
```bash
flutter create . --platforms=android,ios,web
flutter pub get
```

Execute Web:
```bash
flutter run -d chrome --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

Execute Android:
```bash
flutter run --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

Para iOS, use macOS com Xcode:
```bash
flutter run -d ios --dart-define=SUPABASE_URL=https://SEU-PROJETO.supabase.co --dart-define=SUPABASE_ANON_KEY=SUA_CHAVE_PUBLICA
```

**Nunca coloque `service_role` no Flutter, no navegador, no GitHub ou neste chat.** O aplicativo usa apenas a chave pública; a RLS protege os dados.

### D. Configurar o backend Python
O backend é separado do aplicativo. Ele executa na nuvem/servidor e grava no Supabase. O usuário do aplicativo não precisa iniciar esse serviço manualmente.

Na pasta `backend`:
```bash
python -m venv .venv
# Windows:
.venv\Scripts\activate
# macOS/Linux:
source .venv/bin/activate
pip install -r requirements.txt
```

Copie `.env.example` para `.env` e configure `SUPABASE_URL` e `SUPABASE_SERVICE_ROLE_KEY`. A chave de serviço é segredo de backend.

Teste:
```bash
python -m radar_worker health
```

O conector RFB de dados abertos CNPJ e o workflow semanal estão implementados. A execução mais recente foi observada em andamento e ainda não há confirmação de carga concluída; portanto não considerar a base cadastral importada. As demais fontes continuam em descoberta/revisão de permissão e precisam de conectores próprios, validação de termos, limites e formato antes de ativação.

## Modelo de perfis

- `owner`: proprietário; controle total.
- `admin`: administração operacional.
- `commercial_manager`: gestão comercial.
- `broker`: corretor.
- `analyst`: analista.
- `client`: cliente; consulta apenas conteúdo publicado e pode gerir seus favoritos.

Cadastro público cria sempre `client`. Promoção de equipe é administrativa.

## Escopo imobiliário inicial
Somente venda de imóveis novos nas cidades:
- João Pessoa (2507507)
- Campina Grande (2504009)
- Santa Rita (2513703)
- Patos (2510808)
- Bayeux (2501807)

Não cadastrar aluguel nem imóveis usados. Imóvel concluído só entra como estoque novo comprovado, sem venda anterior.

## Estado real desta entrega
Este é o ponto de partida técnico: schema, políticas iniciais, telas base e worker esqueleto. Ainda precisam ser desenvolvidos e testados os módulos completos, conectores reais por fonte, agendador de produção, mapas, notificações push, publicação nas lojas e revisão de segurança antes de produção.


## Documentação técnica

- [Modelo completo de dados](docs/modelo-de-dados.md) — catálogo das 41 tabelas, 14 views, regras de qualidade e estado real da base.
- [Guia de integração Flutter](docs/guia-integracao-flutter.md) — tabelas, views, permissões, Storage e contratos de tela.
- [Catálogo de fontes](docs/catalogo-fontes-imobiliarias-pb.md) — fontes oficiais e comerciais candidatas, com limites de acesso.
- [Operação de atualização automática](docs/operacao-atualizacao-automatica.md) — agenda, secrets e critérios de importação.


## Dados reais disponíveis para o aplicativo (13/12/2026)

A base Supabase foi ampliada com dados de mercado e projetos documentados. O estado atual deve ser lido pelo contrato de dados em [docs/APP_DATA_CONTRACT.md](docs/APP_DATA_CONTRACT.md).

- Views internas autenticadas: `app_radar_city_summary`, `app_radar_candidates`, `app_radar_developments`, `app_radar_market_indicators`, `app_radar_source_coverage` e `app_radar_collector_health`.
- Catálogo público: `app_published_developments`.
- Helpers de consulta: `src/lib/radarApi.ts`.
- Tipos TypeScript gerados do schema real: `src/types/supabase.ts`.

### Snapshot verificado

| Cidade | Candidatos | Empreendimentos cadastrados | Verificados | Unidades declaradas |
|---|---:|---:|---:|---:|
| João Pessoa | 81 | 1 | 0 | 0 |
| Campina Grande | 82 | 0 | 0 | 0 |
| Santa Rita | 36 | 0 | 0 | 0 |
| Bayeux | 14 | 2 | 2 | 240 |
| Patos | 22 | 2 | 2 | 688 |

Patos possui dois empreendimentos públicos habitacionais CEHAP/MCMV-FAR documentados, somando 688 unidades declaradas. Bayeux possui o Residencial Top Life I (144 unidades, CEHAP) e o DVA Bayeux Residence Club (96 unidades, pré-lançamento divulgado pela incorporadora); somente o DVA está na view pública. João Pessoa possui Atlantis Reserva Cabo Branco com evidência de licença municipal e página da incorporadora, mas o endereço diverge entre as fontes e o registro permanece parcialmente verificado. Campina Grande tem 16 leads comerciais de lançamentos; Santa Rita tem três pistas cadastrais secundárias. Leads não são empreendimentos confirmados.

Existem 928 unidades declaradas em empreendimentos verificados de Patos e Bayeux, mas ainda zero unidades individualizadas e zero ofertas comerciais cadastradas. Não converter totais declarados em registros artificiais na tabela `units`.

### Fontes e indicadores

- CRECI 360: observações públicas de setembro e outubro/2026 para João Pessoa, além de agregados João Pessoa + Cabedelo mantidos sem atribuição municipal.
- PNCP: cinco endpoints municipais ativos e escalonados; os registros são sinais de contratações/obras públicas, não prova de lançamento privado.
- Banco Central: série mensal IPCA com observações oficiais; série Selic não deve ser exibida até resolver o retorno inválido identificado no teste.
- Indicadores da Gruvia continuam em revisão de fonte e não são publicáveis como dados validados. No app, filtrar `app_radar_market_indicators.is_publishable = true`.

### Segurança e acesso

As views `app_radar_*` são para equipe autenticada e preservam RLS (`security_invoker`). A view pública `app_published_developments` só expõe empreendimentos publicados, novos e verificados. Use apenas a chave publishable/anon no cliente; nunca exponha `service_role` ou o segredo do coletor.
