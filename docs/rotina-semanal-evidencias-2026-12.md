# Rotina semanal de evidências — Radar Imobiliário PB

Data de referência: 2026-12-12

## Escopo
João Pessoa, Campina Grande, Santa Rita, Bayeux e Patos. Priorizar empreendimentos novos, lançamentos, licenças, alvarás, registros de incorporação, andamento de obras, preços anunciados e disponibilidade declarada.

## Rotina recorrente
Foi criada uma revisão semanal para segunda-feira às 08:00 (America/Fortaleza). A revisão deve:
1. Reabrir candidatos e evidências existentes antes de incluir registros.
2. Pesquisar apenas páginas públicas e fontes cujo acesso seja permitido.
3. Capturar URL, data, snapshot bruto, escopo da afirmação e nível de verificação.
4. Comparar alterações e evitar duplicidades.
5. Separar preço anunciado, estimativa de mercado e preço efetivo por unidade.
6. Não tratar publicidade como estoque disponível.
7. Não ativar endpoints ou mudar permissões sem validação técnica e de acesso.
8. Não fazer consulta em massa de CNPJ; verificação apenas sob demanda para empresa já identificada.
9. Manter candidato em revisão quando faltarem documentos ou confirmação independente.
10. Reportar fontes indisponíveis, divergências, falhas e dados alterados.

## Evidência DVA capturada
Página pública institucional: https://www.dvaconstrutora.com.br/

Foram anexados snapshots brutos e registros de evidência não verificados para:
- DVA Bayeux Residence Club — Centro, Bayeux; a página apresenta como lançamento/em breve e anuncia 96 unidades.
- DVA Cristo Redentor Residence Club — Cristo Redentor, João Pessoa; página indica fase de fundação e 2 quartos/1 suíte.
- DVA Home Lux — Tambauzinho, João Pessoa; página indica fase de acabamento e plantas sob consulta.

Essas afirmações são autorrelato comercial da incorporadora. Não comprovam, por si só, registro de incorporação, alvará, licença, conclusão da obra ou disponibilidade atual de unidades. Os três registros permanecem como candidatos e suas evidências estão marcadas como `unverified`.

## Estado operacional
A rotina semanal de revisão e pesquisa foi agendada. Isso não equivale ainda a um coletor técnico contínuo executado dentro do Supabase. As fontes com acesso/termos/parser não validados permanecem desabilitadas. A implantação de coletores no backend exige endpoint autorizado, parser testado, idempotência, logs, alertas e teste de falha/recuperação.

## Próximos critérios para confirmação
Um empreendimento só deve ser promovido para cadastro confirmado após conciliação de identidade, município/endereço e evidência suficiente. Priorizar:
- Registro de incorporação e matrícula/registro imobiliário;
- Alvará de construção e licença ambiental quando aplicável;
- Página institucional oficial com identificação consistente;
- Evidência de andamento de obra recente;
- Tabela comercial datada para preço anunciado;
- Confirmação de disponibilidade vinculada a unidade específica e data de consulta.
