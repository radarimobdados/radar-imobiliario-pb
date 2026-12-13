# VUPI — Flutter Web + Android

Aplicativo inicial da VUPI, integrado ao projeto Supabase do Radar Imobiliário.

## Requisitos
- Flutter stable com suporte a Android e Web.
- Android Studio/Android SDK para gerar APK.
- Uma chave **publishable** do Supabase. Nunca use `service_role` ou chave secreta no aplicativo.

## Configuração
O projeto usa `--dart-define` para não gravar credenciais no Git:

```bash
flutter pub get
flutter run -d chrome --dart-define=SUPABASE_URL=https://eftakdnrioyeuwtxbpzv.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY= SUA_CHAVE_PUBLISHABLE
```

Remova o espaço entre `=` e a chave no comando real.

Para Android:
```bash
flutter run -d android --dart-define=SUPABASE_URL=https://eftakdnrioyeuwtxbpzv.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLISHABLE
flutter build apk --release --dart-define=SUPABASE_URL=https://eftakdnrioyeuwtxbpzv.supabase.co --dart-define=SUPABASE_PUBLISHABLE_KEY=SUA_CHAVE_PUBLISHABLE
```

Se os diretórios de plataforma ainda não existirem, gere-os a partir desta pasta:
```bash
flutter create . --platforms=web,android
```

## Estado desta primeira entrega
- Inicialização segura do Supabase usando publishable key.
- Portal público com pesquisa inicial e catálogo ligado à view `public_development_catalog`.
- Cadastro com confirmação de senha e login.
- Entrada profissional separada.
- Verificação de permissão via `app_access_roles`.
- Atalho contextual para WhatsApp VUPI: +55 83 98834-5510.

## Limitações conhecidas
O catálogo público depende da view `public_development_catalog`, que no snapshot inicial estava vazia por regras de publicação. O acesso profissional depende de uma linha ativa em `app_access_roles` e de uma política RLS de leitura do próprio papel. Não há chave privilegiada embutida no cliente.

CRM, edição compartilhada, agenda, propostas e gestão de mídia serão conectados após a camada de dados e permissões específica ser auditada e criada em migrations versionadas.
