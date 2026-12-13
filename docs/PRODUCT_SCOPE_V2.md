# Radar Imobiliário PB — escopo, dados e operação

## Produto e limites
Plataforma para corretores e clientes, restrita ao município de Campina Grande-PB (IBGE 2504009). O catálogo final aceita exclusivamente imóveis novos para venda: terrenos/lotes novos, pré-lançamentos, lançamentos, unidades na planta, obras em andamento e empreendimentos concluídos que ainda tenham estoque novo disponível. Aluguel e revenda de usados ficam fora.

## Regras de qualidade
- Não publicar candidato como oferta confirmada.
- Distinguir empreendimento, tipologia/configuração e unidade física individual.
- Não tratar referência de planta (ex.: 107, B802, A1) como número de unidade física sem evidência.
- Preço anunciado, preço de tabela, preço por unidade e preço transacionado são conceitos separados.
- Estoque e preço sempre carregam fonte, data de observação e confiança.
- Quando a fonte informa apenas estoque por tipologia, registrar a quantidade como estoque reportado por configuração; não inventar unidade individual.
- Atualizações são idempotentes e preservam histórico de preço, disponibilidade e evidências.
- Fotos/plantas são opcionais; guardar URL original, tipo, origem e metadados de direitos.
- POIs são filtrados pelo polígono oficial de Campina Grande e calculados em raio de 1 km de cada empreendimento georreferenciado.

## Modelo Supabase
Tabelas principais: municipalities, municipality_boundaries, developers, developments, development_units, development_unit_types, amenity_catalog, development_amenities, poi_categories, points_of_interest, media_assets, data_sources, collection_runs, source_records, evidence_records, price_observations, availability_observations, collection_schedules, discovery_candidates.

- development_units: unidade física individual, somente quando houver número/identificador confirmado.
- development_unit_types: tipologias/configurações de planta, com metragem, quartos, suítes, vagas, preço e estoque reportados.
- discovery_candidates: fila de descoberta e validação; não é catálogo de ofertas.
- evidence_records e source_records: vinculam fonte, campo, data, confiança e payload ao empreendimento ou candidato.
- municipality_boundaries: guarda o polígono oficial usado para impedir coleta fora do município.

## Fontes registradas (13)
- Sites oficiais: Plano Incorporações, Grupo Rocha Cavalcante e Andrade Marinho LMF.
- Catálogo parceiro: Yincorp/Órulo.
- Portais/catálogos de descoberta: Apto.vc, Fabiano Porto e Fabrício Pereira.
- Documentos/cadastros: CEHAP-PB, Prefeitura de Campina Grande e diretório empresarial CNPJDato (este último é apenas pista secundária, nunca prova de estoque).
- Geoespacial: IBGE Malha Municipal Digital API, PBGeo e OpenStreetMap/Overpass.

Fontes com login, CAPTCHA ou bloqueio não são contornadas. Catálogos comerciais são tratados como fontes secundárias, com confirmação direta pendente.

## Coletores e agendamento
- `radar-weekly-collector`: obtém a geometria municipal pela API oficial de malhas do IBGE, consulta POIs no OpenStreetMap, aplica point-in-polygon com o polígono de Campina Grande, deduplica por fonte/ID e grava atualizações.
- `radar-weekly-property-discovery`: captura snapshots de páginas públicas e extrai cabeçalhos com aparência de empreendimento para a fila de candidatos. Ainda não interpreta automaticamente todos os campos de preço/estoque de todos os portais.
- Cron ativo: segunda-feira 06:00 America/Fortaleza para POIs.
- Cron ativo: segunda-feira 06:30 America/Fortaleza para descoberta de fontes imobiliárias.
- Cooldowns evitam reexecução excessiva. Os endpoints das Edge Functions ainda usam invocação pública com limitação por banco; endurecimento de autenticação interna é requisito antes de produção.

## Estado validado em 13/12/2026
- 17 tabelas centrais iniciais, mais tabelas complementares de limites municipais e tipologias.
- 13 fontes registradas.
- 104 candidatos: 8 aceitos, 75 aguardando validação, 21 rejeitados por serem cabeçalhos editoriais/não projetos.
- 3 empreendimentos canônicos parcialmente verificados, todos ainda com `public_listing=false` até confirmação direta de estoque/documentação.
- 4 registros de desenvolvedor/marca comercial.
- 6 tipologias/configurações registradas; 0 unidades físicas individualizadas.
- 7 observações de preço e 11 observações de disponibilidade.
- 51 vínculos de amenidades, 6 referências de mídia (3 imagens e 3 plantas).
- 211 evidências e 116 registros de fonte.
- 2.135 POIs únicos, todos dentro do limite municipal oficial; teste espacial retornou 0 pontos fora do polígono.
- POIs em raio de 1 km:
  - Inspire Itararé Residence I: 135.
  - Life Jardim Tavares Residence: 37.
  - Trend Residence: 104.
- Auditoria Supabase: sem issues reportadas nos checks de segurança, performance e saúde.

## Empreendimentos canônicos atualmente registrados
### Inspire Itararé Residence I
Plano Incorporações; em construção; 256 unidades totais, 2 torres, 15 pavimentos, 42,07 m², 2 dormitórios, 1 banheiro e 1 vaga na ficha geral; entrega informada em 30/04/2029. Catálogo parceiro reportou 175 unidades em estoque em 10/12/2026, com preços de R$ 219.500 e R$ 229.000 por configuração. CEP divergente entre fontes foi deixado em branco. Coordenadas obtidas pelo link de mapa do catálogo.

### Life Jardim Tavares Residence
Plano Incorporações; em construção; 72 unidades, 2 torres, 4 pavimentos, 8 apartamentos por andar; entrega informada em 31/05/2028. Configuração Garden B1: 41,94 m², 2 dormitórios, 1 banheiro, 1 vaga, R$ 200.000 e estoque reportado de 3. O catálogo informa estoque total de 37. Há planta de 41,25 m² sem preço/estoque publicados.

### Trend Residence
Plano Incorporações; em construção; 180 unidades, 1 torre, 18 pavimentos, 10 apartamentos por andar; entrega informada em 31/12/2027. Configuração 107: 47,07 m², 2 dormitórios, 1 suíte, 1 banheiro, 1 vaga, R$ 274.834, estoque reportado 82. Configuração 601: 50,14 m², 2 dormitórios, 2 suítes, 2 banheiros, 1 vaga, R$ 306.784, estoque reportado 10. Estoque total informado: 92.

**Importante:** os preços e estoques acima são reportados pelo catálogo parceiro, atualizados em torno de 10/12/2026, e sujeitos a confirmação direta com a incorporadora. Os três registros permanecem parcialmente verificados e não são publicados como oferta confirmada.

## Próximas frentes técnicas
1. Implementar parser de páginas detalhadas Yincorp/Órulo para atualizar automaticamente preços e estoques por tipologia, mantendo histórico.
2. Obter confirmação direta das incorporadoras e documentos de incorporação, alvarás, habite-se, matrícula e situação de obra.
3. Geocodificar candidatos restantes com fonte verificável e preencher POIs de 1 km após confirmação da localização.
4. Ampliar conectores oficiais/autorizados para Prefeitura, CEHAP, CNO, CREA/CAU e outros registros públicos.
5. Construir views seguras e API de leitura para o aplicativo de corretor/cliente.
6. Endurecer autenticação das Edge Functions antes de expor o produto em produção.
