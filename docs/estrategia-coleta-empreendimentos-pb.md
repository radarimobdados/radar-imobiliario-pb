# Estratégia definitiva de coleta — Radar Imobiliário PB

## Objetivo do produto
Descobrir e acompanhar empreendimentos imobiliários novos na Paraíba: planejados/anunciados, licenciados, em construção, próximos da conclusão e entregues. O endereço da obra é o dado central. Endereço cadastral de construtora não é localização de empreendimento.

## Regra de escopo
- Estado: Paraíba (PB).
- Municípios inicialmente monitorados: João Pessoa (2507507), Campina Grande (2504009), Santa Rita (2513703), Bayeux (2501807) e Patos (2510808).
- Incluir somente imóvel novo/empreendimento novo e estoque novo associado.
- Excluir revenda de usado e locação.
- Não transformar alvará, licença ambiental, notícia ou CNPJ isolado em empreendimento confirmado.
- Cada afirmação deve guardar fonte, URL, data de coleta, trecho/documento de evidência e nível de confiança.
- CNPJ é enriquecimento opcional para identificar responsável, não fonte primária de descoberta.

## Mudança de arquitetura
O workflow nacional da Receita Federal deixou de ser semanal e passou a ser acionado manualmente em .github/workflows/radar-weekly-source-refresh.yml. A Receita pode ser consultada pontualmente para validar dados empresariais de um responsável já encontrado. Não deve baixar a base nacional como rotina de descoberta de obras.

## Fontes oficiais já identificadas (ainda não equivalem a integração automatizada validada)
| Município/abrangência | Fonte | Evidência pública conhecida | O que pode fornecer | Situação |
|---|---|---|---|---|
| João Pessoa | Aprova Digital / SEPLAN | https://joaopessoa-app.aprova.com.br/ | Catálogo de serviços de alvará, canteiro de obras, habite-se e processos de licenciamento | Portal identificado; consulta automatizada a processos/dados ainda não comprovada |
| Campina Grande | Carta de Serviços / SECOB / 1Doc | https://campinagrande.pb.gov.br/servicos/ e https://campinagrande.1doc.com.br/ | Licença de construção, projetos multifamiliares, atualização de projeto e Habite-se | Serviços identificados; consulta automatizada a processos/dados ainda não comprovada |
| Santa Rita | 1Doc / urbanismo | https://santarita.1doc.com.br/ | Possíveis certidões e alvarás | Acesso público e dados pesquisáveis ainda a validar |
| Bayeux | Transparência / Habite-se | https://transparencia.bayeux.pb.gov.br/ | Possíveis registros de conclusão/licenças | Endpoint e conjunto de dados ainda a validar |
| Patos | Diário Oficial / portal municipal | https://patos.pb.gov.br/servicos/diario-oficial | Publicações oficiais, atos e licenças eventualmente divulgados | Busca e formato de dados ainda a validar |
| Paraíba | SUDEMA | https://sudema.pb.gov.br/informacoes-ao-cidadao-1 | Licenciamento ambiental de projetos/obras quando aplicável | Dados e filtros municipais ainda a validar |
| Paraíba | Dados Abertos PB | https://dados.pb.gov.br/ | Conjuntos de dados estaduais | Catálogo atual não mostra dataset específico de alvarás/obras |

| Nacional | MMA / PNLA | https://pnla.mma.gov.br/ e https://pnla2.mma.gov.br/pnla/pesquisa-licenciamentos/ | Consulta pública de processos licenciados/em licenciamento, tipo de licença, órgão e situação | Serviço oficial sem cadastro; pesquisa usa iframe JavaScript/Vaadin; cobertura PB e API de dados ainda não verificadas; fonte cadastrada, porém inativa |

## Estratégia de coleta por camadas
1. Descoberta: portais municipais, diários oficiais, licenças/alvarás públicos, licenciamento ambiental, registros públicos e páginas oficiais de incorporadoras.
2. Extração de candidato: nome do projeto, endereço da obra/terreno, município/bairro, tipo, protocolo/licença, responsável, datas, URL e trecho de evidência.
3. Resolução: deduplicar por protocolo/documento, endereço/geolocalização, nome e responsável; não criar empreendimento confirmado por simples menção.
4. Enriquecimento: consultar CNPJ apenas se necessário para validar incorporadora/construtora.
5. Acompanhamento: comparar evidências e atualizações semanalmente; registrar mudança de fase somente com evidência nova.
6. Publicação: só promover a empreendimento confirmado quando houver evidência suficiente e cumprir as regras de revisão/confiança do produto.

## Campos mínimos por observação
- source_id, municipality_id, source_url, fetched_at, HTTP status, bytes, duração, hash do conteúdo;
- tipo de documento, número de protocolo/licença, emissor, datas de emissão/validade;
- nome do empreendimento, endereço da obra, bairro, coordenadas quando publicadas;
- responsável/incorporadora/construtora se explicitamente identificados;
- fase observada, trecho de evidência, confiança e status de revisão.

