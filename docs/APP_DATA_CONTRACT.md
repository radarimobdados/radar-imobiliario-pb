# Contrato de dados do Radar Imobiliário PB

**Fonte de verdade:** Supabase do projeto Radar Imobiliário PB  
**Última conferência:** 13/12/2026  
**Escopo territorial:** exclusivamente Campina Grande, Paraíba — IBGE 2504009.

## 1. Regra de produto

O Radar reúne somente empreendimentos novos e imóveis novos destinados à venda em Campina Grande. Não é um portal de revenda de imóveis usados, aluguel ou uma base estadual.

A missão de qualidade é buscar 100% dos campos relevantes e manter cada afirmação ligada a uma fonte e a uma evidência. “100%” é uma meta de completude, não autorização para preencher lacunas por inferência. Quando uma informação não está publicada ou não foi confirmada, o valor deve permanecer desconhecido e a pendência deve aparecer.

## 2. Superfícies de leitura

### Catálogo público

A única superfície de publicação para clientes é a view **public_development_catalog**. Ela aplica o gate de publicação do banco. Na última conferência, a view tinha **0 empreendimentos**. Portanto, ainda não existe catálogo público liberado para venda.

Não consultar diretamente tabelas internas para montar o catálogo público e não contornar os critérios da view para fazer um empreendimento incompleto parecer disponível.

### Área interna de corretores e operação

As principais views de leitura interna são:

- **internal_development_catalog**
- **development_broker_readiness**
- **development_data_quality**
- **internal_developer_directory**
- **developer_contact_directory**
- **developer_cnpj_latest**
- **development_unit_type_catalog**
- **development_poi_summary_1km**
- **development_poi_within_1km**
- **discovery_candidate_rollup**
- **development_candidate_cluster_summary**
- **data_source_health**

A área interna deve mostrar também as pendências, a data da última observação, a fonte e o nível de confiança. Não deve ocultar os registros incompletos.

## 3. Entidades e tabelas principais

| Domínio | Tabelas |
|---|---|
| Território | municipalities, municipality_boundaries |
| Incorporadoras e responsáveis | developers, developer_aliases, developer_relationships, cnpj_verifications |
| Empreendimentos | developments |
| Tipologias e unidades individuais | development_unit_types, development_units |
| Preços e estoque | price_observations, availability_observations |
| Estrutura e lazer | amenity_catalog, development_amenities |
| Mídia | media_assets |
| Localização e entorno | points_of_interest, poi_categories |
| Fontes e auditoria | data_sources, source_records, evidence_records, collection_runs, collection_schedules |
| Descoberta e deduplicação | discovery_candidates, development_candidate_matches, development_candidate_clusters, development_candidate_cluster_members |

Todas as 25 tabelas públicas estavam com RLS habilitado na auditoria de referência. A aplicação deve respeitar as políticas existentes; RLS habilitado não significa que todos os papéis de usuário já estejam configurados para produção.

## 4. Semântica obrigatória dos dados

- **Empreendimento canônico:** identidade consolidada de um projeto. Não criar um empreendimento só porque apareceu um anúncio.
- **Candidato:** descoberta ainda em validação. Não publicar como empreendimento confirmado.
- **verification_status:** confiança na identidade e nos dados do empreendimento. Não representa disponibilidade comercial.
- **sales_status:** disponibilidade comercial do empreendimento. Valores desconhecidos permanecem unknown.
- **construction_stage:** pré-lançamento, lançamento, em construção ou concluído, conforme evidência.
- **development_unit_types:** tipologias, plantas e configurações. Não representam unidades individuais.
- **development_units:** unidade individual com código, andar, área, vaga, preço e situação própria, quando a fonte publica esses dados.
- **price_observations:** histórico de preço. Não tratar preço antigo como preço atual.
- **availability_observations:** observação datada de estoque. Um anúncio de planta ou tabela de preços não prova que uma unidade específica continua disponível.
- **development_amenities:** cada item deve apontar para uma evidência.
- **media_assets:** fotos, vídeos, plantas e documentos com origem identificável.
- **points_of_interest:** pontos do entorno; a view de 1 km depende de coordenadas válidas do empreendimento.
- **evidence_records:** evidência rastreável por campo, fonte, data e confiança.

