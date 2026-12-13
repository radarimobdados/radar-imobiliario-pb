# Estado atual — Radar Imobiliário PB

**Data da auditoria:** 1113/12/2026  
**Município:** Campina Grande/PB (IBGE 2504009), único município operacional.

## Números confirmados no Supabase

| Indicador | Valor |
|---|---:|
| Empreendimentos canônicos | 25 |
| Status de obra | 13 em construção, 8 lançamento, 4 concluídos |
| Status comercial | 8 available, 4 limited, 13 unknown |
| Identidades de empreendimentos verificadas | 0 |
| Empreendimentos prontos para ficha interna de corretor (regra aprovada) | 18 |
| Empreendimentos publicados ao público | 0 |
| Desenvolvedores | 56 |
| CNPJs com verificação registrada | 42 |
| Fontes | 81 (72 habilitadas) |
| Candidatos | 377 |
| Matches confirmados | 68 |
| Registros de fonte | 559 |
| Evidências | 2.018 |
| Execuções de coleta | 174 (143 sucesso, 31 falha) |
| Tipologias | 131 |
| Unidades individuais | 119 |
| Observações de preço | 147 |
| Observações de disponibilidade | 36 |
| Amenidades associadas | 320 |
| Ativos de mídia | 118 |
| POIs | 2.135 |
| Associações de POI até 1 km | 276, para 3 empreendimentos |
| Empreendimentos georreferenciados | 3 |
| Agendas semanais habilitadas | 16 |
| Cron jobs ativos | 16 |

## Números confirmados no Supabase — auditoria atualizada às 05:25 BRT

| Indicador | Valor |
|---|---:|
| Empreendimentos canônicos | 136 |
| Em construção | 14 |
| Em lançamento | 7 |
| Concluídos | 8 |
| Etapa ainda desconhecida | 107 |
| Situação comercial available | 8 |
| Situação comercial limited | 4 |
| Situação comercial unknown | 124 |
| Identidade verified | 1 |
| Identidade partially_verified | 129 |
| Identidade unverified/candidate | 6 |
| Prontos para ficha interna de corretor | 130/136 |
| Publicados ao público | 0 |
| Desenvolvedores | 153 |
| CNPJs com verificação registrada | 140 |
| Fontes | 107 (96 habilitadas) |
| Candidatos descobertos | 895 |
| Candidatos com enriquecimento executado | 208 |
| Candidatos vinculados a empreendimento canônico | 230 |
| Matches confirmados | 232 |
| Registros de fonte | 796 |
| Evidências | 3.212 |
| Execuções de coleta | 235 |
| Tipologias | 218 |
| Unidades individuais | 119 |
| Observações de preço | 153 |
| Observações de disponibilidade | 36 |
| Amenidades associadas | 433 |
| Ativos de mídia | 202 |
| POIs | 2.135 |
| Associações de POI até 1 km | 276 |
| Empreendimentos georreferenciados | 3/136 |
| Cron jobs ativos | 17 |

Os 895 candidatos são registros de descoberta, não 895 empreendimentos confirmados. Incluem anúncios, filiais, SPEs e menções repetidas. A deduplicação e validação determinam se cada candidato é vinculado a um projeto existente ou se pode originar um novo registro canônico interno. Dos 136 empreendimentos, 130 passam no gate interno mínimo do corretor; os seis restantes são um candidato sem identidade validada, cinco registros sem validação (incluindo duas duplicatas arquivadas) e/ou sem bairro.

## Inventário inicial (snapshot anterior; não representa a lista completa atual)

