# Radar Imobiliário PB — Flutter Web

Aplicativo Flutter multiplataforma para inteligência imobiliária da Paraíba.

## Teste local no navegador

Requisitos: Flutter stable e Dart compatível com o SDK definido em `pubspec.yaml`.

```bash
cd app
flutter pub get
flutter run -d chrome \
  --dart-define=SUPABASE_URL=https://eftakdnrioyeuwtxbpzv.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=sb_publishable_i5wNCobMmYIf0ng3l4HLsA_nvALVfSG
```

## Rotas

- `/`: catálogo público, consumindo exclusivamente `app_published_developments`.
- `/login`: autenticação.
- `/admin`: painel interno; depende de usuário autenticado com papel autorizado pelas políticas RLS.

## Build web

```bash
flutter build web --release \
  --dart-define=SUPABASE_URL=https://eftakdnrioyeuwtxbpzv.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=sb_publishable_i5wNCobMmYIf0ng3l4HLsA_nvALVfSG
```

A chave `sb_publishable` é própria para aplicações cliente. Nunca substituir por `service_role` ou `sb_secret`.

## Dados

O catálogo público só mostra empreendimentos novos publicados e verificados pela view `app_published_developments`. A ausência de registros significa que não há publicação aprovada, não que não existam empreendimentos na cidade.

## Preview CI

O workflow `.github/workflows/radar-flutter-web-preview.yml` executa análise estática, testes e build web. A publicação em GitHub Pages depende da configuração Pages do repositório.
