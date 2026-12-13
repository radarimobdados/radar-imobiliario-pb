# Radar Imobiliário PB — catálogo inicial de fontes

Atualizado em 2026-12-12. Este catálogo é um inventário de fontes candidatas, não uma declaração de cobertura completa nem autorização automática para coleta.

## Regras de ingestão

1. Priorizar fontes oficiais e documentos primários: prefeitura, Diário Oficial, órgãos ambientais, registros públicos legitimamente acessíveis e incorporador responsável.
2. Usar portais comerciais e anúncios somente para descobrir nomes, localização, tipologia, estágio e pistas de oferta.
3. Não tratar CNAE, CNPJ ativo, anúncio, imagem promocional, alvará isolado ou licença ambiental como prova suficiente de que existe unidade nova disponível para venda.
4. Todo fato deve guardar URL/documento, fonte, data de observação, competência/data do documento, município, evidência, confiança e histórico.
5. Nunca contornar CAPTCHA, login, paywall, bloqueio, controle de acesso ou termos. Não coletar dados pessoais desnecessários.
6. O CNO da Receita exige vínculo como responsável, corresponsável ou contratante e acesso gov.br/e-CAC; portanto não é uma fonte pública geral do Radar.
7. Nenhum conector abaixo fica ativo por padrão. Revisar termos, permissões, limites, estrutura e estabilidade antes de habilitar.

## Fontes candidatas catalogadas

| Fonte | Uso pretendido | Natureza | Limite conhecido / tratamento |
|---|---|---|---|
| Receita Federal — dados abertos CNPJ | Descobrir empresas, filiais, situação cadastral, CNAEs e endereços | Oficial nacional | CNAE é apenas sinal de descoberta, nunca prova de atuação ou estoque imobiliário |