| Empreendimento | Etapa | Situação comercial |
|---|---|---|
| Alpha das Figueiras | Lançamento | Desconhecida |
| Alta Vista Premium Residence | Concluído | Desconhecida; candidato |
| Aqua Clube | Lançamento | Desconhecida; candidato |
| Concept Garden | Em construção | Desconhecida |
| Gerson Reis Residencial Clube | Lançamento | Desconhecida |
| Imperial Home Service | Concluído | Desconhecida; candidato |
| Inspire Itararé Residence I | Em construção | Limitada |
| Jardins das Azaleias | Lançamento | Disponível |
| Jardins das Lavandas | Lançamento | Disponível |
| Life Jardim Tavares Residence | Em construção | Limitada |
| Menton Residence | Lançamento | Desconhecida |
| Mirante da Serra | Em construção | Disponível |
| Mirante do Vale | Em construção | Disponível |
| NÓZ | Em construção | Disponível |
| Parkville Residence Privê | Concluído | Desconhecida; candidato |
| Prestige Residence | Em construção | Limitada |
| Residencial Leidson Farias | Lançamento | Desconhecida |
| Residencial Living Catolé | Em construção | Desconhecida |
| Serraville Residence Privê | Concluído | Desconhecida; candidato |
| Trend Residence | Em construção | Limitada |
| Vista Borborema | Em construção | Disponível |
| Vista Campina | Em construção | Disponível |
| Vitta Sudoeste 21 | Em construção | Disponível |
| Viva Residencial | Lançamento | Desconhecida; candidato |
| ZUHAUS Club Residence | Em construção | Desconhecida |

Os seis marcados como candidatos não devem ser exibidos como empreendimentos confirmados ou como imóveis à venda.

## Entregas de dados realizadas

- Três catálogos imobiliários locais adicionados à descoberta de empreendimentos de Campina Grande.
- Coletor do Semanário Oficial municipal implantado e agendado.
- Fontes de CRM comercial Colinas adicionadas e coletor semanal implantado.
- Mirante do Vale enriquecido com tipologia de 43,77 m², 2 quartos, 1 banheiro, 1 vaga e preço CRM de R$ 248.000; disponibilidade comercial observada no CRM como VENDER.
- Vista Borborema enriquecido com incorporadora matriz, registro R-3-184.265, 152 unidades declaradas, tipologias e histórico de preço CRM de R$ 321.000 em 22/10/2026. Divergências de endereço, pavimentos e entrega permanecem explicitamente registradas.
- Residencial Leidson Farias: tabela oficial de 25/11/2026 processada; 116 unidades individualizadas e 116 observações de preço. O documento não informa estoque disponível/reservado/vendido; situação das unidades permanece desconhecida.
- NÓZ: progresso de obra e sete identificadores de plantas oficiais adicionados; disponibilidade geral foi registrada como disponível, mas sem quantidade/código de unidade.
- Amenidades de Mirante do Vale, Vista Borborema, NÓZ, ZUHAUS e Leidson associadas a evidências.
- Views e gate comercial preservados; catálogo público continua fechado.

## Automação ativa

Todos os horários abaixo são locais de Campina Grande, segunda-feira:

| Horário | Processo |
|---|---|
| 06:30 | Descoberta de fontes e empreendimentos |
| 07:00 | Yincorp |
| 07:15 | Kenlo |
| 07:20 | Projeção de detalhes Kenlo confirmados |
| 07:30 | CNPJ |
| 07:35 | CRM Colinas |
| 07:45 | Agrupamento de candidatos |
| 07:55 | Tabela oficial de preços/unidades Leidson |
| 08:00 | CEHAP e vínculo entre fontes |
| 08:05 | Geocodificação |
| 08:15 | Consolidação de candidatos |
| 08:20 | Materialização do catálogo interno |
| 08:25 | Projeção final do catálogo público |
| 08:30 | Auditoria de POIs |
| 09:00 | Semanário Oficial de Campina Grande |\n| A cada 3 horas | Descoberta, enriquecimento CNPJ, vínculo e atualização de candidatos (10 por lote) |

## Auditoria de completude — consulta atual

A view development_broker_readiness retorna 83 empreendimentos:
- 77/130 passam no gate interno do corretor.
- 6 não passam: a pendência é identidade validada e/ou bairro, conforme a regra mínima vigente.
- 16/83 têm alguma observação de preço; 67 devem exibir “Preço não informado”. Quando há preço, a interface mostra valor, data e fonte, sem chamar preço antigo de atual.
- 3/83 possuem coordenadas exatas; 276 associações de POIs em até 1 km estão concentradas nesses projetos.
- 0/83 estão publicados no catálogo público; a view public_development_catalog retorna zero linhas.
- O status de etapa ainda é desconhecido em 54/83 e a situação comercial é desconhecida em 71/83. Não converter ausência de evidência em “em construção”, “disponível” ou “vendido”.

