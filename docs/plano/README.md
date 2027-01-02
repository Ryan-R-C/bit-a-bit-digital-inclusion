# Plano de implementação

Criado na etapa 0 (04/12/2026), refinando a "Ordem de implementação" do `docs/questoes-de-produto.md` e do CLAUDE.md. As 11 etapas originais viraram 24, para que cada uma caiba numa sessão de trabalho; na etapa 1, a etapa 5 foi dividida em três (5a, 5b, 5c), e o plano ficou com 26. Cada etapa tem um arquivo `etapa-NN-<slug>.md` com as tarefas.

## Como ler

- **Bloqueios abertos:** o que ainda impede a etapa de começar. Pode ser uma decisão de `docs/questoes-de-produto.md` (seção "Decisões bloqueantes") ou uma pergunta das RN (`P-NN` em `docs/rules/12-questions.md`). Enquanto houver bloqueio aberto, a etapa não começa (regra 5 do CLAUDE.md). Na etapa 1 (04/12/2026), 11 decisões foram fechadas e a 12 (nome) foi adiada.
- **Espera externa:** etapas que dependem de gente fora da sessão (escola, alunos, testadores, lojas). A sessão prepara e registra; o resultado chega depois e é tratado na etapa seguinte.
- **Status:** `feita`, `em andamento`, `bloqueada` (por bloqueio aberto) ou `a fazer`.

## Fechamento padrão de toda etapa

Igual aos passos 7 a 10 da skill `/proxima-etapa`:

1. Testes, análise estática e formatação passando (a partir da etapa 6).
2. `docs/STATUS.md` e o status nesta tabela atualizados.
3. `docs/memoria/etapa-NN.md` gravado e o índice e as seções do `docs/memoria/README.md` atualizados.
4. Commit, push do branch `etapa-NN/<slug>` e PR por `gh api`, empilhado sobre o último PR aberto ("Git and GitHub" no CLAUDE.md). Sem merge.
5. Pedido para o Ryan rodar `/compact`.

## Etapas

