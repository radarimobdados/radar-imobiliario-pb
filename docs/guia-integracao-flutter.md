# Guia de integração da aplicação — estado atual

**Atualizado em 13/12/2026**

## Situação real do repositório

A aplicação ainda não foi implementada. O repositório contém arquivos estáticos de bootstrap em app/web, mas não possui projeto Flutter em app/lib, pubspec.yaml, telas, navegação, autenticação ou pipeline de build. Portanto, não afirmar que existe APK, PWA ou aplicativo de produção.

O backend Supabase está sendo preparado primeiro. A interface deve ser construída sobre o contrato de dados vigente em APP_DATA_CONTRACT.md.

## Contrato de leitura

### Cliente
Consultar somente a view public_development_catalog. Não consultar developments diretamente para compor a vitrine pública. Atualmente a view retorna zero linhas porque nenhum empreendimento passou pelo gate de publicação.

### Corretor e administração
Usar as views internas após autenticação e autorização:
- internal_development_catalog
- development_broker_readiness
- development_data_quality
- developer_contact_directory
- developer_cnpj_latest
- development_unit_type_catalog
- development_poi_summary_1km
- development_poi_within_1km
- data_source_health

Não presumir que RLS habilitado significa que as políticas de acesso por papel estão prontas. Antes da publicação, testar explicitamente os papéis anon, authenticated, broker e admin.

## Estrutura de telas planejada

1. Início e pesquisa.
2. Catálogo de empreendimentos novos.
3. Filtros por bairro, tipo, etapa, preço e tipologia.
4. Ficha do empreendimento.
5. Plantas e tipologias.
6. Unidades individuais, preço e situação.
7. Mapa e POIs em 1 km.
8. Incorporadora e contato comercial.
9. Área do corretor com pendências e prontidão.
10. Administração de fontes, coletas e qualidade.

## Requisitos de implementação

- Preferir PWA responsiva, instalável em Android e iOS pelo navegador; decidir posteriormente se haverá empacotamento nativo.
- Nunca colocar service_role key no frontend.
- Usar chave publishable/anon com RLS.
- Tratar preço e disponibilidade como dados datados.
- Exibir a fonte e a data de atualização.
- Não mostrar candidato ou registro incompleto como imóvel disponível.
- Tratar unknown como desconhecido, não como zero ou disponível.
- Não exibir localização exata quando a fonte só sustentar localização aproximada.
- Criar testes de RLS para cliente, corretor e administrador.

## Próxima etapa de interface

Antes de construir a vitrine, concluir a autorização de papéis e preparar ao menos um empreendimento aprovado para publicação. Enquanto public_development_catalog estiver vazio, a tela pública deve mostrar uma mensagem honesta de catálogo em validação, sem inventar anúncios.