A tentativa de geocodificação oficial continua sem novas coordenadas: 3/136 projetos georreferenciados. Nominatim retornou HTTP 403 e Photon teve conexão recusada; ambos permanecem desabilitados. O coletor não inventa coordenadas.

## Bloqueios e limites atuais

1. **Geolocalização e POIs:** 3/136 projetos têm coordenadas exatas; 2.135 POIs cadastrados e 276 associações até 1 km. A cobertura não é completa. A coleta Overpass permanece desabilitada após bloqueio do endpoint.
2. **Estoque:** 36 observações de disponibilidade existem no histórico, mas disponibilidade por empreendimento não comprova estoque de unidade. Não há liberação pública de unidade sem observação individual recente e confiável.
3. **Preços:** 153 observações de preço no banco; apenas 16 dos 83 empreendimentos têm alguma observação. Exibir “Preço não informado” nos demais.
4. **Documentação legal:** nem todos os projetos têm registro de incorporação confirmado. CNPJ ativo, licença ambiental ou anúncio não substituem certidão/registro de incorporação.
5. **Aplicação:** o repositório ainda não contém frontend funcional. app/web permanece apenas bootstrap; não há telas, autenticação ou pipeline de build.
6. **Acesso do app:** as views internas de corretor continuam restritas a service_role. Não expor service_role no navegador; antes de abrir o app, criar RPCs/views autorizadas por papel e políticas RLS. O catálogo público permanece vazio e separado.

## Próximos critérios de conclusão

- Georreferenciar cada empreendimento com fonte e precisão.
- Completar contatos, CNPJ, registro legal, etapa e endereço.
- Obter preço e disponibilidade primários recentes.
- Individualizar todas as unidades que as fontes publicam, sem inventar estoque.
- Completar fotos, plantas, lazer e POIs em 1 km.
- Atingir prontidão comercial e só então liberar o catálogo público.
- Construir e testar as áreas de cliente, corretor e administração.


## Política de qualidade e publicação aprovada (13/12/2026)

- **Ficha interna do corretor:** basta identidade partially_verified ou verified, last_verified_at preenchido e bairro conhecido.
- **Campos opcionais:** endereço completo, construtora/contato, tipologia, mídia, registro legal, amenidades, POIs, coordenadas exatas, preço recente e entrega. Ausentes devem aparecer como “Não informado”; não bloqueiam a ficha interna.
- **Preço:** sempre mostrar a observação mais recente disponível, com valor, data, fonte e tipo. Não afirmar que é preço vigente quando a observação estiver antiga.
- **Disponibilidade:** disponibilidade geral do empreendimento e estoque de unidade são conceitos separados. Não inferir unidade disponível a partir de SPE, anúncio, licença ou status comercial geral.
- **Gate público:** permanece mais rígido e separado; exige identidade plenamente verificada, documentação legal adequada e situação comercial/publicação confirmada. O catálogo público segue fechado.
- **Integridade:** CNPJ e endereço cadastral identificam empresa/filial, não necessariamente o endereço da obra. Só usar endereço de projeto quando a fonte o declarar ou houver evidência independente.
- **Evidência:** toda afirmação relevante deve manter fonte, URL, data de observação e histórico. Divergências ficam registradas, não sobrescritas silenciosamente.

## Regra operacional simplificada — ajuste aprovado em 13/12/2026

A ficha interna de empreendimento para o corretor tem somente dois requisitos mínimos:
1. Identidade `partially_verified` ou `verified`, com `last_verified_at` preenchido.
2. Bairro conhecido (`neighborhood`).

Endereço completo, construtora/contato, tipologia, mídia, registro legal, amenidades, POIs, coordenadas exatas, preço recente e data de entrega não bloqueiam a ficha e não são alertas impeditivos. Quando ausentes, o aplicativo deve exibir **“Não informado”**, sem inventar dados.

O preço exibido é sempre a observação mais recente disponível, sem corte de 30 dias e sem exigir fonte primária para aparecer. A interface deve exibir valor, data da observação e fonte; a idade do preço não deve ser escondida nem tratada como confirmação de preço vigente. Ausência de mídia, data de entrega ou coordenadas exatas não deve gerar alerta de bloqueio ou impedir a ficha. O histórico de preços é preservado.

