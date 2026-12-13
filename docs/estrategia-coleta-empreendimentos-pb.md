# Estratégia de coleta — Campina Grande/PB

**Atualizada em 13/12/2026**  
**Escopo territorial único:** Campina Grande, Paraíba, IBGE 2504009.

## Objetivo

Descobrir e manter atualizada a base de empreendimentos novos e imóveis novos destinados à venda em Campina Grande. Não coletar municípios vizinhos como área operacional e não incluir revenda de imóveis usados ou aluguel.

## Fontes prioritárias

1. Sites oficiais de incorporadoras e construtoras.
2. CRMs comerciais e catálogos de vendas publicados por incorporadoras.
3. Documentos municipais: Semanário Oficial, licenças, alvarás, habite-se e atos urbanísticos.
4. CEHAP e documentos públicos de habitação, quando relevantes para identificar projetos e situação jurídica.
5. Portais de anúncios e feeds imobiliários como descoberta secundária.
6. Corretores e imobiliárias locais como evidência secundária de preço e oferta.
7. CNPJ e cadastros públicos para validar entidades e relações societárias.
8. Mapas oficiais, geocodificação e bases geoespaciais para endereço e POIs.

## Hierarquia de evidência

- Fonte primária: incorporadora, CRM oficial, documento público emitido pelo órgão competente.
- Fonte secundária: portal, imobiliária ou corretor.
- Fonte de descoberta: indexadores, páginas de busca e diretórios.

Fontes secundárias podem revelar oportunidades, mas não devem confirmar estoque individual quando não publicam uma confirmação recente da incorporadora.

## Pipeline semanal

Segunda-feira, fuso America/Fortaleza:
- Descoberta geral de fontes e candidatos.
- Detalhamento Kenlo e Yincorp.
- Verificação CNPJ.
- Atualização dos CRMs comerciais da Colinas.
- Atualização da tabela oficial de unidades/preços do Residencial Leidson Farias.
- Leitura do Semanário Oficial e de documentos CEHAP.
- Deduplicação e consolidação de candidatos.
- Geocodificação de endereços.
- Materialização das views internas e projeção do catálogo público.
- Auditoria de qualidade de POIs.

## Idempotência

- Usar external_id e payload_hash em source_records.
- Usar canonical_key para empreendimento.
- Usar identity_key para unidade individual.
- Usar chaves externas por fonte para candidatos e tipologias.
- Atualizar o registro existente quando a fonte mudar; manter observações históricas de preço e disponibilidade.
- Não duplicar empreendimento só porque apareceu em outro portal.

## Regras de dados

- Não inferir disponibilidade a partir de preço.
- Não interpretar destaque de cor em PDF como unidade disponível sem legenda.
- Não transformar planta/tipologia em unidade individual.
- Não usar endereço incompleto para afirmar coordenada precisa.
- Não descartar divergências de endereço, pavimentos, entrega ou estágio; registrar as duas fontes e manter a pendência.
- Não publicar candidatos nem empreendimentos sem gate comercial.

## Limitações técnicas identificadas

- A fonte Overpass anterior foi desabilitada após bloqueios. A auditoria atual de POIs não coleta novos pontos.
- O Nominatim respondeu HTTP 403 no ambiente de execução. A rotina de geocodificação foi ajustada para procurar coordenadas em mapas oficiais e usar Photon como fallback, mas ainda requer execução bem-sucedida comprovada.
- Apenas 3 empreendimentos possuem coordenadas na última auditoria; a view de POIs em 1 km cobre somente esses empreendimentos.
- Não usar endpoints públicos de geocodificação em volume ou fora dos limites publicados pelo provedor.

## Critério de conclusão

A coleta não é considerada concluída por ter retornado HTTP 200. É necessário confirmar registros inseridos/atualizados, ausência de duplicidade, fonte, data, confiança, cobertura e pendências. O catálogo público permanece fechado até a aprovação pelo gate.
