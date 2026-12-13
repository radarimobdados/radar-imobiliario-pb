# Radar Imobiliário PB — escopo, dados e operação

## Produto e limites
Plataforma para corretores e clientes, restrita ao município de Campina Grande-PB (IBGE 2504009). O catálogo final aceita exclusivamente imóveis novos para venda: terrenos/lotes novos, pré-lançamentos, lançamentos, unidades na planta, obras em andamento e empreendimentos concluídos que ainda tenham estoque novo disponível. Aluguel e revenda de usados ficam fora.

## Regras de qualidade
- Não publicar candidato como oferta confirmada.
- Distinguir empreendimento, tipologia/configuração e unidade física individual.
- Não tratar referência de planta (ex.: 107, B802, A1) como número de unidade física sem evidência.
- Preço anunciado, preço de tabela, preço por unidade e preço transacionado são conceitos separados.
- Estoque e preço sempre carregam fonte, data em que o catálogo foi atualizado e data em que o Radar observou o dado.
- Quando a fonte informa apenas estoque por tipologia, registrar a quantidade como estoque reportado por configuração; não inventar unidade individual.
- Atualizações são idempotentes e preservam histórico de preço, disponibilidade e evidências.
- Fotos/plantas são opcionais; guardar URL original, tipo, origem e metadados de direitos.
- POIs são filtrados pelo polígono oficial de Campina Grande e calculados em raio de 1 km de cada empreendimento georreferenciado.

## Modelo Supabase
21 tabelas de dados/controle, incluindo: municipalities, municipality_boundaries, developers, developer_aliases, developments, development_units, development_unit_types, amenity_catalog, development_amenities, poi_categories, points_of_interest, media_assets, data_sources, collection_runs, source_records, evidence_records, price_observations, availability_observations, collection_schedules e discovery_candidates, além de cnpj_verifications.

- development_units: unidade física individual, somente quando houver número/identificador confirmado.
- development_unit_types: tipologias/configurações de planta, com metragem, quartos, suítes, vagas, preço e estoque reportados.
- discovery_candidates: fila de descoberta e validação; não é catálogo de ofertas.
- evidence_records e source_records: vinculam fonte, campo, data, confiança e payload ao empreendimento, candidato ou desenvolvedor.
- developer_aliases: normaliza nomes comerciais, razão social e aliases para vincular candidato ao desenvolvedor.
- cnpj_verifications: histórico de consulta cadastral de empresas/SPEs; não armazena quadro societário nem CPF de sócios.
- municipality_boundaries: guarda o polígono oficial usado para impedir coleta fora do município.

## Fontes registradas (28)
**Sites de incorporadoras/construtoras e perfis empresariais:** Plano Incorporações, Andrade Marinho LMF, Grupo Rocha Cavalcante, Wanderley Construções, MH Incorporadora, Colinas Engenharia, Fronteira Engenharia, JAR Construções, Convive, Dijuan, Paraíba Construções, Cipresa, RL Construções, Ourovel, Alpha Construções, Planta Transformações Urbanas e perfil empresarial Construart.

**Portais/catálogos:** Apto.vc, Fabiano Porto, Fabrício Pereira e Yincorp/Órulo.

**Documentos, cadastros e geoespacial:** CEHAP-PB, Prefeitura de Campina Grande, IBGE Malha Municipal, PBGeo, OpenStreetMap, CNPJDato e BrasilAPI Consulta CNPJ.

CNPJDato e BrasilAPI são fontes secundárias; não substituem certidão oficial da Receita Federal. Catálogos comerciais são fontes secundárias para preço/estoque e exigem reconfirmação direta. Fontes com login, CAPTCHA, bloqueio ou restrição não são contornadas.

## Coletores e agendamento
Quatro rotinas semanais estão ativas, todas às segundas-feiras em America/Fortaleza:
- 06:30 — `radar-weekly-property-discovery`: captura páginas públicas de fontes imobiliárias e extrai cabeçalhos/projetos para a fila de candidatos.
- 07:00 — `radar-yincorp-detail-collector`: lê páginas detalhadas dos empreendimentos canônicos Yincorp, atualiza tipologias, preços e estoque reportado, e grava histórico.
- 07:30 — `radar-cnpj-verification-collector`: verifica dados cadastrais públicos dos CNPJs/SPEs conhecidos via BrasilAPI, com histórico e cooldown.
- 08:00 — `radar-cehap-document-collector`: baixa e extrai texto do PDF público de homologações CEHAP, atualizando evidências dos projetos de Campina Grande.

**POIs:** existe um snapshot de 2.135 pontos OSM dentro do polígono oficial, coletado com sucesso em 13/12/2026. O endpoint Overpass comunicou bloqueio permanente à consulta; por isso, o coletor e seu cron foram suspensos e não haverá novas chamadas automáticas a esse provedor. O snapshot permanece no banco, mas não deve ser apresentado como atualização semanal. A taxonomia foi ampliada para serviços públicos, profissionais, mobilidade e lazer para uma futura fonte geoespacial autorizada.