A triagem cadastral inicial considera CNAEs de incorporação (4110-7/00), construção de edifícios (4120-4/00), compra/venda de imóveis próprios (6810-2/01), loteamento de imóveis próprios (6810-2/03), corretagem de compra/venda (6821-8/01), administração imobiliária (6822-6/00) e sinais de obras/urbanização (4299-5/99 e 4213-8/00). CNAEs de aluguel (6810-2/02 e 6821-8/02) ficam fora do filtro. Mesmo os CNAEs de compra/venda, incorporação ou loteamento apenas geram candidatos; não comprovam empreendimento, unidade nova ou estoque.
| João Pessoa — Aprova Digital | Pistas públicas de alvarás, habite-se e processos urbanísticos | Oficial municipal | Portal lista serviços e consulta de processos; não automatizar login ou acessar processos privados |
| Campina Grande — 1Doc / Habite-se | Pistas de licenciamento, análise de projeto e conclusão de obra | Oficial municipal | Processos podem exigir acesso; limitar-se ao que for publicamente exposto |
| Santa Rita — portal de licitações/transparência | Diário oficial, atos, contratos e publicações de infraestrutura | Oficial municipal | O portal oficial foi citado em publicações municipais; mapear disponibilidade e rotas públicas |
| Santa Rita — despesas com obras | Contexto de investimento público e empresas contratadas | Portal de transparência municipal | Não representa empreendimentos privados nem estoque para venda |
| Bayeux — Habite-se / conclusão de obra | Evidência de conclusão e regularização de edificações | Oficial municipal | Decreto municipal 546/2025 disciplina certificado de conclusão; localizar publicações/documentos públicos |
| Bayeux — licenciamento ambiental | Evidência ambiental complementar de edificações | Oficial municipal | Checklists e documentos; licença ambiental não equivale a incorporação ou oferta |
| Patos — portal de serviços e Diário Oficial | Atos, publicações, serviços e pistas de licenciamento | Oficial municipal | Caminho público específico para alvará/habite-se ainda precisa ser mapeado |
| SUDEMA — SIGWEB / consulta de licenças | Consulta por CNPJ, nome do empreendimento, número da licença e geografia | Oficial estadual | Interface pública oferece consulta e exportação; avaliar geosserviços, termos e limites antes de automatizar |
| SUDEMA — dados e relatórios | Licenças, relatórios, normas e documentos ambientais | Oficial estadual | Evidência complementar; nem todo projeto imobiliário requer licença estadual |
| TCE-PB — GeoPB | Contexto de obras públicas, infraestrutura e transformações urbanas | Oficial estadual | Obras públicas apenas; não usar como cadastro de empreendimentos privados |
| CRECI-PB | Verificação de regularidade de corretores e pessoas jurídicas | Conselho profissional | Confirmar disponibilidade e permissões de consulta; dados de contato dependem de autorização |
| Receita Federal — CNO | Eventual documento de obra fornecido legitimamente pelo responsável | Oficial nacional restrita | Não automatizar: acesso gov.br/e-CAC e vínculo com a obra são exigidos |
| Mais Incorporadora | Descobrir lançamentos/obras e dados divulgados pelo incorporador | Site primário do mercado | Filtrar João Pessoa; projetos de Cabedelo ficam fora do escopo |
| DVA Construtora | Descobrir portfólio, lançamentos e cidades atendidas | Site primário do mercado | Confirmar cada projeto e filtrar estritamente os cinco municípios-alvo |
| Fabrício Pereira | Descobrir lançamentos em Campina Grande | Portal comercial | Fonte secundária; cruzar com incorporador e evidências oficiais |
| Biocasa Imob | Descobrir lançamentos em João Pessoa | Portal comercial | Fonte secundária; cruzar com incorporador e evidências oficiais |
| CEHAP-PB — editais e homologações habitacionais | Empreendimentos e responsáveis em programas habitacionais | Oficial estadual | Pode comprovar seleção e identidade/localização, não estoque disponível à venda |
| Plano Incorporações | Pré-lançamentos, obras e prontos em Campina Grande | Site primário do mercado | Confirmar situação atual, incorporação e unidades disponíveis |
| Patos Online — mercado imobiliário | Descobrir loteamentos e projetos locais | Imprensa local | Fonte de descoberta; confirmação documental obrigatória |
| SUDEMA — SIGWEB | Consultar licenças por CNPJ, nome, número e localização | Oficial estadual | Avaliar geosserviços e termos; licença ambiental não equivale a oferta |
| Receita — CNO | Documento cadastral de obra | Oficial nacional restrita | Exige vínculo e gov.br/e-CAC; não é fonte pública geral |
| CRECI-PB | Verificação de registro profissional e de pessoa jurídica | Conselho profissional | Confirmar canal público e autorização de divulgação de contatos |

## Cobertura municipal — estado da pesquisa

- **João Pessoa:** Aprova Digital identificado; portfólios DVA e Mais e portal Biocasa localizados; CEHAP publicou homologação do Residencial Cidade Jardim I em Gramame; ainda mapear Diário Oficial, dados urbanísticos abertos, licenças e outras incorporadoras.
- **Campina Grande:** 1Doc e serviço de Habite-se identificados; Plano Incorporações e Fabrício Pereira localizados; CEHAP publicou homologação com empreendimentos e responsáveis em Dinamérica, Aluízio Campos e Jardim Itararé. Ainda mapear Diário Oficial, dados urbanísticos e construtoras locais adicionais.
- **Santa Rita:** portal oficial de licitações/transparência referenciado em publicações municipais; consulta de despesas com obras localizada; ainda mapear serviço específico de alvará/habite-se e dados de licenciamento. CNPJ de filiais com CNAE de incorporação pode orientar descoberta, sem provar empreendimento.
- **Bayeux:** decreto municipal de Habite-se e página de licenciamento ambiental identificados; site da DVA divulga DVA Bayeux Residence Club, no Centro, como lançamento em breve; ainda mapear protocolo de alvarás e Diário Oficial estruturado.
- **Patos:** portal de serviços e Diário Oficial identificados; notícia local apontou o Loteamento Gustavo Cunha, na Alça Sudeste, com terrenos residenciais e comerciais; ainda confirmar registro, responsável, documentação e disponibilidade, além de mapear serviço específico de licenciamento/alvará/habite-se.