## 5. Gate mínimo para corretor

A ficha interna de corretor é liberada quando development_broker_readiness confirma somente:
1. Identidade partially_verified ou verified, com last_verified_at preenchido.
2. Bairro conhecido (neighborhood).

Endereço completo, construtora/contato, tipologia, mídia, registro legal, amenidades, POIs, coordenadas exatas, preço recente e data de entrega são opcionais para a ficha interna. Quando ausentes, mostrar “Não informado”; não bloquear a ficha.

Preço: sempre exibir a observação mais recente disponível, com valor, data, tipo, moeda, fonte e URL quando existentes. Não chamar preço antigo de atual. Disponibilidade do empreendimento e estoque por unidade são independentes; ausência de observação individual significa “Disponibilidade da unidade não informada”, nunca “Disponível”.

O catálogo público exige public_listing=true, sales_status available/limited, verification_status=verified, last_verified_at preenchido, endereço, contato comercial e evidência oficial atual do registro de incorporação com confiança >=90. A publicação de unidade individual exige observação de disponibilidade available vinculada à própria unidade, nos últimos 14 dias, confiança >=85 e fonte primária ou CRM autorizado.

## 6. Estado verificado em 13/12/2026 — consulta ao vivo

| Indicador | Quantidade |
|---|---:|
| Municípios operacionais | 1 — Campina Grande |
| Empreendimentos canônicos | 89 |
| Prontos para ficha interna do corretor | 83 |
| Publicados no catálogo público | 0 |
| Desenvolvedores | 109 |
| CNPJs com verificação registrada | 96 |
| Fontes cadastradas / habilitadas | 105 / 96 |
| Candidatos de descoberta | 853 |
| Candidatos com enriquecimento executado | 136 |
| Candidatos vinculados a empreendimento canônico | 167 |
| Matches confirmados | 169 |
| Registros de fonte | 724 |
| Evidências | 2.843 |
| Execuções de coleta | 229 |
| Tipologias | 218 |
| Unidades individuais | 17 |
| Observações de preço | 153 |
| Observações de disponibilidade | 36 |
| Associações de lazer/amenidades | 433 |
| Ativos de mídia | 202 |
| POIs cadastrados | 2.135 |
| Associações de POI em até 1 km | 276 |
| Empreendimentos com coordenadas exatas | 3/89 |
| Cron jobs ativos | 17 |

Os 853 candidatos não são 853 empreendimentos confirmados. Incluem anúncios, filiais, SPEs e menções repetidas; a deduplicação e validação determinam se um candidato se vincula a projeto existente ou se pode originar um novo registro canônico interno.

## 7. Automação semanal

A rotina está configurada para segunda-feira, no fuso America/Fortaleza. Os cron jobs ativos verificados são:

| Horário local | Processo |
|---|---|
| 06:30 | Descoberta de fontes e empreendimentos |
| 07:00 | Detalhamento Yincorp |
| 07:15 | Detalhamento Kenlo |
| 07:20 | Projeção de detalhes Kenlo confirmados |
| 07:30 | Verificação de CNPJ |
| 07:35 | Atualização de CRM comercial Colinas |
| 07:45 | Agrupamento de candidatos |
| 07:55 | Tabela de preços e unidades Leidson/Ourovel |
| 08:00 | Documentos CEHAP e vínculo entre fontes |
| 08:05 | Geocodificação de endereços |
| 08:15 | Consolidação geral de candidatos |
| 08:20 | Materialização do catálogo interno |
| 08:25 | Projeção final do catálogo público |
| 08:30 | Auditoria de qualidade dos POIs |
| 09:00 | Semanário Oficial de Campina Grande |

