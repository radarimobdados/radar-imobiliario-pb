# Radar Imobiliário PB — nova rodada de fontes públicas (13/12/2026)

## Escopo desta rodada
Pesquisa em páginas públicas de construtoras, incorporadoras e imobiliárias/corretores. As informações abaixo são snapshots de descoberta, não confirmação de estoque em tempo real.

## Fontes incluídas no catálogo
- Fabiano Porto Corretor — https://fabianoportocorretor.com.br/lancamentos
- Gold Imóveis — https://goldimoveiscg.com.br/
- Aniely Imóveis — https://anielyimoveis.com.br/apartamentos/
- Colaço & Sousa — https://colacoesousa.com.br/
- Fabrício Pereira — https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios
- To You Imobiliária — https://www.toyouimobiliaria.com.br/lancamentos
- Construtora Atlantis — https://construtoraatlantis.com.br/
- Bauten — https://bauten.cc/
- Brascon — https://construtorabrascon.com.br/
- JPS Construções — https://www.jpsconstrucoes.com.br/
- Adolfo Alencar — https://adolfoalencar.com.br/
- Home Sweet Home — https://patos-pb.com.br/

Todas as fontes novas foram cadastradas como `to_review` e desativadas. Não habilitar coleta automática até avaliar termos, permissões, estabilidade e método de acesso.

## Candidatos de empreendimentos capturados
### Campina Grande
- Vitta Sudoeste 21 — anúncio a partir de R$ 175 mil; 45,43–48,82 m²; 2 quartos.
- Nóz — lofts/apartamentos; preço sob consulta.
- Jardins das Violetas — R$ 174.990–191.990; 43,77 m²; 2 quartos; entrega anunciada dez/2028.
- Vibe Residence II — a partir de R$ 198.500; entrega anunciada ago/2028.
- Imóvel nas Malvinas — a partir de R$ 172.900; 43 m²; 2 quartos; nome do empreendimento não identificado.
- Condomínio no Catolé (identificação pendente) — R$ 299.999–498.490; entrega anunciada abr/2029.
- Trend Residence — a partir de R$ 251.800; 47 m²; 2 quartos.
- Residencial Alpha das Malvinas — a partir de R$ 134.900; 41 m²; 2 quartos.
- GO Bela Vista — a partir de R$ 180.900.
- LET S Bela Vista — a partir de R$ 180.900.
- Arben — a partir de R$ 218.000.
- Inspire Itararé — preço sob consulta.

### João Pessoa
- Vertus Fascinna — 66,3–133,6 m²; 2–3 quartos; anúncio de 42 unidades; a partir de R$ 873.238; entrega anunciada ago/2031.
- Artus Vivence — 114,8–294,9 m²; anúncio de 20 unidades; a partir de R$ 2.430.938; entrega anunciada nov/2027.
- Artus Blanc — 105,1–235,1 m²; 3–4 quartos; anúncio de 34 unidades; a partir de R$ 1.720.073; entrega anunciada fev/2030.
- Atlantis Reserva — lançamento; dados comerciais detalhados não extraídos.
- Atlantis New — em construção; 21,65–51,62 m²; 1–2 quartos.
- Bauten Parque — lançamento; 65–144 m²; 2–4 quartos.
- Flow — lançamento; 29–36 m²; 1 quarto.
- Tekoá — lançamento; 26–43 m²; 2–3 quartos.
- Ceety — em obras; 23–49,76 m²; studios e 1–2 quartos.
- Maison Terrasse — pré-lançamento; 125–185 m²; 3 quartos.
- My Way — em construção; 21–60 m²; 1 quarto.
- Maison Du Parc — pronto para morar; 78,64–138,31 m²; 3–4 quartos.
- Get-A-Way — pronto para morar; 19,2–69,4 m²; 1 quarto.

### Patos
- JPS Medical Business — lançamento divulgado pela construtora; detalhes comerciais ainda pendentes.
- Terraço das Camélias — anúncios divergentes: um apresenta R$ 175 mil e outro R$ 202.490; bairros também divergem (Sete Casas/Jardim Floresta). Não tratar como preço atual; requer conciliação.

### Bayeux
- DVA Bayeux Residence Club — pré-lançamento, 96 unidades anunciadas, Centro/Av. Liberdade; página diz que plantas e condições serão divulgadas. Referência de terreno provisória.

### Santa Rita
Diretório secundário revelou nomes/SPEs: FLS Construtora (Casas A e B), Alpha Engenharia (Residencial Alpha IV), DCP Construções (Residencial Ushuaia), VNS (Plano de Vida VIII), Residencial Aretha SPE e Construtora Paiva Martins. CNPJs aparecem em diretório de terceiros e ainda não foram verificados diretamente na Receita Federal. Manter como candidatos de empresa, sem confirmar projetos.

## Tratamento de qualidade
- Todos os snapshots são `unverified`.
- Preços são valores anunciados/faixas de anúncio, não cotação de unidade específica.
- Contagens de unidades em portais de corretores não equivalem a estoque confirmado.
- Datas de entrega são declarações da fonte e precisam de atualização/validação.
- Divergências entre anúncios devem permanecer registradas; não escolher arbitrariamente um valor.
- Cabedelo aparece como mercado adjacente em alguns portais, mas não integra as cinco cidades-alvo do Radar.

## Estado verificado no banco após a rodada
- 57 fontes cadastradas.
- 99 registros brutos.
- 99 evidências após completar os snapshots desta rodada.
- 184 candidatos no total: 170 em revisão e 14 aceitos na triagem inicial.
- 0 empreendimentos confirmados na tabela `developments`.
- 0 unidades e 0 ofertas na tabela `units` / `unit_offers`.
- 0 endpoints de coleta habilitados.

## Limitação operacional
A pesquisa e os snapshots foram inseridos no banco nesta rodada. Ainda não há coletor de produção, Edge Function implantada ou agendamento semanal no Supabase. A automação semanal do ChatGPT é uma rotina separada e não deve ser confundida com um worker do banco. Os inserts desta rodada ainda precisam ser consolidados em migration SQL idempotente versionada no GitHub para reprodutibilidade completa.