Coordenadas aproximadas podem ser usadas futuramente quando houver uma referência geográfica justificável para o bairro; devem ser identificadas como aproximadas. Não atribuir coordenadas fictícias ou simplesmente usar um ponto aleatório. O bairro é o requisito mínimo de localização.

Disponibilidade continua separada por unidade: ausência de estoque individual não bloqueia a ficha do empreendimento e jamais deve ser convertida em “disponível”. O gate público e a verificação legal pública permanecem separados do gate interno do corretor.

Teste após o ajuste:
- 25 empreendimentos avaliados.
- 16 passam no gate interno (identidade parcial/plena validada + bairro).
- 9 não passam: 7 ainda não têm identidade interna validada e 2 não têm bairro informado.
- 12 das 16 fichas liberadas têm preço observado; 4 devem mostrar “Preço não informado”. Na base completa, 13/25 têm alguma observação de preço, sem corte de idade.
- A view expõe o preço mais recente com data, tipo, moeda, confiança, URL e nome da fonte.


## Ampliação automatizada da descoberta — 13/12/2026

Foi implantado o fluxo candidate-first:
1. Novos registros empresariais e candidatos são descobertos em diretórios de CNAE/incorporação, catálogos e documentos oficiais.
2. Cada candidato entra em fila e recebe consulta de CNPJ, endereço cadastral, contatos empresariais e metadados da fonte.
3. O endereço cadastral é preservado como endereço da empresa/filial; não é tratado automaticamente como endereço da obra. O vínculo de projeto usa nome, município, endereço/bairro declarado e compatibilidade de incorporadora.
4. Candidatos compatíveis são vinculados ao empreendimento existente; novos registros canônicos internos só são materializados quando passam pelas regras automatizadas de identidade, fonte e localização.
5. A ficha interna do corretor é derivada pela regra mínima aprovada: identidade parcialmente verificada ou verificada, com data de verificação, e bairro preenchido.
6. A publicação pública permanece fechada; nenhuma disponibilidade de unidade é inferida por existir uma SPE, anúncio ou licença.

**Automação:** execução a cada 3 horas, 12 candidatos por lote, até 3 páginas de diretório por execução, com cursor de paginação para percorrer continuamente os resultados. A execução atualiza clusters, cruza fontes, projeta detalhes Kenlo confirmados e tenta materializar os clusters com múltiplas fontes.

**Segurança:** o endpoint do coletor exige token interno aleatório guardado apenas no banco, em tabela com RLS e acesso revogado para usuários anon/authenticated. O token não está no repositório. O cron obtém o token diretamente do banco ao chamar a função. Teste de chamada sem token retornou HTTP 401; as chamadas autenticadas anteriores retornaram HTTP 200.

**Última execução autenticada confirmada:** 12 candidatos processados; 12 CNPJs validados; 8 novos empreendimentos canônicos internos materializados; zero falhas no lote; os quatro subprocessos pós-enriquecimento (vínculo cruzado, clusters, projeção Kenlo e materialização mult fonte) terminaram com sucesso.

**Limites conhecidos:** diretórios empresariais são fontes de descoberta, não prova de que a empresa possui um empreendimento novo. CNPJ ativo e endereço de filial, isoladamente, não autorizam publicação pública nem estoque disponível. A fila ainda tem candidatos pendentes de enriquecimento; a automação continuará processando os lotes a cada 3 horas. O catálogo público segue com zero linhas.


## Fonte registral oficial adicionada — 13/12/2026

Foi cadastrada a fonte do Diário Registral do Registro de Imóveis do Brasil para Campina Grande (CNS 071548). A primeira coleta retornou HTTP 200, armazenou o snapshot HTML e identificou seis headings de navegação, mas nenhum candidato. O portal renderiza os editais por JavaScript; a rotina atual não extrai o conteúdo dos editais. A fonte fica monitorada como referência oficial, sem alegar que a captura de editais está pronta. Certidões digitais e pesquisas qualificadas podem gerar emolumentos; nenhuma compra ou consulta paga foi automatizada.
