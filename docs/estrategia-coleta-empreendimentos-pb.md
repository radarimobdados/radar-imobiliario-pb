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