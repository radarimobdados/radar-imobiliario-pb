# Radar Imobiliário PB — escopo de produto vigente

**Versão vigente em 13/12/2026**  
**Área de operação:** exclusivamente Campina Grande/PB.

## Missão

Construir uma base comercial confiável de empreendimentos novos e imóveis novos à venda em Campina Grande. A meta é chegar à máxima completude possível — idealmente 100% dos campos relevantes — com origem, data e evidência para cada informação. Não preencher dados ausentes por suposição.

## Limites do produto

Inclui:
- Pré-lançamentos, lançamentos, obras em andamento e empreendimentos concluídos que ainda tenham venda de unidades novas.
- Apartamentos, casas, loteamentos, terrenos e unidades comerciais novas.
- Incorporadoras, construtoras, SPEs, CNPJs, contatos comerciais e relações societárias.
- Registro de incorporação, alvarás, licenças, habite-se e demais documentos públicos relevantes.
- Tipologias, plantas, áreas, quartos, suítes, banheiros, vagas, andares, unidades individuais, preços e disponibilidade.
- Fotos, vídeos, plantas, memoriais, diferenciais e lazer.
- POIs em raio de 1 km, com categoria, distância e fonte.
- Histórico de mudanças e auditoria de cada coleta.

Não inclui:
- Outros municípios da Paraíba.
- Imóveis usados de revenda.
- Aluguel.
- Disponibilidade inventada a partir de anúncio antigo ou tabela sem status de estoque.

## Perfis e experiência

### Cliente
Pesquisa apenas empreendimentos aprovados para publicação. Filtros por bairro, tipo, etapa, preço, tipologia e características. A ficha pública deve apresentar fotos, plantas, localização, diferenciais, preço com data de observação e disponibilidade confirmada.

### Corretor
Consulta o catálogo interno, ficha comercial completa, contato da incorporadora, tipologias, unidades, histórico de preços, estoque confirmado, documentos, mídia, lazer e POIs. Também enxerga pendências e nível de confiança.

### Administração
Monitora fontes, execuções, candidatos, deduplicação, CNPJs, evidências, qualidade, agenda semanal e publicação.

## Critério de verdade

Cada dado deve ser classificado como:
- Confirmado por fonte primária.
- Confirmado por fonte pública secundária.
- Reportado, ainda sem confirmação primária.
- Desconhecido/não publicado.
- Conflitante entre fontes.

Preço e disponibilidade são observações datadas. Endereço, estágio, registro e incorporadora também precisam de evidência. Conflitos não devem ser apagados: devem ser registrados e resolvidos com fonte mais forte.

## Coleta e atualização

A coleta semanal ocorre às segundas-feiras, no fuso America/Fortaleza. As fontes são consultadas por coletores específicos e pela descoberta geral. O processo deve:

1. Descobrir novas fontes e empreendimentos.
2. Atualizar registros existentes por identidade externa e chave canônica.
3. Evitar duplicidade.
4. Guardar payload, hash, URL, data e evidência.
5. Verificar CNPJ e relações entre matriz/filial.
6. Atualizar CRM e tabelas comerciais oficiais.
7. Consolidar candidatos e matches entre fontes.
8. Atualizar dados de localização e entorno.
9. Recalcular qualidade e prontidão comercial.
10. Publicar apenas o que passar no gate.

## Arquitetura atual

Supabase/PostgreSQL é a fonte de verdade. Edge Functions fazem coleta; pg_cron agenda os processos. GitHub mantém migrations, funções e documentação. RLS está habilitado nas 25 tabelas públicas.

Views centrais:
- public_development_catalog
- internal_development_catalog
- development_broker_readiness
- development_data_quality
- developer_contact_directory
- developer_cnpj_latest
- development_unit_type_catalog
- development_poi_summary_1km
- development_poi_within_1km
- data_source_health
- discovery_candidate_rollup
- development_candidate_cluster_summary

## Situação atual

Em 13/12/2026:
- 25 empreendimentos canônicos; 19 parcialmente verificados e 6 ainda classificados como candidatos.
- 8 com status comercial available, 4 limited e 13 unknown.
- 0 empreendimentos aprovados para corretor.
- 0 registros na view pública.
- 56 desenvolvedores; 42 CNPJs com verificação registrada.
- 81 fontes, 72 habilitadas.
- 377 candidatos e 68 matches confirmados.
- 559 registros de fonte e 2.018 evidências.
- 131 tipologias, 119 unidades individuais, 147 observações de preço e 36 de disponibilidade.
- 2.135 POIs, mas apenas 276 associações em 1 km para 3 empreendimentos.
- 118 ativos de mídia e 320 associações de amenidades.

A tabela oficial de preços do Residencial Leidson Farias, de 25/11/2026, permitiu registrar 116 unidades individualizadas e seus preços. Como o documento não informa o estado de cada unidade, nenhuma delas foi marcada como disponível.

## Pendências de maior impacto

1. Geocodificar os 22 empreendimentos restantes com precisão e evidência, sem publicar coordenadas aproximadas como exatas.
2. Completar estoque primário e atual de cada empreendimento e, quando publicado, de cada unidade.
3. Completar preços recentes para os projetos que ainda só têm valores antigos ou secundários.
4. Completar registros legais, CNPJ e contatos comerciais.
5. Aumentar a cobertura de fotos, plantas, memoriais e lazer.
6. Ampliar POIs em 1 km após coordenadas confiáveis.
7. Construir e testar a interface web/PWA e as áreas de cliente, corretor e administração.
8. Testar RLS e autorização de papéis antes de qualquer publicação.

## Regra de conclusão

O projeto não será declarado concluído apenas porque os coletores executaram com sucesso. A conclusão depende de dados completos, atualizados, evidenciados, geolocalizados e aprovados pelo gate comercial, além de uma aplicação funcional e testada.
