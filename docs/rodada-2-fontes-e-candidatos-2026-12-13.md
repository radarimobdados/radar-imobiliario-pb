# Rodada 2 — fontes de construtoras e catálogo de lançamentos (13/12/2026)

## Fontes e evidências
Nova rodada adicionou fontes para:
- Wanderley Construções (Campina Grande): https://wanderleyconstrucoes.com.br/
- BIOCASA Imob (catálogo João Pessoa): https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&uf=PB
- Pistas institucionais para MH Construtora, Planta Construtora, Nordeste Incorporações, Portomar, MGA e Construtora Tropical.

A fonte BIOCASA exibe 60 lançamentos em João Pessoa na consulta pesquisada; 46 aparecem como ainda não entregues. O portal também informa distribuição por estágio, bairros, preço inicial, área e entrega. São números do catálogo comercial, não uma contagem independente de estoque. A página pode alterar preços e filtros ao longo do tempo.

A Wanderley apresenta em seu site oficial Let’s Bela Vista, Celebra Liberdade e Let’s Catolé como lançamentos e Arben Residencial na seção de obras. O site mostra tipologia de 2 quartos e 1 vaga para os três lançamentos. Isso confirma divulgação no portfólio, não disponibilidade de unidades.

## Candidatos adicionados
- Campina Grande: Let’s Bela Vista, Celebra Liberdade, Let’s Catolé, Arben Residencial, Mirante Golden Residence, UNI 501 e Nóz.
- João Pessoa: Oikos Bessa, Lumière Bessa, Elevare Altiplano, Vicenzo Residencial, Velaris, Ciel Domo, Eloy Residence, Samá Poesia e Hausen Mares.

Os preços, áreas e prazos são transcrições de anúncios e não cotações individualizadas. O projeto Nóz apareceu em múltiplas fontes; dois registros de vitrine foram marcados como duplicidade provável e um foi mantido como candidato principal para revisão.

## Cuidado com os domínios
Os endereços de MH Construtora, Planta, Nordeste, Portomar, MGA e Tropical foram cadastrados apenas como pistas. A titularidade dos domínios e a relação com as empresas precisam ser verificadas antes de serem consideradas fontes oficiais. Todas as fontes desta rodada permanecem `to_review` e desativadas.

## Reprodutibilidade
Migration aplicada no Supabase e versionada no GitHub:
- `supabase/migrations/20261213033000_seed_round_2_builder_and_listing_discoveries.sql`
- Commit: `550f5084a93263caacb8fe058b18b622196e2ac9`

## Contagem verificada após a rodada
- 67 fontes
- 115 registros brutos
- 115 evidências
- 200 candidatos
- 184 aguardando revisão
- 2 marcados como duplicidade provável
- 14 aceitos na triagem inicial
- 0 empreendimentos confirmados
- 0 unidades
- 0 ofertas
- 0 endpoints habilitados

## Próxima barreira técnica
Ainda não existe coletor de produção implantado, endpoint aprovado para execução recorrente, nem pipeline de confirmação comercial/legal. O catálogo do Radar não deve mostrar candidato como estoque disponível até haver evidência e validação suficientes.