## Modelo de confiança recomendado

- **A — Primária oficial:** documento emitido/publicado por autoridade competente ou registro oficial verificável.
- **B — Primária do responsável:** página, tabela, memorial, material ou confirmação emitida pelo incorporador/construtor responsável.
- **C — Secundária comercial:** corretor, imobiliária, agregador ou anúncio; gera candidato e pistas, não confirmação final.
- **D — Indício:** CNAE, CNPJ, notícia, obra pública próxima, menção social ou outra pista indireta.

A publicação de empreendimento novo deve exigir evidência de identidade/localização e responsável, além de prova suficiente de que se trata de produto novo. Preço e disponibilidade devem ter data de observação recente e ser marcados como desatualizados quando vencer a janela de validade definida pelo produto. Estoque concluído só pode entrar quando houver evidência de que é novo e nunca foi vendido.

## Próximas trilhas de consulta

1. Completar a matriz de fontes por município: Diário Oficial, licenciamento urbano, alvará, habite-se, licenciamento ambiental, loteamentos/parcelamentos e geodados.
2. Mapear os portfólios diretos das incorporadoras/construtoras e cruzar os projetos com os cinco municípios.
3. Investigar fontes oficiais nacionais/estaduais para registros de incorporação, parcelamento do solo, obras e licenças, distinguindo acesso público de acesso autenticado.
4. Só depois definir conectores específicos, frequência e automação permitida.
5. Construir reconciliação de empreendimentos, unidades e ofertas com histórico, evidências e revisão humana.

## Referências consultadas

- João Pessoa — Aprova Digital: https://joaopessoa-app.aprova.com.br/
- Campina Grande — Habite-se: https://campinagrande.pb.gov.br/servicos/habite-se/
- Campina Grande — 1Doc: https://campinagrande.1doc.com.br/
- Santa Rita — Licitações: https://santarita.pb.gov.br/portal-da-transparencia/licitacoes/
- Santa Rita — despesas com obras: https://siteseticons.com.br/api/portal/MDkxNTk2NjYwMDAxNjE%3D/despesa_obras
- Bayeux — licenciamento ambiental: https://bayeux.pb.gov.br/licenciamento-ambiental/
- Bayeux — decreto de Habite-se: https://transparencia.bayeux.pb.gov.br/uploads/4808/1/atos-oficiais/2025/decretos/1760102276_decreto-municipal-n-546-de-04-de-setembro-de-2025--regulamenta-os-procedimentos-para-emissao-do-certificado-de-conclusao-de-obra.pdf
- Patos — serviços: https://patos.pb.gov.br/servicos/
- SUDEMA — SIGWEB: https://sig.sudema.pb.gov.br/mapas/
- SUDEMA — dados do cidadão: https://sudema.pb.gov.br/informacoes-ao-cidadao-1
- TCE-PB — GeoPB: https://geopb.tce.pb.gov.br/
- CRECI-PB: https://creci-pb.gov.br/
- Receita — CNO: https://www.gov.br/pt-br/servicos/consultar-cadastro-de-obra-de-construcao-civil
- Mais Incorporadora: https://maisincorporadora.com/empreendimentos/
- DVA Construtora: https://www.dvaconstrutora.com.br/
- Fabrício Pereira: https://www.fabriciopereira.com/nossos-lancamentos-imobiliarios
- Biocasa Imob: https://biocasaimob.com.br/lancamentos