| # | Etapa | Objetivo | Entregáveis | Depende de | Bloqueios abertos | Critério de pronto | Status |
|---|---|---|---|---|---|---|---|
| 0 | [Fundação](etapa-00-fundacao.md) | Entender o projeto e planejar | Inventário do TCC, plano, memória, caminho de instalação do Flutter | — | — | PR aberto com inventário, plano e memória | feita |
| 1 | [Decisões e regras de negócio](etapa-01-decisoes-e-regras.md) | Fechar as 12 decisões e escrever as RN | Decisões na memória e no documento de produto; `docs/regras-de-negocio.md` | 0 | — | Decisões com status, RN numeradas e revisadas pelo Ryan | feita |
| 2 | [Design system no Figma](etapa-02-design-system-figma.md) | Tokens e componentes acessíveis | Arquivo no Figma com tokens (claro e escuro), tipografia e componentes base | 1 | 12 só para logo e ícone | Contraste conferido em todos os pares de cor; componentes com estados e áreas de toque ≥ 48 dp | feita em parte (tokens, teste de contraste e `docs/design-system.md`; no Figma faltam cartão de módulo, cartão de lição e barra de navegação, adiados pelo Ryan) |
| 3 | [Protótipo e teste com alunos](etapa-03-prototipo-e-teste.md) | Validar o fluxo do aluno antes do código | Protótipo navegável; roteiro de teste mediado pela escola | 2 | — | Protótipo pronto e roteiro aprovado pelo Ryan (espera externa: o teste em si) | a fazer |
| 4 | [Formato do conteúdo](etapa-04-formato-do-conteudo.md) | Conteúdo como dado versionado | Esquema do pacote de módulo, pasta `content/`, validador em Dart puro com testes, módulo de exemplo | 1 | — | Validador aprova o exemplo e recusa casos ruins, com testes | feita |
| 5a | [Reescrita: História da Computação](etapa-05a-historia-da-computacao.md) | Reescrever o módulo a partir das capturas e de fontes oficiais | Módulo no formato novo, com fontes, licenças e marcação para professor | 4 | — | Validador aprova; cada fato com fonte; nenhuma imagem sem licença | feita (rascunho; revisão humana, narração e validação da BNCC pendentes) |
| 5b | [Reescrita: História da Internet](etapa-05b-historia-da-internet.md) | Idem | Idem | 5a | — | Idem | feita (rascunho; revisão humana, narração e validação da BNCC pendentes) |
| 5c | [Reescrita: Arquitetura de Computadores](etapa-05c-arquitetura-de-computadores.md) | Idem | Idem | 5b | — | Idem | feita (rascunho; revisão humana, narração e validação da BNCC pendentes) |
| 6 | [Projeto Flutter e CI](etapa-06-projeto-flutter-e-ci.md) | Esqueleto do código e da entrega | `app/` (web e Android), pacotes `domain`, `design_system` e `content`; lints; CI; "Comandos" no CLAUDE.md | 1 | — | CI verde com teste, análise e formatação; build web | feita |
| 7 | [Domínio](etapa-07-dominio.md) | Regras em Dart puro | Entidades e regras de correção, tentativas, pontos, níveis, medalhas, progresso e conflito | 6, 1 (RN) | — | Cobertura das RN por testes, inclusive os defeitos do TCC | feita |
| 8 | [Dados offline](etapa-08-dados-offline.md) | Funcionar sem internet | Banco local, download e verificação de pacotes, fila de sincronização local | 7, 4 | — | Módulo baixado funciona sem rede em teste; fila persiste entre aberturas | feita |
| 9 | [Design system em código](etapa-09-design-system-codigo.md) | Espelhar o Figma | Pacote `design_system` com tokens, temas, componentes, catálogo e golden tests | 2, 6 | 12 só para logo e ícone | Componentes com golden e testes de diretrizes de acessibilidade | feita |
| 10 | [Telas do aluno](etapa-10-telas-do-aluno.md) | Fluxo principal no app | Entrada, trilha, lição, perguntas e resultado, com Riverpod | 3, 7, 8, 9 | — | Fluxo completo offline em teste de widget | feita (refeita em 19/12/2026; resultados da etapa 3 a conferir quando o teste com alunos acontecer) |
| 11 | [Gamificação e narração](etapa-11-gamificacao-e-narracao.md) | Recompensa saudável e áudio | Pontos, níveis e medalhas na tela; narração offline; leitura simplificada; processo de geração do áudio | 10, 5c | — | Áudio toca sem rede; nada da RN-43 presente | em andamento (#34 a #46 na `main`; falta conferir o áudio no celular) |
| 12 | [Acessibilidade e testes](etapa-12-acessibilidade-e-testes.md) | Garantir a inclusão | Rótulos, texto a 200%, testes de diretrizes, integração, roteiro manual com leitores de tela | 10, 11 | — | Testes de diretrizes verdes em todas as telas; roteiro manual executado no Android e na web | em andamento (#48, #54, #65 e #67 na `main`; telas do professor com goldens a 200% e testes de diretrizes, #86 e #89; faltam o roteiro manual executado, o tamanho do APK e o tempo de abertura) |
| 13 | [Backend e turmas](etapa-13-backend-e-turmas.md) | Turma, código e professor no Supabase | Esquema, regras de acesso por turma, login de professor, entrada anônima, expiração de dados, testes | 7 | — | Testes das regras de acesso; aluno de uma turma não lê outra | feita (migrações e testes; criar o projeto, aplicar as migrações e publicar o conteúdo ficam com o Ryan, por `docs/backend.md`) |
| 14 | [Professor e sincronização](etapa-14-professor-e-sincronizacao.md) | Papel de professor e progresso sincronizado | Telas do professor; sincronização com conflito "maior progresso"; meta coletiva | 13, 8, 10 | — | Sincronização testada com rede caindo; professor vê só dados da sua turma | em andamento (na `main`: mescla no banco, cliente do Supabase, sincronização no app e telas do professor, #68 a #82; medalhas no servidor e testes com a rede caindo e dois aparelhos, #83 a #85; aparelho de aluno removido volta à entrada, #87; "Sair" do aluno aberto no #92; faltam meta coletiva e modo de apresentação, que esperam o Ryan, e o teste com um projeto real do Supabase) |
| 15 | [Módulo novo: Pensamento Computacional](etapa-15-pensamento-computacional.md) | Decompor, padrões e algoritmos | Módulo no formato, com BNCC conferida | 5c | — | Validador aprova; habilidades da BNCC citadas da fonte oficial; marcação para professor | feita (rascunho; revisão humana, narração e validação da BNCC pendentes) |
| 16 | [Módulo novo: Segurança e Golpes](etapa-16-seguranca-e-golpes.md) | Golpes digitais, com o catálogo do detector | Módulo no formato | 15 | — | Igual à etapa 15 | feita (rascunho; revisão humana, narração e validação da BNCC pendentes; catálogo do detector na versão 2) |
| 17 | [Site e web](etapa-17-site-e-web.md) | Site em HTML e app em `/app` | Site (apresentação, guia do professor, privacidade), deploy estático, relatório do laboratório | 12, 14 | 12 (nome e domínio) | Site com Lighthouse de acessibilidade ≥ 95; app abre nos computadores do laboratório | em parte (site em `site/`, #19; app na web abre sem internet depois da primeira visita, #88; Lighthouse, #90; roteiro do laboratório, #91); publicação bloqueada pela decisão 12 |
| 18 | [Preparação do Google Play](etapa-18-preparacao-das-lojas.md) | Tudo que o Google Play pede | Política de privacidade final, validação jurídica, classificação, segurança dos dados, ícones, assinatura, CI de release | 17 | 12 (nome e `applicationId`) | Build assinado enviado ao teste fechado; validação jurídica registrada | bloqueada |
| 19 | [Beta fechado](etapa-19-beta-fechado.md) | 12 testadores adultos por 14 dias | Lista de testadores, formulário de retorno, teste fechado do Google Play | 18 | — | Teste fechado ativo com 12 testadores (espera externa: 14 dias) | a fazer |
| 20 | [Correções do beta](etapa-20-correcoes-do-beta.md) | Tratar o retorno do beta | Triagem e correções | 19 | — | Bloqueadores corrigidos; versão candidata ao piloto | a fazer |
| 21 | [Piloto](etapa-21-piloto.md) | Uma turma real | Autorização da escola, aviso aos responsáveis, pré e pós-teste, turma criada | 20, 15, 16 | — | Material aprovado pela escola (espera externa: o piloto) | a fazer |
| 22 | [Correções do piloto](etapa-22-correcoes-do-piloto.md) | Tratar o retorno do piloto | Análise agregada, correções | 21 | — | Correções feitas; dados agregados guardados | a fazer |
| 23 | [Publicação e estudo de caso](etapa-23-publicacao-e-estudo-de-caso.md) | Lançar e contar a história | Publicação no Google Play e na web; estudo de caso; post | 22 | 12 (nome) | App publicado; estudo de caso no repositório | bloqueada |

## Ordem e paralelismo

- A etapa 1 destravou o plano. Depois dela há três trilhas que podem andar em paralelo: **design** (2 → 3 → 9), **conteúdo** (4 → 5a → 5b → 5c → 15 → 16) e **código** (6 → 7 → 8). Elas se juntam na etapa 10.
- O teste com alunos (3), o beta (19) e o piloto (21) têm espera externa. Enquanto esperam, as outras trilhas continuam.
- A etapa 5 virou três (5a, 5b, 5c), uma por módulo, porque o banco do TCC não foi recuperado e o conteúdo é reescrito (RN-08).
- Decisão 6: entram só os módulos novos de pensamento computacional (etapa 15) e de segurança e golpes (etapa 16). "Como a internet e os dados funcionam" e "IA no dia a dia" voltam depois da etapa 23.
- Decisão 10: o iOS saiu das etapas 18 e 19 e volta depois da etapa 23, por parceria (decisão 11).
- Decisão 12 (nome) adiada: escolher antes do logo (etapas 2 e 9) e no máximo antes da etapa 17.
