# Rodada de enriquecimento — 13/12/2026

## Escopo
Pesquisa adicional para João Pessoa, Campina Grande, Santa Rita, Bayeux e Patos. Foram priorizados indicadores de mercado, portfólios de incorporadoras, catálogos de lançamentos e pistas empresariais. Cabedelo aparece apenas como mercado adjacente nos relatórios e catálogos que também o cobrem.

## Fontes consultadas e registros gravados
- CRECI-PB, Índice CRECI 360°, publicação de 25/11/2026 com referência setembro/2026: https://creci-pb.gov.br/lancamentos-imobiliarios-em-joao-pessoa-batem-recorde-do-ano-em-setembro-aponta-indice-creci-360/
  - Snapshot agregado: 316 unidades lançadas em João Pessoa; VGL de R$ 231,13 milhões; 144 lançamentos em Cabo Branco; 170 construtoras, 385 empreendimentos e 8.277 unidades na amostra declarada.
  - Cabedelo: 72 unidades vendidas e nenhum lançamento no mês, segundo o relatório.
  - Limite: não identifica estoque nominal por empreendimento e não cobre todas as cinco cidades.
- BIOCASA IMOB, catálogo filtrado João Pessoa: https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&faixa=-1000000
  - Snapshot de 49 lançamentos filtrados, com exemplos de preço inicial, área, dormitórios e entrega declarada.
  - Preço de portal não é cotação de unidade nem disponibilidade confirmada.
- DVA Construtora, portfólio: https://www.dvaconstrutora.com.br/
  - Snapshot do portfólio declarado e do DVA Bayeux Residence Club (Centro, Bayeux; 96 unidades declaradas; lançamento/em breve), além de projetos em João Pessoa e Cabedelo.
  - Estágio de obra e totais são declarações da empresa, não vistoria independente.
- To You Imobiliária, catálogo: https://www.toyouimobiliaria.com.br/lancamentos
  - Snapshot de 27 anúncios declarados e amostra de cinco listagens com preço inicial e disponibilidade anunciada.
  - Estoque e preços precisam de confirmação por unidade com a incorporadora.
- Diretório secundário CNAE 4110700: https://xcnpj.com.br/segmento/cnae-4110700?uf=PB
  - Oito pistas de empresas em Santa Rita, Campina Grande, Bayeux e Patos foram registradas como candidatas empresariais.
  - CNPJs e situação cadastral não foram verificados na Receita Federal; não usar como confirmação legal.

## Novos leads empresariais em revisão
- Santa Rita: FLS Construtora e Incorporadora; DCP Construções e Serviços; Alpha Engenharia, Construção e Incorporação; VNS Construtora e Incorporadora.
- Campina Grande: Vivat Construções e Engenharia; Plano Incorporações.
- Bayeux: Construtora Toque Final.
- Patos: Agmarinho Construções.

Todos permanecem como `needs_review`; o diretório secundário não é prova de situação cadastral ou atuação imobiliária atual.

## Automação semanal
A automação existente **Radar PB — revisão semanal** foi atualizada, mantendo segunda-feira às 08:00 (America/Fortaleza). O prompt agora exige pesquisa multi-fonte, comparação com candidatos existentes, snapshots/evidências com URL e datas, deduplicação, registro de divergências e versionamento das alterações no GitHub.
Próxima execução informada: 14/12/2026 às 08:00. O histórico ainda não apresenta execução concluída.

## Estado do banco após esta rodada
- Fontes: 69
- Registros brutos: 130
- Evidências: 130
- Candidatos: 210
- Candidatos em revisão: 194
- Aceitos na triagem inicial: 14 (não equivalem a empreendimentos legalmente confirmados)
- Candidatos empresariais: 50
- Empreendimentos confirmados: 0
- Unidades: 0
- Ofertas: 0
- Endpoints de coleta habilitados: 0

## Pendências críticas
1. Validar CNPJs dos leads empresariais na fonte oficial da Receita Federal, sob demanda.
2. Obter matrículas/registro de incorporação, alvarás e licenças por empreendimento.
3. Confirmar preços e disponibilidade diretamente por unidade.
4. Investigar indicadores equivalentes para Campina Grande, Santa Rita, Bayeux e Patos.
5. Validar termos e meios de acesso de cada fonte antes de ativar coletores.
6. Implementar e testar o coletor cloud idempotente; a automação ChatGPT semanal não substitui o worker do Supabase.

Nenhum endpoint foi ativado e nenhuma informação de portal foi promovida a estoque confirmado.