- CEHAP — homologações 2026: https://cehap.pb.gov.br/anexos/cham_publico_001_2026/HOMOLOGA%C3%87%C3%95ES.pdf
- Plano Incorporações: https://planoincorporacoes.com.br/empreendimentos/
- Patos Online — Loteamento Gustavo Cunha: https://patosonline.com/noticia/282069/loteamento-gustavo-cunha-e-inaugurado-em-patos-com-mais-de-170-lotes-e-infraestrutura-completa
- SUDEMA — SIGWEB: https://sig.sudema.pb.gov.br/mapas/
- CRECI-PB: https://creci-pb.gov.br/


## Complemento de pesquisa — 12/12/2026

Na revisão mais recente, o catálogo do Supabase contém **29 fontes, 30 endpoints e 27 conectores**. Apenas o conector RFB está pronto para execução semanal; 25 conectores permanecem planejados e um exige autorização. Os endpoints municipais e comerciais continuam desabilitados até revisão de acesso. O inventário abaixo documenta uma etapa anterior da pesquisa:

| Fonte adicionada | Uso | Confiança inicial | Regra |
|---|---|---:|---|
| Patos — Diário Oficial | Pesquisar atos municipais sobre alvarás, habite-se, parcelamento do solo, licenças e notificações de construção | A para o ato publicado | Extrair o documento e sua data; o ato não prova disponibilidade comercial |
| Patos — Código de Urbanismo | Identificar exigências legais de licença/alvará e vistoria/Habite-se | A para o texto consultado, vigência a confirmar | O PDF localizado é antigo; verificar alterações e texto consolidado antes de automatizar regras |
| Santa Rita — diretório secundário de incorporadoras | Gerar pistas de nomes e bairros a conferir na base oficial da Receita | D | Não importar os registros do diretório como empresas confirmadas nem usá-los como evidência comercial |

### Novas evidências consultadas

- O portal da Prefeitura de Patos mantém uma área de Jornais Oficiais/Publicações, com edições municipais de 2026: https://patos.pb.gov.br/servicos/diario-oficial
- O Código de Urbanismo de Patos consultado determina licença/alvará antes do início de construção e prevê vistoria para Habite-se; como o arquivo é antigo, a vigência e as alterações precisam ser conferidas: https://camarapatos.pb.gov.br/files/1979/xm3lntur.pdf
- O próprio Diário Oficial de Patos publicou notificação tributária relativa a taxas de alvará de construção e Habite-se, indicando uma trilha documental de fiscalização da construção civil: https://patos.pb.gov.br/images/arquivos/documentos/1760024531.pdf
- Um diretório secundário aponta empresas com CNAE de incorporação em Santa Rita, especialmente em Portal de Tibiri e Plano de Vida. Isso é somente pista para cruzamento com a Receita Federal, nunca validação: https://cnpjdados.com/empresas/pb/santa-rita/incorporadoras

### Lacunas ainda abertas

1. Patos: localizar e testar, sem autenticação indevida, o serviço municipal específico de alvará, aprovação de projeto e Habite-se; indexar PDFs do Diário Oficial por termos e competência.
2. Santa Rita: encontrar a rota oficial vigente de licenciamento urbano, alvará, Habite-se e aprovação de loteamento; a página de licitações não substitui esses dados.
3. Santa Rita: cruzar os CNPJs de filiais com CNAEs relevantes diretamente com a base oficial RFB e procurar portfólios primários dos responsáveis.
4. Não promover os indícios de Santa Rita ou Patos a empreendimentos verificados sem documento primário, responsável, localização e evidência de produto novo.


## Complemento — Santa Rita e Patos (12/12/2026)

A matriz municipal foi ampliada após localizar os seguintes pontos oficiais:

