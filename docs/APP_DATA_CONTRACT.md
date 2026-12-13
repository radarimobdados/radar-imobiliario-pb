# Radar Imobiliário PB — contrato de dados do aplicativo

## Projeto e integração

- Supabase URL: https://eftakdnrioyeuwtxbpzv.supabase.co
- Project ref: eftakdnrioyeuwtxbpzv
- Tipos TypeScript gerados: `src/types/supabase.ts`
- Use somente a publishable/anon key no cliente. Nunca inclua `service_role`, segredo de cron ou tokens em app web/mobile.

## Views de leitura

### Para a área interna autenticada (staff/admin)
As views abaixo têm `security_invoker=true`; as políticas RLS das tabelas-base continuam valendo. O acesso SELECT foi concedido a `authenticated`.

| View | Uso |
|---|---|
| `app_radar_city_summary` | KPIs por cidade, candidatos, empreendimentos, unidades individualizadas, total de unidades declaradas, ofertas, última coleta e indicadores. |
| `app_radar_candidates` | Fila de prospecção, fonte, link original, payload bruto, status de revisão. |
| `app_radar_developments` | Cadastro de empreendimentos com contagem de evidências. |
| `app_radar_market_indicators` | Série de indicadores, período, valor, abrangência, fonte, confiança, permissão da fonte e `is_publishable`. |
| `app_radar_source_coverage` | Cobertura e situação das fontes por município. |
| `app_radar_collector_health` | Saúde dos coletores/endpoints e últimas execuções. |

Acesso interno depende de `is_staff()` / `is_admin()` nas tabelas-base. Usuário autenticado comum não deve receber acesso a candidatos, payloads brutos ou fontes internas.

### Para a experiência pública
- `app_published_developments` é a view pública de empreendimentos liberados.
- A publicação exige `is_published=true`, `is_new_property=true` e `verification_status='verified'`.
- Unidades e ofertas seguem políticas que só permitem leitura pública quando associadas a empreendimento publicado e verificado.
- Não consultar diretamente `developments` para contornar a view pública.

## Consultas TypeScript

```ts
import { createClient } from '@supabase/supabase-js'
import type { Database } from './types/supabase'

export const supabase = createClient<Database>(
  import.meta.env.VITE_SUPABASE_URL,
  import.meta.env.VITE_SUPABASE_ANON_KEY
)

// Painel por município — exige sessão staff/admin.
const { data: cities, error: citiesError } = await supabase
  .from('app_radar_city_summary')
  .select('*')
  .order('municipality_name')

// Indicadores históricos com rastreabilidade.
const { data: indicators, error: indicatorsError } = await supabase
  .from('app_radar_market_indicators')
  .select('*')
  .eq('municipality_name', 'João Pessoa')
  .order('observed_date', { ascending: false })

// Fila de revisão — somente equipe autorizada.
const { data: candidates, error: candidatesError } = await supabase
  .from('app_radar_candidates')
  .select('candidate_id,candidate_name,candidate_type,municipality_name,review_status,source_name,source_url,candidate_payload')
  .eq('municipality_name', 'Campina Grande')
  .eq('review_status', 'needs_review')
  .order('created_at', { ascending: false })

// Catálogo público.
const { data: published, error: publishedError } = await supabase
  .from('app_published_developments')
  .select('*')
  .order('municipality_name')
```

## Definições que o app deve preservar

- `verified`: confirmação documental suficiente para os campos específicos registrados; não significa estoque atual.
- `partially_verified`: há evidência primária, mas faltam campos ou há divergência a resolver.
- `needs_review`: pista/candidato; não exibir como lançamento confirmado.
- `total_units`: total declarado para o empreendimento, não linhas de unidades individualizadas. No resumo municipal, `declared_unit_count` soma esses totais; `unit_count` conta apenas unidades individualizadas cadastradas.
- `units`: cadastro de unidades individuais. Não gerar unidades fictícias a partir de um total agregado.
- `unit_offers`: oferta observada com preço e data; preço sem data/fonte não deve ser tratado como atual.
- `source_url` e `metadata`: manter no detalhe do registro para auditoria.
- Indicadores com município nulo são agregados multi-cidade e não podem ser distribuídos artificialmente por município.\n- Para mostrar um indicador como dado confiável, filtrar `is_publishable=true`; fontes em `to_review` ficam visíveis apenas para análise interna, mesmo que tenham valores preenchidos.\n- `indicator_count` conta observações totais; `verified_indicator_count` conta observações de fonte pública ativa com confiança oficial/alta; `pending_indicator_count` indica observações cuja fonte ainda precisa de revisão.
- Contratações públicas, CNPJs e anúncios são pistas; não são prova automática de lançamento privado, alvará ou disponibilidade.

## Estado da base em 13/12/2026

| Município | Candidatos | Empreendimentos cadastrados | Verificados | Última coleta PNCP |
|---|---:|---:|---:|---|
| João Pessoa | 81 | 1 | 0 | sucesso; 30 registros vistos |
| Campina Grande | 82 | 0 | 0 | sucesso; 5 registros vistos |
| Santa Rita | 36 | 0 | 0 | sucesso; 3 registros vistos |
| Bayeux | 14 | 2 | 2 | sucesso; 1 registro visto |
| Patos | 22 | 2 | 2 | sucesso; 0 registros vistos |

Os dois empreendimentos de Patos somam 688 unidades habitacionais públicas MCMV-FAR. Bayeux tem 144 unidades do Residencial Top Life I (CEHAP) e 96 do DVA Bayeux Residence Club (pré-lançamento privado), totalizando 240 unidades declaradas; apenas o DVA está publicado na view pública, com status pré-lançamento e sem preço/estoque individual confirmado. João Pessoa tem Atlantis Reserva Cabo Branco com evidência de licença municipal e página da incorporadora; o cadastro está parcialmente verificado por divergência de numeração do endereço. Os totais agregados não são estoque individual disponível. No momento há 928 unidades declaradas em empreendimentos verificados de Patos e Bayeux, mas zero unidades individualizadas e zero ofertas cadastradas.

## Coletores e cobertura

- PNCP público: cinco endpoints municipais, um por cidade, execução semanal escalonada; registros são leads de obras/contratações públicas, não confirmação de empreendimentos privados.
- Banco Central SGS: IPCA mensal validado; a série Selic apresentou retorno futuro inválido em teste e não deve ser exibida como observação válida até corrigida.
- CRECI 360: dados públicos de João Pessoa/Cabedelo carregados para setembro e outubro/2026. O PDF público consultado não desagrega Campina Grande, Santa Rita, Bayeux ou Patos. Campina Grande tem anúncio institucional de expansão do índice, mas não foram encontrados dados mensais públicos desagregados no relatório acessível. Indicadores municipais da Gruvia permanecem em `to_review` e não devem ser apresentados como dados validados.
- Fontes que exigem autenticação, CAPTCHA ou permissão permanecem fora da automação.

## Critério para liberar a versão pública

Antes de publicar um empreendimento, confirmar identidade, município, endereço, incorporador, evidência documental primária, status de obra, tipologia e autorização de uso das imagens/dados. Estoque e preço exigem observação recente, fonte comercial identificada e data de captura.
