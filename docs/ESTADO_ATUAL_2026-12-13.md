# Estado atual — Radar Imobiliário PB

**Data da auditoria:** 13/12/2026  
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

## Números confirmados no Supabase — auditoria atualizada às 05:11 BRT

| Indicador | Valor |
|---|---:|
| Empreendimentos canônicos | 83 |
| Em construção | 14 |
| Em lançamento | 7 |
| Concluídos | 8 |
| Etapa ainda desconhecida | 54 |
| Situação comercial available | 8 |
| Situação comercial limited | 4 |
| Situação comercial unknown | 71 |
| Identidade verified | 1 |
| Identidade partially_verified | 76 |
| Identidade unverified/candidate | 6 |
| Prontos para ficha interna de corretor | 77/83 |
| Publicados ao público | 0 |
| Desenvolvedores | 101 |
| CNPJs com verificação registrada | 88 |
| Fontes | 104 (95 habilitadas) |
| Candidatos descobertos | 853 |
| Candidatos com enriquecimento executado | 118 |
| Candidatos vinculados a empreendimento canônico | 152 |
| Matches confirmados | 154 |
| Registros de fonte | 698 |
| Evidências | 2.738 |
| Execuções de coleta | 219 |
| Tipologias | 218 |
| Observações de preço | 153 |
| Observações de disponibilidade | 36 |
| Amenidades associadas | 433 |
| Ativos de mídia | 202 |
| POIs | 2.135 |
| Associações de POI até 1 km | 276 |
| Empreendimentos georreferenciados | 3/83 |
| Cron jobs ativos | 17 |

Os indicadores de candidatos (853/118/152) medem, respectivamente, registros de descoberta, registros que já passaram pelo coletor de enriquecimento e registros com vínculo canônico. Não são 853 empreendimentos confirmados: múltiplos anúncios, filiais e SPEs podem representar o mesmo projeto, e candidatos sem evidência suficiente permanecem em revisão.

## Empreendimentos canônicos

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
| 09:00 | Semanário Oficial de Campina Grande |

## Auditoria de completude

A view development_data_quality calcula 18 critérios por empreendimento, agregando cada domínio separadamente para evitar multiplicação de linhas. Na conferência: média de completude 52,7%, melhor resultado 77,8%, 25 linhas. A regra de prontidão foi separada da pontuação: 18/25 passam no gate interno de corretor; 0/25 passam no gate público. Há 19 identidades com status parcialmente_verificado ou verificado, mas nenhuma está com status estritamente verified.

A tentativa de geocodificação oficial concluiu com status success operacional, sem novas coordenadas: 10 empreendimentos examinados, 8 sem coordenadas extraíveis dos mapas oficiais e 2 páginas oficiais retornaram HTTP 410 e foram marcadas source_gone. A rotina não inventou coordenadas. O coletor foi atualizado para reconhecer também padrões Google Maps !2d/!3d e @lat,lon; versão implantada 7. A cobertura permanece 3/25.

## Bloqueios que impedem a conclusão

1. **Geolocalização:** apenas 3/25 empreendimentos têm coordenadas. Nominatim retornou HTTP 403 e Photon teve conexão recusada; ambos permanecem desabilitados. O coletor ativo usa apenas coordenadas incorporadas em mapas oficiais. A última execução operacional foi concluída sem encontrar novas coordenadas.
2. **POIs:** 2.135 pontos estão cadastrados e todos possuem coordenadas, mas a view de 1 km cobre somente 3 empreendimentos porque apenas 3 projetos têm coordenadas. A coleta Overpass anterior teve execução bem-sucedida e inseriu os 2.135 POIs; a tentativa posterior falhou porque overpass-api.de baniu permanentemente as consultas e os endpoints alternativos responderam páginas XML/HTML de erro. A fonte permanece desabilitada. O job semanal de POI é somente auditoria de qualidade, não coleta.
3. **Estoque:** muitos projetos têm preço ou status geral, mas não confirmação primária recente de unidades específicas.
4. **Preços:** ainda existem empreendimentos sem preço recente e primário.
5. **Documentação legal:** nem todos os projetos têm registro de incorporação ou documentos legais confirmados.
6. **Aplicação:** não existe ainda projeto Flutter ou frontend funcional no repositório. app/web contém apenas arquivos estáticos de bootstrap. Não há pubspec.yaml, telas, autenticação ou pipeline de build.
7. **Publicação:** 18/25 passam no gate interno de corretor; 0/25 passam no gate público e a view pública retorna zero linhas. A view interna de prontidão e a view de prontidão por unidade têm SELECT restrito a service_role; não foram liberadas diretamente a authenticated enquanto não existir autorização/RLS por papel.