- **Santa Rita — Central de Atendimento 1Doc:** a página pública apresenta categorias de Certidões e Alvarás, Licenciamento Ambiental e a SEPLAN. Isso confirma um catálogo público de serviços, mas não autoriza consultar processos privados nem automatizar autenticação: https://santarita.1doc.com.br/verificacao/b.php?pg=o%2Fwp
- **Santa Rita — SAPL da Câmara:** o portal de legislação permite pesquisar normas por tipo, número, ano, assunto, vigência e conteúdo. É a trilha adequada para localizar Código de Obras, uso e ocupação do solo, parcelamento e alterações normativas: https://sapl.santarita.pb.leg.br/
- **Santa Rita — legislação tributária/urbanística:** publicação oficial de 2023 menciona taxas de aprovação e execução de obras particulares e Habite-se. É evidência de que a trilha tributária pode apontar atos e documentos de construção, mas não deve ser confundida com licença individual ou estoque: https://sapl.santarita.pb.leg.br/media/sapl/public/normajuridica/2023/58/diario-oficial-n.-2111-29-de-dezembro-de-2023_1.pdf
- **Patos — índice paginado do Diário Oficial:** a prefeitura expõe páginas mensais de publicações de 2026, com links aos documentos por data. Isso torna viável um coletor de índice/PDFs públicos, sujeito a teste de paginação, limites e termos: https://patos.pb.gov.br/servicos/diario-oficial
- **Patos — serviços municipais:** o portal lista Diário Oficial, Portal da Transparência, renovação de alvará e acesso à informação. O catálogo não prova que exista consulta pública de processos de licenciamento individuais: https://patos.pb.gov.br/servicos/

Os endpoints correspondentes foram cadastrados no Supabase e permanecem desabilitados, com conectores em estado `planned`. A automação só deve ser ativada depois de validar acesso público, formato, estabilidade, limites e escopo de dados. O catálogo de serviços 1Doc é público; conteúdo de processo e dados pessoais não entram no coletor.


### Leads de Santa Rita identificados para revisão (confiança D)

A consulta a diretórios empresariais secundários apontou nomes associados a filiais/SPEs com CNAE de incorporação em Santa Rita. Foram registrados 12 candidatos em `discovery_candidates`, todos em `needs_review` e com validação obrigatória na Receita e em documentos primários:

- Ipanema Residence — Loteamento Nice.
- Residencial Rubi — Conjunto Eytel Santiago.
- Plano de Vida VII — Portal de Tibiri.
- Residencial Aretha — município de Santa Rita; localização exata pendente.
- Residencial Solar do Tibiri II — referência a Tibiri.
- Condomínio Residencial Edifique IV — Plano de Vida 5ª Etapa / Portal de Tibiri.
- Condomínio Vista do Vale IV, Vista do Vale V e Condomínio Vista do Vale VI — Vista do Vale.
- Loteamento Vista do Vale II — Loteamento Vista do Vale.
- Residencial Ushuaia — Portal de Tibiri.
- Residencial Alpha IV — Plano de Vida 5.

O diretório apresenta, por exemplo, Ipanema Residence, Residencial Rubi, Plano de Vida VII e outras SPEs/filiais, mas a abertura de CNPJ ou CNAE não comprova que o nome corresponda a empreendimento novo, aprovado ou disponível para venda. Não usar endereços, sócios ou telefones desses agregadores como dados confirmados. Fonte secundária de descoberta: https://cnpjdados.com/empresas/pb/santa-rita/incorporadoras. Listagens cruzadas de CNPJ também indicam outras pistas, mas devem ser verificadas na base oficial: https://cnpj.publicdato.com/municipio/pb/santa-rita

### Situação municipal atualizada

- Santa Rita agora tem 12 candidatos em revisão, todos de confiança D, para conferência documental.
- A prefeitura expõe catálogo público 1Doc com Certidões e Alvarás, Licenciamento Ambiental e serviços da SEPLAN; processos individuais permanecem fora da coleta automatizada: https://santarita.1doc.com.br/verificacao/b.php?pg=o%2Fwp
- O SAPL da Câmara permite pesquisar legislação por assunto, vigência e texto, criando uma trilha para localizar regras de parcelamento, uso do solo, alvarás e Habite-se: https://sapl.santarita.pb.leg.br/
- Patos mantém páginas mensais do Diário Oficial com links aos PDFs de cada publicação; a rotina futura pode indexar documentos públicos, sem consultar processos privados: https://patos.pb.gov.br/servicos/diario-oficial