Há 17 cron jobs ativos e 19 definições de agenda, sendo 17 habilitadas e 2 desabilitadas. As 16 agendas habilitadas correspondem a jobs ativos com nomes operacionais distintos; os horários são convertidos de America/Fortaleza para UTC (+3h). A auditoria de execução deve continuar verificando status, duração, registros inseridos/atualizados e erros; agenda habilitada, isoladamente, não prova que uma coleta concluiu.

## 8. Limitações conhecidas

- Apenas 3 dos 25 empreendimentos possuem coordenadas; por isso, a cobertura de POIs em 1 km ainda é parcial.
- A coleta de POIs tem 2.135 registros existentes, mas a fonte Overpass anterior foi desabilitada após bloqueios. A auditoria de POIs não equivale a uma coleta nova.
- O geocodificador Nominatim recebeu HTTP 403 e Photon teve conexão recusada; ambos estão desabilitados. O coletor ativo tenta extrair coordenadas exclusivamente de mapas oficiais incorporados. A última execução operacional examinou 10 projetos, sem coordenadas novas; 2 URLs retornaram HTTP 410 e 8 páginas não continham coordenadas extraíveis.
- Há empreendimentos com preço, mas sem estoque primário recente. Preço publicado não comprova disponibilidade.
- O catálogo público permanece vazio enquanto nenhum registro cumprir o gate. Nenhum dos 25 empreendimentos tem verification_status=verified; 18/25 fichas internas passam no novo gate e 0/25 passam no gate público. A completude média é 52,7% e a maior é 77,8% em 18 critérios independentes.
- O código de interface ainda não está implementado: o repositório contém apenas arquivos estáticos de bootstrap em app/web; não há projeto Flutter, pubspec.yaml, telas ou pipeline de build. Este contrato descreve a integração que deverá ser construída, não uma aplicação já entregue.

## 9. Regras de segurança e publicação

- Não expor service_role key no cliente.
- Usar somente a chave publishable/anon no frontend, com RLS e políticas testadas.
- Clientes leem exclusivamente public_development_catalog.
- Corretores e administradores deverão usar superfícies internas após autenticação e autorização de papel. No estado atual, development_broker_readiness e development_unit_publication_readiness têm leitura restrita a service_role; não conceder acesso direto a authenticated até implementar e testar políticas específicas por papel.
- Nunca expor candidatos, evidências internas ou contatos privados no catálogo público.
- Preservar histórico e não apagar observações antigas quando preço ou estoque mudar.


## 10. Política aprovada e estado atualizado — 13/12/2026

- Identidade parcialmente verificada libera uso interno se houver data de verificação; identidade plenamente verificada continua obrigatória para publicação pública.
- Registro legal pendente é alerta para o corretor e bloqueio para o catálogo público.
- Preço não bloqueia ficha interna; qualquer preço exibido precisa carregar data e fonte. Sem observação primária recente (30 dias, confiança >=85), não apresentar como atual.
- Estoque é separado por unidade. Status geral do empreendimento não preenche nem comprova o estoque de apartamentos/casas individuais.
- Endereço textual identificado libera ficha interna; coordenadas e POIs são enriquecimento.
- Ficha interna exige identidade parcial ou plena validada, endereço, construtora vinculada, contato e tipologia.
- Catálogo público exige identidade plenamente verificada, status comercial available/limited, endereço, contato e registro de incorporação oficialmente verificado (confiança >=90).
- View adicional `development_unit_publication_readiness` exige disponibilidade individual `available` nos últimos 14 dias, confiança >=85 e fonte primária/CRM autorizado.
- Teste pós-migração: 18/25 fichas internas prontas; 0/25 publicáveis; 0/119 unidades com estoque individual confirmado nos critérios.


## 11. Auditoria operacional complementar

