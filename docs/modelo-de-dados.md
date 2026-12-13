# Modelo de dados — Radar Imobiliário PB

Estado conferido no Supabase em 12/12/2026. O schema público contém 42 tabelas e 15 views. Este documento descreve a responsabilidade de cada grupo e a regra de qualidade que governa a publicação.

## Escopo funcional

O Radar cobre somente comercialização de imóveis novos em João Pessoa, Campina Grande, Santa Rita, Bayeux e Patos. Inclui pré-lançamentos, lançamentos, obras, loteamentos e estoque pronto comprovadamente novo. Não inclui aluguel nem imóveis usados.

**Princípio de verdade:** empresa encontrada, CNAE, anúncio, licença isolada ou material promocional gera pista; não confirma, sozinho, empreendimento, estoque, preço atual ou disponibilidade.

## Domínios e tabelas

### 1. Geografia e identidade
| Tabela | Responsabilidade |
|---|---|
| `municipalities` | Municípios-alvo com código IBGE e estado. |
| `profiles` | Perfil e papel de acesso do usuário ligado ao Auth. |
| `notifications` | Notificações individuais do usuário. |
| `user_favorites` | Favoritos privados de cada usuário. |

### 2. Fontes, conectores e ingestão
| Tabela | Responsabilidade |
|---|---|
| `sources` | Cadastro da fonte, categoria, permissão, confiabilidade e frequência. |
| `source_endpoints` | URLs/rotas, método, formato e agenda por fonte. |
| `source_municipality_coverage` | Matriz de fontes por município e finalidade, com estado de mapeamento/acesso e evidência. |
| `connector_registry` | Implementação, estado, segredo referenciado, cron e última saúde do conector. |
| `collection_runs` | Histórico de execução, status, duração, contagens e erro. |
| `connector_events` | Eventos operacionais e diagnósticos dos conectores. |
| `raw_records` | Payloads brutos, hash, origem e competência para reprocessamento/auditoria. |

### 3. Empresas e relacionamentos
| Tabela | Responsabilidade |
|---|---|
| `companies` | Cadastro empresarial, CNPJ, situação, CNAEs, endereço e dados cadastrais. |
| `company_cnaes` | CNAEs normalizados por empresa e fonte. |
| `company_relationships` | Relações entre empresas, como grupo, controladora ou sucessão, quando comprovadas. |
| `company_source_records` | Vínculo entre empresa e registros brutos das fontes. |

### 4. Descoberta, conciliação e evidência
| Tabela | Responsabilidade |
|---|---|
| `discovery_candidates` | Pistas de empresa/empreendimento ainda não promovidas ao cadastro mestre. |
| `entity_match_candidates` | Pares prováveis de duplicidade para conciliação. |
| `evidence` | Evidências documentais e referências que sustentam fatos de empresas/empreendimentos. |
| `field_observations` | Observações temporais de campo ou de fontes, com confiança e validação. |
| `audit_events` | Trilha de ações administrativas e alterações relevantes. |

### 5. Empreendimentos, documentação e situação legal
| Tabela | Responsabilidade |
|---|---|
| `developments` | Cadastro mestre do empreendimento, localização, tipologia, status, áreas e datas. |
| `development_companies` | Incorporador, construtor, loteador e demais responsáveis vinculados ao empreendimento. |
| `development_sources` | Fontes que mencionam ou comprovam o empreendimento. |
| `development_documents` | Documentos e arquivos, com nível de acesso e armazenamento. |
| `development_media` | Fotos, plantas, vídeos e mídia do empreendimento. |
| `development_features` | Características, diferenciais e atributos flexíveis. |
| `development_status_history` | Histórico temporal de mudanças de status comercial e de obra. |
| `construction_progress` | Percentual, etapa, data e evidência do andamento da obra. |
| `development_approvals` | Aprovação de projeto, alvará, licença ambiental, incorporação, Habite-se e outros atos. |
| `development_approval_events` | Histórico automático de criação e mudança de status de aprovações. |
| `development_land_parcels` | Matrícula, inscrição cadastral, lote/quadra, área, testada e zoneamento do terreno. |

### 6. Unidades, ofertas e estoque
| Tabela | Responsabilidade |
|---|---|
| `units` | Unidade individual, torre, pavimento, área, quartos, suítes, vagas e disponibilidade declarada. |
| `unit_offers` | Preço, preço/m², entrada, condições, desconto, comissão, validade, fonte e estado da oferta. |
| `unit_availability_history` | Histórico de alterações de disponibilidade das unidades. |
| `development_inventory_snapshots` | Fotografia datada do total, unidades lançadas, vendidas, reservadas, disponíveis e não lançadas. |

### 7. Inteligência de mercado
| Tabela | Responsabilidade |
|---|---|
| `market_indicators` | Catálogo de indicadores econômicos e imobiliários, unidade, provedor e frequência. |
| `market_indicator_observations` | Observações datadas, por município quando aplicável, com período, fonte e confiança. |