## Próximos critérios de conclusão

- Georreferenciar cada empreendimento com fonte e precisão.
- Completar contatos, CNPJ, registro legal, etapa e endereço.
- Obter preço e disponibilidade primários recentes.
- Individualizar todas as unidades que as fontes publicam, sem inventar estoque.
- Completar fotos, plantas, lazer e POIs em 1 km.
- Atingir prontidão comercial e só então liberar o catálogo público.
- Construir e testar as áreas de cliente, corretor e administração.


## Política de qualidade e publicação aprovada (13/12/2026)

Decisões aprovadas:
- **Identidade:** status partially_verified é suficiente para ficha interna quando last_verified_at está preenchido; status candidate não passa. Publicação pública exige verified.
- **Registro legal:** pendência aparece como alerta na ficha interna; publicação pública exige evidência atual de incorporação com confiança >=90, proveniente de site oficial da incorporadora ou documento municipal oficial.
- **Preço:** não é bloqueio da ficha interna. Preço só pode ser rotulado atual quando observado nos últimos 30 dias, confiança >=85 e fonte primária ou corretor responsável. Histórico permanece acessível e datado.
- **Disponibilidade:** situação comercial do empreendimento não comprova estoque de unidade. A ficha do empreendimento não é bloqueada por falta de estoque individual; publicação de unidade exige observação available vinculada à unidade, nos últimos 14 dias, confiança >=85 e fonte primária/CRM de vendas configurado.
- **Localização:** endereço textual identificado é suficiente para ficha interna; coordenadas e POIs são enriquecimento, não bloqueio.
- **Gate interno do corretor:** identidade interna validada, endereço, construtora vinculada, canal de contato e pelo menos uma tipologia.
- **Gate público:** public_listing=true, sales_status available/limited, identidade verified, last_verified_at, endereço, contato da construtora e documento oficial de incorporação verificado.
- **Resultado após migração:** 16/25 fichas internas prontas após simplificação do gate; 0/25 empreendimentos publicados; 0/119 unidades individualmente publicáveis. Os 7 restantes falham em identidade interna (7), vínculo da construtora (6), contato (6) e tipologia (1), com sobreposição.
- **Avisos não bloqueantes atuais:** coordenadas (22), POIs em 1 km (22), preço primário recente (20), documento legal verificado (18), disponibilidade primária recente (18), preço observado em 30 dias (15), referência legal informada (15), entrega (14), situação comercial (13), observação de disponibilidade em 14 dias (11), mídia (11), bairro (9) e amenidades (7).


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

**Automação:** execução a cada 3 horas, 10 candidatos por lote, até 3 páginas de diretório por execução, com cursor de paginação para percorrer continuamente os resultados. A execução atualiza clusters, cruza fontes, projeta detalhes Kenlo confirmados e tenta materializar os clusters com múltiplas fontes.

**Segurança:** o endpoint do coletor exige token interno aleatório guardado apenas no banco, em tabela com RLS e acesso revogado para usuários anon/authenticated. O token não está no repositório. O cron obtém o token diretamente do banco ao chamar a função. Teste de chamada sem token retornou HTTP 401; as chamadas autenticadas anteriores retornaram HTTP 200.

**Última execução autenticada confirmada:** 6 candidatos processados; 5 CNPJs validados; 1 novo empreendimento canônico interno materializado; zero falhas no lote; os quatro subprocessos pós-enriquecimento (vínculo cruzado, clusters, projeção Kenlo e materialização mult fonte) terminaram com sucesso.

**Limites conhecidos:** diretórios empresariais são fontes de descoberta, não prova de que a empresa possui um empreendimento novo. CNPJ ativo e endereço de filial, isoladamente, não autorizam publicação pública nem estoque disponível. A fila ainda tem candidatos pendentes de enriquecimento; a automação continuará processando os lotes a cada 3 horas. O catálogo público segue com zero linhas.