- As 25 tabelas públicas seguem com RLS habilitado (25/25).
- `development_broker_readiness` e `development_unit_publication_readiness` têm leitura restrita a `service_role`; a view `public_development_catalog` tem SELECT para `anon` e `authenticated`, mas retorna somente registros aprovados pelo gate público.
- A view de prontidão individual encontrou 119 unidades; 3 têm alguma observação vinculada à unidade e 0 passam no gate de disponibilidade atual. As outras observações de disponibilidade existentes são de empreendimento/tipologia, não prova de estoque por unidade.
- A automação semanal foi reconciliada por horário: 16/16 agendas habilitadas possuem cron ativo no horário equivalente em UTC (Fortaleza +3h). Existem 18 linhas de agenda (16 ativas, 2 desativadas) e 16 cron jobs ativos; duas agendas compartilham a janela das 08:00, por isso a junção por horário produz múltiplos vínculos.
- A rotina de POI está suspensa, não excluída: a execução anterior coletou 2.135 pontos dentro do polígono municipal do IBGE. A última tentativa posterior não foi bem-sucedida por bloqueio do provedor principal e respostas inválidas dos endpoints alternativos.


## 12. Regra simplificada da ficha do corretor

A view `development_broker_readiness` só bloqueia a ficha interna quando:
- a identidade não é `partially_verified` ou `verified`, ou não possui `last_verified_at`;
- o bairro não está identificado.

Todos os demais campos são opcionais para abrir a ficha. A interface deve apresentar **“Não informado”** quando o dado estiver ausente, sem preencher com suposições. Isso inclui endereço detalhado, construtora, contato, tipologia, mídia, registro legal, amenidades, POIs, coordenadas exatas e data de entrega.

### Preço
Usar sempre a observação mais recente disponível, independentemente de ter mais de 30 dias. Mostrar valor, data da observação e fonte. Não classificar como preço vigente apenas por ser o registro mais recente; a data deve ficar visível. Sem observação, mostrar “Preço não informado”.

### Localização
Bairro é o mínimo exigido. Coordenadas exatas não são bloqueio. Coordenadas aproximadas poderão ser usadas quando derivadas de referência geográfica justificável e deverão ser identificadas como aproximadas; não inventar pontos no mapa.

### Disponibilidade e publicação
A disponibilidade do empreendimento continua separada do estoque por unidade. Ausência de observação individual significa “Disponibilidade da unidade não informada”, nunca “Disponível”. O gate de publicação pública e a comprovação legal pública permanecem independentes da prontidão da ficha interna.


A ausência de mídia, data de entrega ou coordenadas exatas não deve bloquear nem gerar aviso impeditivo na ficha do corretor. Esses dados são enriquecimentos opcionais. Para todos os campos opcionais, a interface usa o rótulo “Não informado” quando não houver valor.


## 13. Descoberta e enriquecimento contínuos — 13/12/2026

O fluxo candidate-first descobre candidatos em diretórios empresariais/CNAE, sites de incorporadoras, catálogos, documentos oficiais, CEHAP e Semanário Oficial. O coletor consulta CNPJ, atualiza a entidade empresarial, registra evidências, tenta vincular o candidato a um empreendimento existente e materializa novos registros canônicos internos somente quando as regras de identidade, município e localização são atendidas.

O processo roda a cada 3 horas, com lote de 10 candidatos e até 3 páginas de diretório por execução. A função suporta lotes de até 12. Cada execução também cruza fontes, atualiza clusters e projeta detalhes Kenlo confirmados. A fila permanece em processamento automático; os candidatos sem evidência suficiente ficam em revisão e não aparecem como projeto confirmado.

O endpoint de enriquecimento exige token interno aleatório armazenado apenas no banco, com RLS e sem permissões para anon/authenticated. O cron injeta o token diretamente do banco; ele não está no código-fonte. Chamada sem token foi testada e retornou HTTP 401.

**Registro de Imóveis:** foi adicionada a fonte oficial do Diário Registral para Campina Grande (CNS 071548). A primeira coleta conseguiu acessar o HTML e gravar o snapshot, mas encontrou apenas a estrutura JavaScript do portal, sem editar/capturar publicações. Portanto, a fonte está cadastrada e monitorada por snapshot, mas a extração de editais ainda não está automatizada. A consulta de certidões/inteiro teor via RI Digital pode gerar emolumentos e não foi automatizada, para evitar custos não autorizados.