## Monitoramento obrigatório
Cada fonte/coleta precisa registrar execução, início/fim, resultado, HTTP status, duração, bytes transferidos, itens/links examinados, candidatos encontrados, candidatos novos/atualizados/duplicados/rejeitados, erro e heartbeat. O progresso deve ser por fonte e município, não apenas por workflow.

## Critérios para considerar uma fonte automatizada
Não marcar como accessible ou active só porque a página inicial abre. Exigir endpoint público e permitido identificado; teste repetível de consulta/listagem; extração de campos reais e evidências; cobertura municipal documentada; teste de deduplicação e atualização; logs/heartbeat e execução semanal bem-sucedida.

## Limitações conhecidas e próximos passos
- Os portais Aprova Digital e 1Doc identificam serviços e fluxos de licenciamento, mas as páginas públicas encontradas não provam que exista listagem pública automatizável de todos os processos ou documentos.
- Se os processos exigirem autenticação ou acesso não público, não contornar login, CAPTCHA, controles ou permissões. Solicitar API/dados abertos via canal oficial/LAI.
- A primeira entrega técnica deve ser uma matriz de acesso por município e fonte, seguida de conectores específicos para os endpoints realmente públicos. Não fabricar dados nem preencher lacunas por inferência.
- A frequência pretendida é semanal; executar somente consultas incrementais/alteradas sempre que a fonte oferecer filtros, paginação, datas ou identificadores.

## Verificação técnica adicional — 12/12/2026

### SUDEMA / SIGSUDEMA
- A interface pública SIGSUDEMA confirma a existência de consulta de licenças, consulta por coordenadas/área e recursos de visualização geográfica: https://sig.sudema.pb.gov.br/mapas/
- O catálogo público de geosserviços está em https://sig.sudema.pb.gov.br/geoservicos/sudema/. A listagem consultada inclui camadas ambientais (ex.: açudes, aterros, bacias, municípios, unidades de conservação e uso do solo), mas não identifica uma camada de licenças/empreendimentos imobiliários.
- A página institucional do SIGSUDEMA descreve geosserviços, mas não publica no catálogo consultado um endpoint WFS/FeatureServer para a consulta de licenças.
- Resultado: manter SUDEMA_SIGWEB_LICENCAS inativa, endpoint desabilitado e conector em planned. Não presumir API, não raspar chamadas internas sem validar autorização/termos e não transformar camadas ambientais em dados de licenciamento.
- Próximo caminho permitido: solicitar à SUDEMA/CODATA o endpoint documentado ou exportação pública da consulta de licenças, incluindo campos, cobertura temporal, limites, licença de reutilização e política de atualização. Contato técnico publicado: setgeo.processos.sudema@gmail.com.

### Portal de Dados Abertos da Paraíba / empresas ativas
- A documentação pública da API apresenta GET /receita/empresas_ativas_pb: https://api.dadosabertos.codata.pb.gov.br/
- A página pública de Empresas Ativas da Paraíba, consultada nesta verificação, informa que a base ainda não foi sincronizada e mostra zero registros: https://transparencia.pb.gov.br/empresas-ativas
- Resultado: não usar esse endpoint para descoberta nem enriquecimento até a sincronização ser concluída e a resposta real, schema, paginação, filtros, licença e atualização serem testados. A existência do endpoint no Swagger não comprova disponibilidade operacional dos dados.
- O portal de dados abertos informa licença CC BY 4.0 para os dados publicados no portal; confirmar a licença aplicável ao dataset específico antes de replicar ou redistribuir.

### Implicação operacional
Nenhuma dessas duas fontes está apta a entrar em rotina semanal neste momento. A fonte só poderá mudar para ativa depois de teste repetível de endpoint público, validação de termos/licença, extração de registros reais, evidência rastreável, tratamento de paginação/limites, deduplicação e execução monitorada.


### PNLA — nova fonte nacional candidata (12/12/2026)
O serviço federal informa que a consulta pública do PNLA pode ser feita por qualquer pessoa sem cadastro e reúne dados básicos de empreendimentos licenciados ou em licenciamento. O portal informa integração em tempo real com o sistema federal e sistemas de 26 unidades da Federação. Isso não comprova que a Paraíba esteja entre as integrações operacionais nem que todos os registros relevantes estejam disponíveis. A pesquisa carrega em iframe uma aplicação Vaadin/JavaScript; a leitura automatizada da página externa não expôs um endpoint documentado. A fonte foi cadastrada no Supabase como `PNLA_MMA_LICENCIAMENTO`, mas permanece inativa e o conector `PNLA_MMA_DISCOVERY` permanece `planned`, sem cron. Próxima validação técnica: verificar filtros/resultado para Paraíba pela interface pública, identificar documentação oficial de integração e testar se os registros retornados incluem município, endereço, empreendedor, tipo/situação da licença e URL do processo. Não contornar controles nem tratar licença ambiental isolada como confirmação de empreendimento ou disponibilidade comercial.
