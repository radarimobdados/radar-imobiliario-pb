# Avaliação de fontes municipais — Radar Imobiliário PB
Data: 2026-12-13

## Evidência oficial encontrada
- João Pessoa: a Carta de Serviços SEPLAN 2026 informa que o protocolo de licença para construção é feito pelo Aprova Digital e exige login; acompanhamento ocorre na plataforma. A prefeitura publicou modernização do licenciamento. Isso confirma a existência do sistema, não uma API pública de consulta em lote.
- Campina Grande: a prefeitura informa que o DNR usa a plataforma 1Doc para pré-análise, regularização, licenciamento e Habite-se. Não foi identificado endpoint público estruturado de exportação em lote.
- Bayeux: a página oficial de licenciamento ambiental disponibiliza checklists, requerimentos e modelos. Isso não é uma base de licenças emitidas nem prova de disponibilidade de API.
- Santa Rita: a central 1Doc foi mapeada, mas ainda falta comprovar catálogo público estruturado e termos de acesso.
- Patos: Portal de Serviços e Diário Oficial identificados; formato e endpoint de consulta pública em lote ainda precisam ser tecnicamente validados.

## Alteração aplicada no banco
Os conectores municipais relevantes foram movidos de `planned` para `authorization_required` e continuam desabilitados. A configuração registra a próxima condição: identificar API, exportação pública ou feed oficial e validar termos de uso. A cobertura municipal foi anotada com o que a evidência realmente comprova.

## Regra de automação
Não acessar processos autenticados, dados pessoais, CAPTCHA ou áreas privadas. Não tratar checklist, notícia ou protocolo como registro de empreendimento. Somente documentos/atos efetivamente públicos poderão gerar evidências ou candidatos, sempre com URL, data e fonte.

## Fontes
- João Pessoa — Carta de Serviços SEPLAN 2026: https://www.joaopessoa.pb.gov.br/wp-content/uploads/2026/04/seplan-carta-de-servicos-2026.pdf
- João Pessoa — modernização do licenciamento: https://www.joaopessoa.pb.gov.br/noticias/cicero-lucena-apresenta-novo-sistema-digital-para-agilizar-emissao-de-alvaras-em-joao-pessoa/
- Campina Grande — serviços DNR/1Doc: https://campinagrande.pb.gov.br/prefeitura-disponibiliza-servicos-que-orientam-sobre-normas-para-regularizar-imoveis-em-campina-grande/
- Bayeux — Licenciamento Ambiental: https://bayeux.pb.gov.br/licenciamento-ambiental/
- Paraíba — API Dados Abertos CODATA: https://api.dadosabertos.codata.pb.gov.br/

## Próxima frente
Validar a API de Dados Abertos CODATA como fonte estadual de empresas ativas e despesas/contratos públicos; se houver endpoints documentados, filtros por município e licença de uso clara, implementar adaptador independente, sem misturar cadastro empresarial com empreendimento imobiliário.
