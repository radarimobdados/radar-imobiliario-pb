# Levantamento de dados reais — Radar Imobiliário PB
**Captura:** 12–13/12/2026  
**Escopo:** João Pessoa, Campina Grande, Santa Rita, Bayeux e Patos.  
**Regra:** nenhum dado agregado ou anúncio isolado é tratado como unidade disponível confirmada.

## Resumo da revisão
- O Supabase já contém catálogo de fontes, 5 municípios, 112 candidatos de descoberta, 8 empresas, indicadores CRECI 360° de setembro/outubro e evidências oficiais CEHAP.
- A estrutura de empreendimentos, unidades e ofertas está vazia: não há empreendimento confirmado, unidade individualizada ou oferta validada.
- O app Flutter tem autenticação, shell e telas-base, mas módulos principais ainda são placeholders. O README declara que os conectores imobiliários, telas completas e publicação ainda precisam ser concluídos.
- Não há Edge Functions implantadas no projeto.
- Não há endpoint semanal de descoberta validado; manter fontes com permissão pendente desativadas.

## Novas capturas inseridas no banco
### Anúncios e portfólios
- Vieira & Silva Imobiliária: 5 candidatos em Campina Grande, com preço anunciado, área, quartos, previsão de entrega e atributos publicados. Faixas anunciadas:
  - Mirante da Serra, Dinamérica: R$ 211.490–230.000; 43 m²; 2 quartos; entrega prevista dez/2028.
  - Reserva Jardins, Portal Sudoeste: R$ 171.490–174.502; 43,31 m²; 2 quartos; 1 vaga; entrega abr/2027.
  - Vista Catole, Catolé: R$ 300.990–498.490; 66,4 m²; 3 quartos; 2 banheiros; 1 vaga; entrega abr/2029.
  - Lets Catole, Catolé: R$ 200.000–222.000; 40,93 m²; 2 quartos; 1 vaga; entrega dez/2027.
  - Viva Bela Vista, Bela Vista: R$ 168.900–193.000; 40,53 m²; 2 quartos; 1 vaga; entrega out/2027.
  - Há divergências textuais nos anúncios Reserva Jardins (valor isolado muito superior à faixa) e Viva Bela Vista (valor isolado diferente do mínimo); valores conflitantes foram excluídos e sinalizados.
- Fabrício Pereira Corretor: os candidatos já existentes Prestige Residence, Trend Residence, Nóz, Neo Partner Flats e Concept Garden receberam preço inicial e entrega divulgados no portfólio. Prestige tem entrega estimada em set/2026 já vencida; precisa confirmar se foi entregue e se há estoque novo. Concept Garden permanece sem tipologia confirmada.
- Colinas Engenharia: 6 candidatos de portfólio: Terraço das Oliveiras, Mirante da Serra, Terraço das Camélias, Jardins das Lavandas e Jardins das Azaleias (Patos), e Mirante do Vale (Campina Grande). Foram capturados referências de registro exibidas na página, bairros, características e subsídio CEHAP máximo anunciado de R$ 28 mil no Mirante do Vale. Preços não publicados na página.
- Todos permanecem como candidatos para revisão; os valores são preços de anúncio, não cotações de unidade ou ofertas ao vivo. A fonte e o snapshot bruto ficam vinculados no banco.

## Inteligência municipal — Gruvia
A página metodológica informa combinação de registros oficiais (RFB, IBGE, Banco Central), FipeZAP e métodos próprios; obras e construtoras atualizadas semanalmente, índice mensal, preços de mercado mensais e preço/aluguel por bairro trimestral. A própria fonte alerta que registros de obras são declarados pelas empresas e podem atrasar ou conter erros.
- João Pessoa (nov/2026): 670 obras verticais iniciadas em 12 meses; 1,5 milhão m²; 885 construtoras ativas; 79 paralisadas desde 2019 de 6.980; FipeZAP R$ 8.459/m² (+6,5% em 12 meses). Mediana de crédito popular: R$ 190 mil (novo R$ 189.417; usado R$ 192 mil; 13.969 compras até jul/2026).
- Campina Grande (nov/2026): 276 obras; 529 mil m²; 230 construtoras; 17 paralisadas de 1.676. Mediana de crédito popular: R$ 175 mil (novo R$ 175 mil; usado R$ 180 mil; 5.219 compras até jul/2026).
- Santa Rita (nov/2026): 156 obras; 22 mil m²; 63 construtoras; 12 paralisadas de 1.120. Mediana de crédito popular: R$ 175 mil (novo R$ 175 mil; usado R$ 158.500; 794 compras até jul/2026).
- Bayeux (out/2026): 14 obras; 8.107 m²; 38 construtoras; 0 paralisadas de 219. Mediana de crédito popular: R$ 200 mil (novo R$ 200 mil; 103 compras até jul/2026).
- Patos (nov/2026): 4 obras; 30 mil m²; 40 construtoras; 2 paralisadas de 62. Mediana de crédito popular: R$ 182 mil (novo R$ 180 mil; usado R$ 209 mil; 657 compras até jul/2026).
- Equivalentes de unidades calculados pela fonte a partir da área e de 65 m² por unidade são estimativas estatísticas; não devem alimentar estoque de unidades do Radar.
- As medianas de crédito popular não são preço médio de mercado. O FipeZAP por m² nesta captura só foi encontrado para João Pessoa.