### Patos — licença ambiental oficial com pista de empreendimento residencial

O relatório municipal de licenças ambientais emitidas em 2025 contém a **Licença Municipal de Prévia LMP-002/2025**, protocolo SEMADS 2025/344, em nome de **Construtora Almeida Incorporação e Serviços Ltda.** O documento descreve a construção de um edifício residencial de nove pavimentos, com garagem, seis pavimentos de apartamentos e lazer na cobertura, no bairro Belo Horizonte, referência Av. Juvenal Lúcio, quadra Fusão 11-12, CEP 58.704-500.

- Requerimento: 25/09/2025; emissão: 21/10/2025; validade indicada até 10/04/2026.
- O documento comprova que houve uma licença ambiental prévia para a atividade descrita, não comprova licença de instalação, alvará de construção vigente, conclusão da obra, comercialização ou disponibilidade atual.
- Foi cadastrado um candidato em Patos com confiança B, status `needs_review`, e lista explícita de validações pendentes.
- Fonte primária: [Relatório oficial SEMADS — Licenças Ambientais emitidas em 2025 (PDF)](https://patos.pb.gov.br/images/arquivos/documentos/1769172529.pdf), páginas 30–31.

A pesquisa textual do relatório também encontrou referências a condomínios/loteamentos em autorizações de eventos, mas elas não foram convertidas em candidatos imobiliários: autorização para festa em loteamento não comprova aprovação ou venda de unidades.


### João Pessoa — ampliação da fila por listagem de mercado

A listagem da Biocasa Imob, filtrada para João Pessoa e imóveis em obras, apresentou 34 nomes distintos visíveis na consulta, com bairros, faixas de área, dormitórios e previsões de entrega. Foram cadastrados 34 candidatos adicionais, todos com confiança C e revisão pendente. Os dados de área/quartos/entrega são pistas da listagem de corretora, não confirmação da incorporadora nem disponibilidade.

Fonte de descoberta: https://biocasaimob.com.br/lancamentos?cidade=Jo%C3%A3o+Pessoa&estagio=obras&uf=PB

Cada candidato deve ser reconciliado com a incorporadora, CNPJ na Receita, licenciamento/alvará e material comercial primário. Nenhum preço ou estoque foi promovido para a base operacional.


### Campina Grande — Life Jardim Tavares Residence

A consulta da Biocasa filtrada para lançamentos na planta em Campina Grande listou o **Life Jardim Tavares Residence**, no Jardim Tavares, com previsão de entrega indicada para maio de 2028. O empreendimento já possui uma pista de incorporadora associada à Plano Incorporações em material comercial de terceiros, mas a confirmação do responsável, registro de incorporação e estoque depende de fonte primária. Foi cadastrado como candidato C, sem preço ou disponibilidade promovidos.
Fonte de descoberta: https://biocasaimob.com.br/lancamentos?cidade=Campina+Grande&estagio=planta&uf=PB


### Fonte separada — Biocasa Imob em Campina Grande

A consulta específica de Campina Grande revelou uma listagem distinta da página de João Pessoa. Foi cadastrada uma fonte separada (`BIOCASA_CG_WEB`) com endpoint próprio e conector planejado, ambos desabilitados. A busca mostrou três pistas: Inspire Itararé Residence e Trend Residence em obras, e Life Jardim Tavares Residence na planta. Os dois primeiros já têm candidatos de outras fontes; Life Jardim Tavares foi adicionado como candidato C. A listagem não comprova preço nem disponibilidade.


### Campina Grande — 12 pistas secundárias de incorporadoras

A consulta a um diretório secundário de empresas com CNAE 4110-7/00 em Campina Grande apontou 12 nomes de SPEs/filiais e empreendimentos: W Smart Parque, Inspire Itararé Residence II, Residencial Solar dos Bosques, Residencial Alpha das Figueiras I, Paradise Residence, Residencial Casa Nova VI, Residencial Nossa Senhora das Mercês, Residencial Novo Bosque XV, Condomínio Residencial Vibe 02, Residencial Executar XXII, Residencial Mirante dos Bosques 2 e Reserva do Vale Unita.

Os 12 foram cadastrados com confiança D, sem CNPJ ou situação cadastral importados do agregador. As pistas de empresa e bairro são apenas orientações para validação na Receita e em documentos primários. A fonte secundária foi separada da Receita oficial e seu conector permanece desabilitado:
https://cnpjdato.com/municipio/pb/campina-grande/cnae/4110700


### Bayeux e Patos — novas trilhas secundárias de incorporadoras

Foram cadastradas fontes separadas, desabilitadas, para diretórios secundários de CNAE de incorporação em Bayeux e Patos. A consulta apontou oito pistas nomeadas em Bayeux — Residencial Toque Final VIII, Residencial Toque Final VII, Condomínio Residencial Gonçalves LVI, Residencial Consintec, Condomínio Residencial Saint George City, Condomínio Residencial Mirante do Sol, Edifício Toque Final IV e Residencial Toque Final V — e sete em Patos — Almeida Residence 2, Nossa Senhora d'Águia, RB Campusville, Empresarial Luzieta Palmeira, Residencial Terraço das Oliveiras, Residencial Terraço das Camélias e Raízes Martinho Soares.

Os 15 registros foram semeados como confiança D e status `needs_review`. São pistas de razão social/nome fantasia ou filiais com CNAE; não provam projeto aprovado nem estoque novo. Validar CNPJ diretamente na Receita e cruzar com alvarás, registros e fonte comercial primária.

Fontes secundárias: https://cnpj.lazydata.com.br/empresas/paraiba/bayeux/incorporadoras/ e https://cnpj.lazydata.com.br/empresas/paraiba/patos/incorporadoras/


## Indicadores econômicos e de mercado adicionados ao catálogo

Estas fontes foram registradas no banco em 12/12/2026 com conectores desativados até validação operacional e de termos:

| Fonte | Indicador | Uso e limitação |
|---|---|---|
| Banco Central — SGS série 432 | Meta Selic | Série oficial diária em percentual ao ano; respeitar filtros e limites de consulta. |
| FGV IBRE | INCC-M | Índice nacional de custo da construção residencial; sua abrangência divulgada contempla sete capitais, não a Paraíba. Usar como contexto nacional, não como custo local. |
| Sinduscon-PB | CUB-PB | Indicador estadual de custo por m²; registrar padrão, desoneração, norma e mês de referência. |
| IBGE — SIDRA | IPCA | Estatística oficial de inflação; distinguir abrangência nacional, regional e municipal. |
| ABECIP | Crédito imobiliário SBPE | Séries de unidades e valores financiados; separar aquisição de imóveis novos/usados e construção. |
| FipeZAP / Fipe | Preços anunciados residenciais | Índice baseado em anúncios, não em transações concluídas. Usar apenas municípios cobertos pela série, sem extrapolar para os demais. |

Referências verificadas:
- Banco Central, Meta Selic série 432: https://dadosabertos.bcb.gov.br/dataset/432-taxa-de-juros---meta-selic-definida-pelo-copom
- FGV IBRE, INCC-M: https://portal.fgv.br/noticias/incc-m-2026
- Sinduscon-PB, pesquisas e índices: https://sindusconjp.com.br/pesquisas-e-indices/
- ABECIP, financiamento imobiliário: https://abecip.org.br/financiamento-imobiliario
- Fipe/FipeZAP, metodologia e séries: https://www.fipe.org.br/pt-br/indices/fipezap/

O catálogo de indicadores foi semeado com os seis códigos correspondentes e vinculado a essas fontes. Nenhuma observação numérica foi inserida; coleta e publicação continuam condicionadas à implementação e validação dos conectores.