O catálogo inicial contém definições para Selic, INCC-M, CUB-PB, IPCA, crédito SBPE e FipeZAP. Não foram criadas observações fictícias.

### 8. CRM e experiência do cliente
| Tabela | Responsabilidade |
|---|---|
| `saved_searches` | Filtros salvos por usuário e frequência de alertas. |
| `user_notification_preferences` | Preferências de canais, alertas, marketing e horário silencioso. |
| `lead_inquiries` | Interessados, empreendimento/unidade, origem, consentimento, responsável e etapa do funil. |
| `lead_activity_events` | Histórico de criação, atribuição e mudanças de etapa do lead. |
| `property_visit_requests` | Solicitação, agendamento, confirmação e resultado de visitas. |

## Views de consumo do aplicativo

| View | Uso |
|---|---|
| `app_published_developments` | Vitrine pública de empreendimentos novos verificados e publicados. |
| `app_public_development_units` | Unidades novas de empreendimentos publicados/verificados. |
| `app_public_development_offers` | Ofertas ativas, válidas, observadas nos últimos 30 dias e ligadas a empreendimento publicado/verificado. |
| `app_candidate_review_queue` | Fila interna de candidatos com fonte, confiança e pendências. |
| `app_dashboard_overview` | KPIs operacionais gerais. |
| `app_municipality_market_summary` | Comparativo de mercado por município. |
| `app_source_monitoring` | Saúde de fontes, endpoints, conectores e execuções. |
| `app_source_coverage_summary` | Cobertura mapeada, acesso confirmado, pendências e fontes não aplicáveis por município. |
| `app_offer_freshness` | Idade, validade e atualidade das ofertas. |
| `app_market_price_benchmarks` | Estatísticas de preço por município/tipologia, com janela de observação limitada. |
| `app_lead_pipeline_summary` | Funil comercial e leads sem responsável. |
| `app_development_data_quality` | Pendências de qualidade por empreendimento. |
| `app_market_indicator_latest` | Últimas observações de indicadores. |
| `app_development_inventory_latest` | Último snapshot de estoque por empreendimento. |
| `app_municipality_supply_summary` | Oferta reportada agregada por município. |

As views usam `security_invoker`. As views operacionais/BI são restritas a usuários de equipe; somente as três views de catálogo público devem alimentar a experiência anônima.

## Regras de qualidade e publicação

1. Nunca promover automaticamente uma empresa encontrada por CNAE a incorporadora de empreendimento.
2. Toda informação comercial deve guardar fonte, URL/documento, data observada e confiança.
3. Preço e disponibilidade são temporais. Oferta pública exige status ativo, validade vigente e observação recente.
4. Snapshot de estoque é uma fotografia histórica, não deve ser somado como se fosse estoque atual.
5. Empreendimento só pode ser publicado se for novo, verificado e revisado; a vitrine nunca exibe candidato pendente.
6. Imóvel pronto só pode entrar como estoque novo com comprovação de que não houve venda anterior.
7. Dados ausentes permanecem nulos/desconhecidos; não preencher por estimativa.
8. Documentos e dados registrais permanecem internos até revisão de acesso e base legal.
9. O consentimento para contato é obrigatório no formulário de lead; marketing depende de consentimento separado.
10. Clientes só acessam seus favoritos, buscas, preferências, leads e visitas; equipe acessa a base operacional conforme o papel.

## Situação dos dados no último inventário

- 5 municípios cadastrados.
- 35 fontes cadastradas; somente a Receita Federal está ativa como fonte de dados cadastrais. As seis fontes de indicadores (BCB, FGV IBRE, Sinduscon-PB, IBGE, ABECIP e FipeZAP) estão catalogadas, mas não ativadas.
- 33 conectores registrados: 1 pronto, 31 planejados e 1 que exige autorização; 30 endpoints, dos quais 1 habilitado.
- 54 vínculos de cobertura fonte/município mapeados; `mapped` significa relevância/rota identificada, não acesso técnico validado nem coleta bem-sucedida.
- 30 endpoints; 1 habilitado.
- 27 conectores catalogados; apenas o conector RFB marcado como pronto.
- 93 candidatos aguardando revisão.
- Empresas, empreendimentos, unidades, ofertas, snapshots de estoque e observações de indicadores: sem registros confirmados no último inventário.
- A primeira execução de importação RFB estava em andamento na última verificação; não declarar carga concluída até validar registros no banco e execução com status de sucesso.

## Migrations

As migrations versionadas em `supabase/migrations/` são o histórico de schema do repositório. Aplicar em ordem cronológica em projeto novo. O histórico do projeto Supabase também contém duas migrações de hardening aplicadas diretamente que não têm arquivo SQL correspondente neste diretório; reconciliar esse histórico antes de prometer bootstrap idêntico em um projeto novo.
