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
| Empreendimentos prontos para corretor | 0 |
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

A view development_data_quality agora calcula 18 critérios por empreendimento, agregando cada domínio separadamente para evitar multiplicação de linhas. Na conferência: média de completude 52,7%, melhor resultado 77,8%, 25 linhas de qualidade, nenhum empreendimento aprovado para corretor e nenhuma identidade marcada como verificada.

A nova tentativa de geocodificação oficial foi concluída sem novas coordenadas: 10 empreendimentos examinados, 8 sem coordenadas extraíveis dos mapas oficiais e 2 páginas oficiais retornaram HTTP 410. A rotina não inventou coordenadas; o coletor foi ajustado para marcar páginas retiradas e não repetir esses erros.

## Bloqueios que impedem a conclusão

1. **Geolocalização:** apenas 3/25 empreendimentos têm coordenadas. Nominatim retornou HTTP 403. O coletor agora tenta coordenadas incorporadas em mapas oficiais e Photon como fallback; ainda não há execução bem-sucedida confirmada dessa nova versão.
2. **POIs:** 2.135 pontos estão cadastrados, mas a view de 1 km cobre somente 3 empreendimentos. A fonte Overpass antiga está desabilitada; a auditoria de qualidade não substitui coleta nova.
3. **Estoque:** muitos projetos têm preço ou status geral, mas não confirmação primária recente de unidades específicas.
4. **Preços:** ainda existem empreendimentos sem preço recente e primário.
5. **Documentação legal:** nem todos os projetos têm registro de incorporação ou documentos legais confirmados.
6. **Aplicação:** não existe ainda projeto Flutter ou frontend funcional no repositório. app/web contém apenas arquivos estáticos de bootstrap. Não há pubspec.yaml, telas, autenticação ou pipeline de build.
7. **Publicação:** 0/25 passam no gate mínimo de corretor e a view pública retorna zero linhas.

## Próximos critérios de conclusão

- Georreferenciar cada empreendimento com fonte e precisão.
- Completar contatos, CNPJ, registro legal, etapa e endereço.
- Obter preço e disponibilidade primários recentes.
- Individualizar todas as unidades que as fontes publicam, sem inventar estoque.
- Completar fotos, plantas, lazer e POIs em 1 km.
- Atingir prontidão comercial e só então liberar o catálogo público.
- Construir e testar as áreas de cliente, corretor e administração.
