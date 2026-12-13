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
- **Resultado após migração:** 18/25 fichas internas prontas; 0/25 empreendimentos publicados; 0/119 unidades individualmente publicáveis. Os 7 restantes falham em identidade interna (7), vínculo da construtora (6), contato (6) e tipologia (1), com sobreposição.
- **Avisos não bloqueantes atuais:** coordenadas (22), POIs em 1 km (22), preço primário recente (20), documento legal verificado (18), disponibilidade primária recente (18), preço observado em 30 dias (15), referência legal informada (15), entrega (14), situação comercial (13), observação de disponibilidade em 14 dias (11), mídia (11), bairro (9) e amenidades (7).