A fonte JAR está temporariamente desativada por certificado TLS expirado; o perfil Construart foi desativado após HTTP 403; a página Dijuan falhou por resolução DNS e permanece habilitada para nova tentativa semanal. A Prefeitura/1Doc e PBGeo estão cadastrados, mas não há coletor automático de licenciamento/habite-se: o portal municipal direciona a processos 1Doc e não foi contornado.

## Estado validado em 13/12/2026
- 28 fontes registradas.
- 37 registros de desenvolvedores/SPEs e 80 aliases.
- 25 de 25 CNPJs consultados retornaram situação cadastral **ATIVA** na BrasilAPI; é confirmação secundária, não certidão oficial.
- 177 candidatos: 8 aceitos, 147 aguardando validação e 22 rejeitados.
- 3 empreendimentos canônicos parcialmente verificados, todos ainda com `public_listing=false` até confirmação direta de estoque/documentação.
- 6 tipologias/configurações registradas; 0 unidades físicas individualizadas.
- 12 observações de preço e 19 observações de disponibilidade.
- 51 vínculos de amenidades e 6 referências de mídia (3 imagens e 3 plantas).
- 313 evidências e 222 registros de fonte.
- 2.135 POIs no snapshot municipal; todos foram filtrados pelo polígono IBGE. No raio de 1 km:
  - Inspire Itararé Residence I: 135.
  - Life Jardim Tavares Residence: 37.
  - Trend Residence: 104.
- 4 rotinas semanais ativas; a rotina de POIs está suspensa pelo bloqueio permanente do provedor.
- Views internas: internal_development_catalog, internal_developer_directory, development_unit_type_catalog, development_poi_summary_1km, discovery_candidate_rollup, development_data_quality, data_source_health e developer_cnpj_latest.
- Auditoria Supabase: sem issues reportadas nos checks de segurança, performance e saúde.

## Empreendimentos canônicos atualmente registrados
### Inspire Itararé Residence I
Plano Incorporações; em construção; 256 unidades totais, 2 torres, 15 pavimentos; ficha geral de 42,07 m², 2 dormitórios e 1 banheiro; entrega informada em 30/04/2029. Configuração B802: 42,07 m², 2 dormitórios, 1 banheiro, 1 vaga, R$ 229.000 e estoque reportado de 86. Configuração A1: 42,07 m², 2 dormitórios, 1 banheiro, vaga não informada, R$ 219.500 e estoque reportado de 89. Total de estoque informado: 175. CEP foi mantido em branco devido a divergência entre fontes. 20 amenidades, 2 mídias e 135 POIs no raio de 1 km.

### Life Jardim Tavares Residence
Plano Incorporações; em construção; 72 unidades, 2 torres, 4 pavimentos, 8 apartamentos por andar; entrega informada em 31/05/2028. Configuração Garden B1: 41,94 m², 2 dormitórios, 1 banheiro, 1 vaga, R$ 200.000 e estoque reportado de 3. O catálogo informa estoque total de 37. Há planta de 41,25 m² sem preço/estoque publicados. 16 amenidades, 2 mídias e 37 POIs no raio de 1 km.

### Trend Residence
Plano Incorporações; em construção; 180 unidades, 1 torre, 18 pavimentos, 10 apartamentos por andar; entrega informada em 31/12/2027. Configuração 107: 47,07 m², 2 dormitórios, 1 suíte, 1 banheiro, 1 vaga, R$ 274.834 e estoque reportado de 82. Configuração 601: 50,14 m², 2 dormitórios, 2 suítes, 2 banheiros, 1 vaga, R$ 306.784 e estoque reportado de 10. Total de estoque informado: 92. 15 amenidades, 2 mídias e 104 POIs no raio de 1 km.

**Importante:** os preços e estoques acima são reportados pelo catálogo parceiro. O catálogo indicava atualização em 10/12/2026; o Radar observou as páginas em 13/12/2026. Esses valores não são estoque físico confirmado e devem ser reconfirmados diretamente com a incorporadora. Os três registros permanecem parcialmente verificados e não são publicados como oferta confirmada.

## Próximas frentes técnicas
1. Substituir o provedor de POIs por uma fonte geoespacial autorizada que permita atualização recorrente sem contornar o bloqueio Overpass.
2. Obter confirmação direta das incorporadoras e documentos de incorporação, alvarás, habite-se, matrícula e situação de obra.
3. Geocodificar candidatos restantes com fonte verificável e preencher POIs de 1 km após confirmação da localização.
4. Ampliar conectores autorizados para Prefeitura/1Doc, CNO, CREA/CAU e outros registros públicos.
5. Construir políticas de acesso por perfil (corretor, gestor e cliente), views seguras e API de leitura para o aplicativo.
6. Endurecer autenticação das Edge Functions antes de expor o produto em produção.
