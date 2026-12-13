# Radar Imobiliário — escopo e arquitetura v2

## Produto
Plataforma para corretores e clientes, inicialmente limitada a Campina Grande-PB. Catálogo exclusivo de imóveis novos para venda: terrenos/projetos em pré-lançamento, lançamentos, unidades na planta, obras em andamento/avançadas e empreendimentos concluídos com estoque disponível.

## Regras de qualidade
- Não misturar aluguel, revenda de usados ou imóveis sem evidência de novidade.
- Distinguir empreendimento, torre e unidade comercializável.
- Distinguir preço anunciado, preço de tabela, preço da unidade e preço transacionado.
- Disponibilidade deve ter fonte, data de observação e nível de confiança.
- Não publicar candidato não verificado como oferta confirmada.
- Preservar histórico de preço, disponibilidade e evidência.
- Atualizações devem ser idempotentes: fonte + identificador externo; empreendimento por chave canônica; unidade por chave dentro do empreendimento.
- Fotos são opcionais, mas devem preservar URL original, tipo, origem e metadados.
- POIs são georreferenciados; a view development_poi_within_1km calcula os pontos no raio de 1 km.

## Modelo inicial no Supabase
municipalities, developers, developments, development_units, amenity_catalog, development_amenities, poi_categories, points_of_interest, media_assets, data_sources, collection_runs, source_records, evidence_records, price_observations, availability_observations, collection_schedules.

## Coleta semanal
Agenda-alvo: toda segunda-feira às 06:00, America/Fortaleza. O agendamento real só deve ser ativado depois que o coletor estiver implantado, com credenciais guardadas no Vault e execução de teste. Fontes com bloqueio, login, CAPTCHA ou termos restritivos não devem ser contornadas; registrar a limitação e buscar alternativa oficial/autorizada.

## Fontes candidatas
- Sites oficiais de construtoras/incorporadoras e catálogos de empreendimentos.
- Portais e feeds imobiliários apenas quando houver acesso permitido/licenciado.
- Prefeitura de Campina Grande: licenciamento, alvarás, habite-se, uso e ocupação do solo e dados abertos.
- Receita Federal/CNPJ e cadastros públicos para qualificação empresarial.
- Cartórios/ONR, CNO, CREA/CAU e documentos públicos, respeitando disponibilidade e acesso.
- OpenStreetMap/Overpass para POIs e rede de serviços, com respeito à política de uso.
- Mapas e geocodificação com fontes que permitam armazenamento e redistribuição.
- Materiais oficiais de vendas: memorial descritivo, plantas, tabela de unidades, book e imagens.

## Próximas entregas técnicas
1. Implantar e validar o esquema.
2. Inventariar e testar fontes específicas de Campina Grande.
3. Implementar coletores por fonte com logs, retry, limites e deduplicação.
4. Configurar Edge Function + Vault + pg_cron/pg_net e validar a rotina semanal.
5. Popular somente registros sustentados por evidência; registrar lacunas em vez de inventar.
6. Expor views seguras para app de corretor e cliente.
