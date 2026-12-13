# Modelo de dados vigente — Radar Imobiliário PB

**Atualizado em 13/12/2026**  
**Escopo: Campina Grande/PB בלבד.**

Este documento substitui modelos antigos que descreviam cobertura estadual ou tabelas que não existem no banco atual.

## Território

- municipalities: um único registro operacional, Campina Grande, IBGE 2504009.
- municipality_boundaries: limite geográfico municipal usado para validar coordenadas.
- points_of_interest e poi_categories: pontos e categorias do entorno.

## Incorporadoras

- developers: entidade legal/comercial, CNPJ e contatos.
- developer_aliases: nomes alternativos.
- developer_relationships: matriz, filial e outras relações.
- cnpj_verifications: histórico de consultas de CNPJ.
- developer_contact_directory e developer_cnpj_latest: views de consulta.

## Empreendimentos e unidades

- developments: identidade canônica, endereço, coordenadas, estágio, status comercial, incorporadora e referência legal.
- development_unit_types: tipologias, áreas e configurações.
- development_units: unidades individuais com código, andar, área, vagas, preço e situação.
- development_candidate_matches: ligação auditável entre candidato e empreendimento canônico.
- development_candidate_clusters e development_candidate_cluster_members: deduplicação entre fontes.

## Preços, disponibilidade, mídia e lazer

- price_observations: histórico de preço por empreendimento, tipologia ou unidade.
- availability_observations: observações datadas de disponibilidade.
- media_assets: fotos, vídeos, plantas e documentos.
- amenity_catalog: catálogo de lazer/amenidades.
- development_amenities: associação entre empreendimento e amenidade, ligada a evidência.

## Fontes e auditoria

- data_sources: origem, tipo, URL, frequência e configuração.
- source_records: payloads e snapshots externos com hash e identidade.
- evidence_records: evidência por campo, URL, confiança, data e validade.
- collection_runs: histórico de cada execução.
- collection_schedules: configuração operacional das rotinas.

## Views de leitura

- public_development_catalog: única view para catálogo público.
- internal_development_catalog: visão interna de empreendimentos.
- development_broker_readiness: gate de prontidão comercial e pendências.
- development_data_quality: qualidade por empreendimento.
- development_unit_type_catalog: tipologias.
- development_poi_within_1km e development_poi_summary_1km: POIs no raio de 1 km.
- developer_contact_directory e internal_developer_directory: incorporadoras e contatos.
- developer_cnpj_latest: estado mais recente de CNPJ.
- data_source_health: saúde das fontes.
- discovery_candidate_rollup: candidatos.
- development_candidate_cluster_summary: clusters de candidatos.

## Relações e integridade

- Um município contém muitos empreendimentos e POIs.
- Um desenvolvedor pode estar ligado a vários empreendimentos e ter matriz/filiais.
- Um empreendimento tem várias tipologias e, quando a fonte publica, várias unidades individuais.
- Preços e disponibilidade são observações históricas; não substituir histórico.
- Candidatos só se tornam canônicos após match confirmado e evidência.
- Amenidades e coordenadas devem apontar para evidências.
- Chaves externas e hashes devem ser usados para upsert idempotente.

## Semântica crítica

- Tipologia não é unidade individual.
- Preço publicado não é prova de estoque.
- Uma unidade sem status explícito deve ficar unknown.
- Etapa de obra não é disponibilidade comercial.
- Empreendimento concluído não significa que ainda há unidades novas à venda.
- Coordenada aproximada deve carregar precisão e fonte.
- A view pública não deve ser contornada para publicar dados incompletos.

## Estado físico observado

Na última auditoria, o banco tinha 25 tabelas públicas com RLS habilitado. Para contagens atuais e gate de publicação, consultar APP_DATA_CONTRACT.md.