## CEHAP e CRECI
- CEHAP: 8 evidências oficiais de homologação foram gravadas e vinculadas às empresas; o objeto é a seleção de empreendimentos habitacionais com unidades ofertadas à CEHAP. Isso não é confirmação de estoque comercial geral, licenças atuais ou registro de incorporação.
- CRECI 360°: indicadores públicos de setembro/outubro 2026 já estão no banco. A edição completa é restrita a corretores; usar apenas conteúdo público, sem contornar acesso.

## Fontes e limites
- Gruvia: https://gruvia.com.br/sobre
- João Pessoa: https://gruvia.com.br/pb/joao-pessoa
- Campina Grande: https://gruvia.com.br/pb/campina-grande
- Santa Rita: https://gruvia.com.br/pb/santa-rita
- Bayeux: https://gruvia.com.br/pb/bayeux
- Patos: https://gruvia.com.br/pb/patos
- Vieira & Silva: https://imobvieiraesilva.com.br/
- Fabrício Pereira: https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios
- Colinas Engenharia: https://colinasengenharia.com.br/empreendimentos-lancamentos/
- CEHAP: https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf
- CRECI 360: https://creci-pb.gov.br/indicecreci360/

## Lacunas que impedem declarar o produto 100%
1. Confirmar juridicamente e tecnicamente o acesso automatizado/termos para cada fonte; hoje as fontes de anúncios, Gruvia, CEHAP e CRECI permanecem inativas para automação.
2. Obter fontes primárias municipais de alvarás, Habite-se, processos e licenças para os cinco municípios; Aprova Digital, 1Doc, diários e SIGSUDEMA ainda não têm API pública automatizável validada.
3. Confirmar cada empreendimento: endereço exato da obra, CNPJ/SPE responsável, registro de incorporação, alvará, licenças, status e evidência documental.
4. Coletar tabela de preço por unidade, metragem/planta, tipologia, vagas, andar, posição, condomínio, IPTU, forma de pagamento, subsídios, correção, comissão, validade da oferta e disponibilidade atual. Anúncios atuais são apenas referência.
5. Construir unidades e ofertas reais, histórico temporal de preço/disponibilidade e deduplicação entre portais.
6. Implementar e testar coletores incrementais com logs, idempotência, retentativas, alertas, heartbeat e execução semanal autorizada.
7. Completar módulos Flutter: dashboard dinâmico, revisão de candidatos, empresas, empreendimentos, unidades/ofertas, evidências/documentos, fontes/execuções, mapas, pesquisa/filtros, favoritos/notificações e RBAC.
8. Testar RLS por papel, autenticação, Storage, segurança, performance, builds Web/Android/iOS e fluxos ponta a ponta.
9. Configurar monitoramento e política de atualização de preços: anúncio pode expirar ou mudar; nunca mostrar disponibilidade antiga como atual.

## Regra para estimativas
O app deve separar:
- preço anunciado por empreendimento/unidade (fonte comercial + data);
- mediana de crédito habitacional popular (amostra e período declarados);
- índice FipeZAP por m² (cidade/período);
- estimativa comparável própria (faixa, método, amostra, data e confiança).
Não calcular preço de unidade individual sem área, tipologia, bairro e amostra comparável suficiente. Não criar ofertas a partir de médias municipais.


## Prospects de construtoras identificados
Foram acrescentados 36 candidatos de empresas a partir dos rankings municipais agregados da Gruvia, distribuídos pelos cinco municípios. Exemplos: João Pessoa (Construpav, Hope, Mrdelta, Gold, Aguiar Farias), Campina Grande (Plano Incorporações, RL Construção, Rocha Cavalcante, Colinas), Santa Rita (Plano Urbanismo, Start, Moura e Andrade), Bayeux (Serra, Âncora, Rekomende) e Patos (Adelmo Junior, Rocha Cavalcante, LCM).
Esses nomes são leads de atividade de construção, não empresas já validadas no cadastro oficial. Não foram promovidos à tabela companies e não receberam CNPJ inventado. O banco guarda a fonte, município e número agregado de obras informado, com CNPJ e situação cadastral pendentes.
