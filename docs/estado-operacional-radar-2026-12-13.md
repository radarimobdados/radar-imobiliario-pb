# Estado operacional do Radar Imobiliário PB — 2026-12-13

## O que está funcional agora
- Banco Supabase ativo com o modelo relacional do Radar.
- 69 fontes catalogadas e 38 endpoints cadastrados.
- 210 candidatos de descoberta: 14 aceitos para triagem posterior, 194 aguardando revisão, 2 marcados como duplicados.
- 8 empresas cadastradas como registros-base.
- Edge Function `radar-bcb-sgs-collector` ativa (versão 2).
- Cron semanal ativo: segunda-feira 08:00 America/Fortaleza.
- Duas séries oficiais do BCB/SGS estão no coletor: meta Selic (série 432) e IPCA mensal (série 433).
- IPCA: 6 observações gravadas e reexecução idempotente validada.
- Selic: API retornou datas futuras em relação à coleta; proteção rejeitou os 10 pontos e não deixou observações futuras.
- 146 registros brutos no total no banco; 60 observações de indicadores no total; 0 observações futuras.
- Índices únicos para evitar duplicidade por endpoint/identificador externo e por indicador/município/data.
- View administrativa `app_radar_collector_health` para monitoramento de execução por fonte e endpoint.

## O que ainda não está pronto
- Empreendimentos confirmados: 0.
- Unidades cadastradas: 0.
- Ofertas de unidades cadastradas: 0.
- 65 fontes estão em `to_review`; não foram ativadas por não haver validação suficiente de permissão e método de coleta.
- Apenas 2 endpoints estão habilitados. O catálogo de 69 fontes não significa que todas as fontes estejam automatizadas.
- Não existe ainda um pipeline universal seguro para portais HTML, PDFs, mapas e páginas de incorporadoras; cada adaptador precisa de análise de acesso, termos, estabilidade e extração.
- A atualização semanal de pesquisas externas no ChatGPT é separada da coleta Supabase e não grava automaticamente no banco.

## Próxima etapa para concluir o Radar completo
1. Validar permissão, estabilidade e formato de cada fonte oficial e privada.
2. Implementar adaptadores específicos por fonte aprovada, com parsing e deduplicação.
3. Automatizar enriquecimento de candidatos e vinculação de evidências sem publicar empreendimento não verificado.
4. Criar importadores permitidos para licenças, diários oficiais, portfólios e indicadores de mercado.
5. Conectar o painel Flutter às views administrativas e testar RLS por perfil.
6. Fazer execução semanal de ponta a ponta por pelo menos duas semanas e monitorar falhas.

## Segurança e custo
- Nenhuma chave de serviço ou token foi gravado no GitHub.
- Token do cron fica no Supabase Vault.
- Não há coleta em massa de CNPJ, scraping de portais com login/CAPTCHA, nem ativação de fonte marcada como restrita ou pendente.
- O desenho usa recursos Supabase existentes; consumo e limites do plano gratuito ainda precisam ser monitorados.
