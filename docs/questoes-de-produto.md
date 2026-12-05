# Inclusão Digital (TCC 2.0) — questões de produto

> Fonte da verdade: documento "Inclusão Digital (TCC 2.0) — questões de produto" no Claude (https://claude.ai/artifact/QB36niKCDw3Y1SRpR2irHk), revisão 11, copiado para o repositório em 04/12/2026. Mudanças de produto são feitas lá ou aqui com aviso no `docs/memoria/README.md`.

A versão final do app de ensino de computação do TCC: novo layout, código reescrito em Flutter e publicação na web, na App Store e no Google Play, pronta para ser usada por escolas públicas.

## Ideia e diferencial

A versão final transforma um protótipo de TCC, já usado por alunos de verdade, num produto publicado: o mesmo propósito, com conteúdo ampliado, num app que roda na web, no Android e no iPhone.

**O que muda em relação ao TCC**

- **Layout:** design system novo, acessível, desenhado no Figma e levado para o código como componentes.
- **Código:** Flutter com Clean Architecture, testes de widget e de layout, e CI publicando nas lojas.
- **Conteúdo:** os três módulos revisados e novos módulos alinhados à BNCC Computação.
- **Uso na escola:** papel de professor, com turmas e acompanhamento do progresso.
- **Publicação:** App Store, Google Play e web.

**Por que combina com o portfólio**

- É a única peça mobile publicada em loja, e mostra UI/UX, que está no seu currículo mas não tem prova recente.
- Já tem história de uso real, com alunos da Escola Monsenhor Seckler, em Porto Feliz.
- Conversa com os outros projetos: um módulo de golpes digitais pode reaproveitar o catálogo do detector, e a narração em áudio vem da sua experiência com TTS.
- **Custo a considerar:** Flutter é uma stack nova para você. O ganho é mostrar amplitude; o preço é a curva de aprendizado (decisão 2).

## Ponto de partida

O TCC já resolveu a parte mais difícil de validar: alunos de verdade usaram o app numa escola pública. A versão final reaproveita o propósito e o conteúdo, não o código.

| Item | Versão do TCC (fev. 2024) |
|---|---|
| Objetivo | Ensinar fundamentos de computação com gamificação |
| Conteúdo | História da Computação, História da Internet e Arquitetura de Computadores |
| Stack | React, Node.js com Express e MongoDB |
| Uso real | Alunos do ensino médio da Escola Monsenhor Seckler, em Porto Feliz (SP) |
| Código | [computer-education-for-teenagers-app](https://github.com/Ryan-R-C/computer-education-for-teenagers-app) |

Esta tabela vem do seu currículo: o GitHub limitou o acesso e não consegui ler o repositório. O primeiro passo da implementação é um inventário da versão atual: telas, perguntas, regras de pontuação e dados guardados.

**Já existe algo parecido:** o [BNCC+](https://www.bdm.ufpa.br/bitstreams/3431a758-232c-4ab2-a8fa-161fe29dc3fe/download), um trabalho da UFPA feito em Flutter para apoiar o ensino dos eixos da BNCC Computação em escolas públicas. Vale ler antes de desenhar o conteúdo, para aprender com a avaliação de usabilidade deles e se diferenciar.

## Público e contexto de uso

O app precisa funcionar no pior cenário da escola pública: celular de entrada, computador antigo no laboratório e internet que cai.

- **Alunos:** ensino médio, em geral de 15 a 17 anos. São menores de idade, então valem as regras da seção de privacidade.
- **Professores:** criam a turma, escolhem os módulos, acompanham o progresso e usam o app em aula, inclusive projetado.
- **Aparelhos e rede:**
  - celulares Android de entrada, com pouco espaço: o app precisa ser leve;
  - computadores de laboratório com navegadores antigos: a versão web precisa de um plano para eles (seção de arquitetura);
  - internet instável: depois do primeiro acesso, tudo funciona offline e o progresso sincroniza quando a rede volta.
- **Acessibilidade:** leitor de tela, texto que aumenta sem quebrar o layout, bom contraste, nada que dependa só de cor, narração em áudio e linguagem simples. Inclusão digital que exclui quem enxerga mal ou lê com dificuldade não é inclusão.

## Conteúdo

Alinhar o conteúdo à BNCC Computação é o que faz uma escola adotar o app, e não só achar bonito. A norma foi oficializada pelo Parecer CNE/CEB nº 2/2022 e pela Resolução CNE/CEB nº 1/2022 e se organiza em três eixos: Pensamento Computacional, Mundo Digital e Cultura Digital ([Nova Escola](https://novaescola.org.br/bncc/conteudo/9/cultura-digital-tambem-e-competencia-presente-na-bncc)). As redes estão adaptando seus currículos agora, como mostram documentos de [São Paulo](https://acervodigital.sme.prefeitura.sp.gov.br/wp-content/uploads/2025/11/Diretrizes-complementares-para-a-implementacao-da-educacao-digital-e-computacao.pdf) e de [Belo Horizonte](https://prefeitura.pbh.gov.br/sites/default/files/estrutura-de-governo/educacao/2026/resolucao-001-de-2026.pdf).

| Módulo | Eixo da BNCC Computação | Situação |
|---|---|---|
| História da Computação | Cultura Digital | Revisar |
| História da Internet | Mundo Digital e Cultura Digital | Revisar |
| Arquitetura de Computadores | Mundo Digital | Revisar |
| Pensamento computacional: decompor problemas, achar padrões e montar algoritmos em desafios | Pensamento Computacional | Novo |
| Como a internet e os dados funcionam: redes, nuvem e onde ficam seus dados | Mundo Digital | Novo |
| Segurança digital e golpes, com o catálogo do detector | Cultura Digital | Novo |
| IA no dia a dia: o que é, onde erra e como reconhecer conteúdo falso | Mundo Digital e Cultura Digital | Novo |

O mapeamento é uma proposta. Antes de escrever cada módulo, confira as habilidades do ensino médio no documento oficial e valide com um professor.

**Conteúdo como dado:** cada módulo é um conjunto de arquivos versionados (lições, desafios, glossário e áudio), separado do código. Um módulo novo não exige versão nova do app, e um professor pode propor correções.

## Experiência e layout

A gamificação recompensa aprender, nunca prende a atenção por ansiedade. Isso é escolha de design e, para menores, também exigência legal.

**Gamificação saudável**

| Usar | Não usar |
|---|---|
| Pontos e níveis por lição concluída | Caixas de recompensa aleatória (o ECA Digital proíbe) |
| Medalhas por conquistas claras ("terminou o módulo de Internet") | Sequência diária que pune quem falta |
| Trilha visual de progresso por módulo | Ranking individual público |
| Desafios da turma, com meta coletiva | Compras, anúncios ou moedas virtuais |

**Design system**

- Tokens de cor, tipografia e espaçamento definidos no Figma e espelhados no código, com tema claro e escuro.
- Componentes próprios (cartão de lição, desafio, medalha, barra de progresso) documentados num catálogo.
- Ilustrações próprias, com personagens diversos.

**Acessibilidade**

- Descrição para leitor de tela em todos os elementos interativos.
- Áreas de toque grandes, texto que aumenta sem quebrar telas e contraste adequado.
- Narração de cada lição em áudio, gerada antes e baixada com o módulo, para funcionar offline e sem custo por uso.
- Modo de leitura simplificada, com frases curtas.

**Offline**

O aluno baixa o módulo inteiro de uma vez, por exemplo no Wi-Fi da escola. Lições, desafios e áudio funcionam sem internet, e o progresso sincroniza quando a rede volta.

## Arquitetura e código em Flutter

Um só código Flutter atende Android, iPhone e web, com o domínio em Dart puro no centro e o conteúdo fora do app.

> Diagrama no documento original: arquitetura do app · 3 plataformas, 3 camadas, conteúdo e backend separados.  
> Android, iPhone (iOS) e web (em /app) usam um único código Flutter, em três camadas (apresentação: telas, design system e estado com Riverpod; domínio: lições, desafios, medalhas e progresso em Dart puro; dados: repositórios, banco local e fila de sincronização). Fora do app: pacotes de conteúdo versionados (baixados uma vez por módulo) e o backend (no diagrama, "API em Python (FastAPI)" com PostgreSQL e acesso por turma; ver a decisão 4, que recomenda Supabase).

O domínio não conhece Flutter nem banco de dados, então as regras de pontuação, medalhas e progresso são testadas isoladamente.

**Camadas e padrões**

- Clean Architecture organizada por funcionalidade (lições, desafios, turma), com as dependências apontando para o domínio.
- Banco local para progresso e conteúdo baixado, com uma fila de sincronização. Em conflito, vale o maior progresso, porque progresso não volta atrás.
- Design system como pacote separado dentro do repositório.

**Testes e entrega**

- Testes unitários do domínio e testes de widget das telas.
- Testes de layout com imagens de referência (golden tests), que acusam qualquer mudança visual não intencional.
- Diretrizes de acessibilidade dentro dos testes: contraste e área de toque.
- Testes de integração nos fluxos principais e CI no GitHub Actions, com macOS para o build do iPhone.

**Os limites do Flutter na web**

- **Acessibilidade:** é a maior lacuna do Flutter na web; leitores de tela têm comportamento inconsistente com o conteúdo desenhado em canvas ([Softaims](https://softaims.com/blog/flutter-web-desktop-production-ready-2026)). Para um app de inclusão, a web precisa de teste específico com leitor de tela, e o caminho acessível garantido é o app no celular.
- **Carregamento:** o pacote inicial fica entre 1,5 e 2 MB compactado no modo JavaScript, e o modo WebAssembly só funciona em navegadores recentes (Chrome 119+, Firefox 120+, Safari 18+) ([Softaims](https://softaims.com/blog/flutter-web-desktop-production-ready-2026)). Os computadores do laboratório precisam ser testados cedo, com cache após o primeiro acesso.
- **Busca no Google:** Flutter não serve para páginas de conteúdo. A apresentação, o guia do professor e a política de privacidade ficam num site em HTML, e o app fica em /app.

## Privacidade e regras para menores

O jeito mais simples de cumprir as regras para menores é não precisar de dados pessoais dos alunos.

**O que a lei exige agora**

- O ECA Digital (Lei nº 15.211/2025) está em vigor desde 17 de março de 2026 ([Machado Meyer](https://www.machadomeyer.com.br/images/ebooks/Factsheet_ECA_Digital.pdf)).
- Plataformas acessadas por menores precisam de verificação de idade e controle parental ([Congresso em Foco](https://www.congressoemfoco.com.br/noticia/117235/eca-digital-entra-em-vigor-o-que-muda-com-a-nova-lei)). A lei também proíbe caixas de recompensa ([Conjur](https://www.conjur.com.br/?p=867279)).
- A ANPD fiscaliza a aplicação da lei ([Conjur](https://www.conjur.com.br/?p=893305)), e as multas chegam a R$ 50 milhões por infração ([Olhar Digital](https://olhardigital.com.br/2026/03/16/internet-e-redes-sociais/eca-digital-comeca-a-valer-na-terca-feira-17-saiba-o-que-muda-nas-redes/)).
- A LGPD exige que dados de adolescentes sejam tratados no melhor interesse deles.

**Decisões de desenho**

1. **Aluno sem cadastro pessoal.** Entra com o código da turma e um apelido. Sem e-mail, telefone, foto ou data de nascimento.
2. **Sem recursos sociais.** Sem chat, perfil público ou conteúdo de aluno visível para outros alunos.
3. **Sem anúncios, compras ou ferramentas de análise de terceiros.**
4. **O professor é o adulto responsável no app.** Tem conta, acompanha a turma, e a escola informa os responsáveis antes do uso.
5. **Dados com prazo.** O progresso fica guardado por turma e é apagado ao fim do ano letivo, ou antes, se a escola pedir.

Como o app não tem conteúdo impróprio nem recursos sociais, é provável que as exigências mais pesadas não se apliquem. Mas isso depende das regras da ANPD e precisa de validação de alguém da área jurídica antes do lançamento; não sou advogado.

**Lojas:** a Apple pede a classificação etária e as informações de privacidade; o Google pede a classificação de conteúdo e a seção de segurança dos dados ([FlutterFlow Docs](https://docs.flutterflow.io/ffx/store-requirements)). As duas exigem política de privacidade publicada.

## Lançamento

Publicar custa pouco em dinheiro e mais em prazo: o Google exige duas semanas de teste fechado antes da primeira publicação.

| Canal | Custo | O que exige |
|---|---|---|
| App Store | US$ 99 por ano ([Magora](https://magora-systems.com/apple-developer-fee/)). A Apple dispensa a taxa para organizações sem fins lucrativos, escolas e órgãos públicos que se qualificam ([Choicely](https://www.choicely.com/tutorials/how-much-does-it-cost-to-publish-an-app)) | Mac ou CI com macOS para compilar; TestFlight para o beta; revisão da Apple |
| Google Play | US$ 25, uma vez só ([Magora](https://magora-systems.com/apple-developer-fee/)) | Conta pessoal nova precisa de teste fechado com pelo menos 12 testadores por 14 dias seguidos ([Google](https://support.google.com/googleplay/android-developer/answer/14151465)). Conta de organização fica isenta, mas exige D-U-N-S ([Choicely](https://www.choicely.com/blog/google-play-12-tester-rule)) |
| Web | Hospedagem estática, com camada gratuita em vários serviços | Site em HTML com apresentação, guia do professor e política de privacidade; o app Flutter em /app |

**Os 12 testadores do Google** devem ser adultos (professores, colegas e família), não alunos menores. O piloto com alunos vem depois, com a escola.

**Etapas**

1. Beta fechado: TestFlight e teste fechado do Google Play, com os 12 testadores.
2. Piloto com uma turma, com autorização da escola.
3. Correções a partir do piloto.
4. Publicação nas lojas e na web.
5. Estudo de caso com os resultados do piloto.

## Decisões bloqueantes

Doze decisões travam o resto. A 2 já tem a sua preferência (Flutter); as opções ficam registradas para o README explicar a escolha.

| # | Decisão | Opções | Recomendação | Status |
|---|---|---|---|---|
| 1 | Objetivo | Só portfólio · produto para escolas · os dois | Portfólio com piloto real numa escola, sem compromisso de suporte de longo prazo | Fechada em 04/12/2026, como recomendado |
| 2 | Tecnologia | Flutter · React Native (Expo) · PWA | Flutter, como você propôs: um código para as três plataformas e uma stack nova no portfólio. React Native aproveitaria seu React; PWA seria mais barato, mas sem lojas | Fechada em 04/12/2026: Flutter |
| 3 | Gerência de estado | Riverpod · Bloc | Riverpod: menos código repetido e fácil de testar | Fechada em 04/12/2026: Riverpod |
| 4 | Backend | Node e MongoDB atuais · Supabase · Firebase | Supabase: PostgreSQL com regras por turma no banco e login de professor pronto. O backend é pequeno, então o esforço vai para o app | Fechada em 04/12/2026: Supabase, com entrada anônima do aluno vinculada à turma. O diagrama da seção de arquitetura (FastAPI) ficou desatualizado |
| 5 | Conta de aluno | Cadastro com e-mail · código da turma e apelido · sem conta | Código da turma e apelido | Fechada em 04/12/2026: código da turma e apelido |
| 6 | Conteúdo no lançamento | Só os 3 módulos · os 3 e mais 4 novos · currículo completo | Os 3 revisados e os 4 novos | Fechada em 04/12/2026, com corte: os 3 revisados e 2 novos (pensamento computacional; segurança e golpes). "Como a internet e os dados funcionam" e "IA no dia a dia" ficam para depois do lançamento |
| 7 | IA | Sem IA · tutor restrito ao conteúdo · IA só para o autor | IA só do lado do autor (rascunho de desafios e narração, revisados por você). Tutor para alunos só numa segunda versão, depois de revisão jurídica | Fechada em 04/12/2026: IA só do lado do autor, sempre com revisão humana |
| 8 | Painel do professor | Sem painel · painel separado · papel de professor no próprio app | Papel de professor no próprio app, também na web | Fechada em 04/12/2026: papel de professor no próprio app, também na web |
| 9 | Offline | Sempre online · offline depois do download do módulo | Offline depois do download do módulo | Fechada em 04/12/2026: offline depois do download do módulo |
| 10 | Plataformas no lançamento | Web e Android · web, Android e iOS | Web e Android primeiro (taxa única, sem Mac); iOS em seguida | Fechada em 04/12/2026: web e Android primeiro; iOS depois |
| 11 | Conta nas lojas | Pessoal · da escola ou de uma ONG parceira | Pessoal no Google Play; no iOS, avaliar parceria que permita a dispensa da taxa | Fechada em 04/12/2026: pessoal no Google Play; iOS por parceria. Contas e pagamento ficam com o Ryan na etapa do beta |
| 12 | Nome | Inclusão Digital · Bit a Bit · Trilha Digital | Bit a Bit: curto, fácil de lembrar e fala de aprender aos poucos | Adiada em 04/12/2026: "Bit a Bit" e "Trilha Digital" têm conflito (ver `docs/memoria/etapa-01.md`). Escolher antes do logo (etapa 2) e no máximo antes da etapa 17 |

## Avaliação

A manchete é de aprendizado, não de downloads: quanto os alunos de uma turma real melhoraram entre o pré e o pós-teste, num app que funciona offline num celular de entrada.

- **Aprendizado:** pré e pós-teste curtos por módulo, comparados por turma, só em números agregados.
- **Uso:** módulos concluídos, tempo por lição e em qual lição os alunos desistem, para achar as lições ruins.
- **Acessibilidade:** testes automáticos de contraste e área de toque, mais uma rodada manual com TalkBack, VoiceOver e leitor de tela na web.
- **Desempenho:** tamanho do app, tempo de abertura num celular de entrada e tempo de carga da web num computador do laboratório.
- **Professores:** entrevista curta depois do piloto.
- **Ética:** piloto só com autorização da escola e aviso aos responsáveis, publicando apenas dados agregados.

## Ordem de implementação

1. Inventário da versão do TCC e fechamento das decisões.
2. Design system e protótipo no Figma, com um teste rápido com alguns alunos, mediado pela escola.
3. Formato do conteúdo como dado e migração dos três módulos.
4. App Flutter: domínio, dados offline e pacotes de conteúdo.
5. Telas, gamificação e narração.
6. Acessibilidade e testes (widget, layout e diretrizes de acessibilidade).
7. Papel de professor, turmas e sincronização.
8. Web: site em HTML e app em /app, testados nos computadores do laboratório.
9. Beta fechado, com os 12 testadores do Google Play e o TestFlight.
10. Piloto com uma turma e correções.
11. Publicação, estudo de caso e post.

**Fora de escopo agora:** tutor de IA para alunos, chat, ranking público, compras e outros idiomas.

## Fontes

- [BNCC Computação: os três eixos (Nova Escola)](https://novaescola.org.br/bncc/conteudo/9/cultura-digital-tambem-e-competencia-presente-na-bncc)
- [Diretrizes de educação digital e computação (SME São Paulo)](https://acervodigital.sme.prefeitura.sp.gov.br/wp-content/uploads/2025/11/Diretrizes-complementares-para-a-implementacao-da-educacao-digital-e-computacao.pdf)
- [Resolução 001/2026 (Prefeitura de Belo Horizonte)](https://prefeitura.pbh.gov.br/sites/default/files/estrutura-de-governo/educacao/2026/resolucao-001-de-2026.pdf)
- [BNCC+, app em Flutter para a BNCC Computação (UFPA)](https://www.bdm.ufpa.br/bitstreams/3431a758-232c-4ab2-a8fa-161fe29dc3fe/download)
- [ECA Digital: factsheet (Machado Meyer)](https://www.machadomeyer.com.br/images/ebooks/Factsheet_ECA_Digital.pdf)
- [ECA Digital entra em vigor (Congresso em Foco)](https://www.congressoemfoco.com.br/noticia/117235/eca-digital-entra-em-vigor-o-que-muda-com-a-nova-lei)
- [ECA Digital e jogos eletrônicos (Conjur)](https://www.conjur.com.br/?p=867279)
- [ANPD e penalidades do ECA Digital (Conjur)](https://www.conjur.com.br/?p=893305)
- [Multas do ECA Digital (Olhar Digital)](https://olhardigital.com.br/2026/03/16/internet-e-redes-sociais/eca-digital-comeca-a-valer-na-terca-feira-17-saiba-o-que-muda-nas-redes/)
- [Exigências das lojas (FlutterFlow Docs)](https://docs.flutterflow.io/ffx/store-requirements)
- [Taxas da Apple e do Google (Magora)](https://magora-systems.com/apple-developer-fee/)
- [Custo de publicar e dispensa da Apple (Choicely)](https://www.choicely.com/tutorials/how-much-does-it-cost-to-publish-an-app)
- [Teste fechado para contas pessoais novas (Google)](https://support.google.com/googleplay/android-developer/answer/14151465)
- [Regra dos 12 testadores e contas de organização (Choicely)](https://www.choicely.com/blog/google-play-12-tester-rule)
- [Flutter na web em 2026 (Softaims)](https://softaims.com/blog/flutter-web-desktop-production-ready-2026)
- [Suporte a WebAssembly (documentação do Flutter)](https://docs.flutter.dev/to/wasm)
