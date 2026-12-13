# Estado operacional do Radar Imobiliário PB — 13/12/2026

## Escopo
João Pessoa, Campina Grande, Santa Rita, Bayeux e Patos. O produto acompanha empreendimentos novos, empresas, evidências documentais, anúncios de preço e disponibilidade; não mistura revenda/locação com estoque novo.

## Fontes municipais mapeadas nesta rodada
- João Pessoa: Aprova Digital / SEPLAN — Carta de Serviços 2026 informa que licenças de construção e acompanhamento de tramitação passam pelo Aprova Digital. O acesso operacional exige login; nenhum endpoint público de consulta automatizada foi validado.
- Campina Grande: DNR / 1Doc — Prefeitura informa pré-análise, licenciamento e Habite-se por 1Doc. Não foi validado endpoint público de consulta automatizada.
- Bayeux: Decreto Municipal 546/2025 disciplina Habite-se e exige, entre outros, alvará de construção, vistoria técnica e licença ambiental ou dispensa. O portal de atos públicos está mapeado; consulta de processos não validada.
- Patos: Portal da Transparência oferece busca pública, obras públicas e obras paralisadas. Obras públicas não são tratadas como empreendimentos privados; Diário Oficial é fonte contextual.
- Santa Rita: fonte municipal de licenciamento ainda não validada nesta rodada.

Todos os quatro novos registros foram adicionados a `sources` e à matriz de cobertura. Permanecem `permission_status=to_review`, `is_active=false`; nenhum endpoint foi habilitado.

## Triagem de candidatos
Foram aceitos como candidatos de identidade/ anúncio 14 registros:
- 6 do portfólio Colinas Engenharia;
- 5 anúncios da imobiliária Vieira & Silva;
- 3 alegações de portfólio DVA Construtora.

O estado `review_status=accepted` significa apenas que o registro merece permanecer no funil como candidato com evidência pública inicial. Não significa registro de incorporação confirmado, alvará validado, obra inspecionada, preço vigente ou estoque disponível. Esses campos continuam pendentes.

## Estado do banco após a rodada
- 45 fontes;
- 148 candidatos (14 aceitos, 98 empreendimentos ainda em revisão, 36 empresas ainda em revisão);
- 63 evidências e 63 snapshots brutos;
- 25 indicadores de mercado e 54 observações;
- 8 empresas formais cadastradas;
- 0 empreendimentos normalizados/confirmados;
- 0 unidades;
- 0 ofertas;
- 0 endpoints habilitados;
- 0 Edge Functions implantadas;
- 0 execuções de coleta em estado running.

## Recorrência
A revisão Radar PB — revisão semanal está ativa no ChatGPT, com execução semanal às segundas-feiras às 08:00 no fuso America/Fortaleza, próxima execução em 14/12/2026. Isso é uma rotina de pesquisa e acompanhamento no ChatGPT, não equivale a um worker de coleta do Supabase.

## Bloqueios para produção automatizada
1. Aprova Digital e 1Doc exigem autenticação para fluxos de processo; não foi encontrada/validada API pública de consulta.
2. Portal Bayeux e Patos ainda precisam de validação de termos, estabilidade, endpoints e formato de exportação.
3. Santa Rita precisa de fonte municipal primária para licenças e Habite-se.
4. Nenhum parser foi aprovado em teste de ponta a ponta; por isso, endpoints continuam desabilitados.
5. O projeto Supabase ainda não tem Edge Functions; pg_cron está disponível no catálogo, mas não foi instalado nem agendado porque não existe worker seguro para executar.
6. As tabelas de unidade/oferta estão vazias: preço de anúncio não foi convertido em estoque unitário.
7. Avisos Supabase: funções SECURITY DEFINER acessíveis a anon/authenticated, proteção contra senhas vazadas desabilitada e múltiplas políticas permissivas. Não foram aplicadas alterações de segurança sem revisar o impacto funcional.

## Critério de promoção a empreendimento confirmado
Exigir evidência documental adequada, preferencialmente registro de incorporação/matrícula e alvará/licença municipal, com correspondência entre nome, SPE/incorporadora, endereço e município. Para estoque/oferta, exigir unidade identificável, tipologia/área, preço, data de captura e declaração recente de disponibilidade. Evidência de corretora ou portfólio do construtor pode confirmar que o projeto foi anunciado, mas não substitui documento legal ou confirmação comercial ao vivo.
