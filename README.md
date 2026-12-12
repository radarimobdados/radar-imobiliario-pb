# RADAR IMOBILIÁRIO PB — Kit inicial completo

Projeto inicial para começar o desenvolvimento do aplicativo Flutter (Android, iOS e Web), banco Supabase e backend de coleta.

## O que este kit entrega

- Banco PostgreSQL/Supabase com municípios, usuários/perfis, empresas, empreendimentos, vínculos empresariais, unidades, ofertas, fontes, endpoints, execuções, dados brutos, evidências, documentos, observações históricas, progresso de obras, favoritos e notificações.
- RLS inicial: cliente consulta apenas empreendimentos publicados; equipe autenticada consulta a base operacional; papéis administrativos controlam a gestão.
- Cadastro automático de perfil `client` após signup.
- Aplicativo Flutter com login, cadastro de cliente, dashboard, menu responsivo e páginas iniciais dos módulos.
- Backend Python inicial para testar conexão e registrar execuções de coleta.
- Modelo de configuração e instruções de implantação.

## Ordem obrigatória de implantação

### A. Criar o Supabase
1. Acesse https://supabase.com e crie um projeto.
2. Guarde a senha do banco em local seguro.
3. Abra **SQL Editor**.
4. Execute `supabase/migrations/001_initial_schema.sql` por inteiro.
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

Este kit NÃO inclui coletores de dados imobiliários reais já ativados. O worker inicial testa a conexão e registra execuções. Cada fonte precisa de um conector próprio, com validação de acesso, termos, limites e formato. A coleta automática só estará ativa depois que esses conectores forem implementados e implantados em um agendador na nuvem.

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
