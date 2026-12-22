# Bit a Bit — Inclusão Digital (TCC 2.0)

Versão final do app de ensino de computação do TCC do Ryan (fev. 2024, React + Node/Express + MongoDB, usado por alunos do ensino médio da Escola Monsenhor Seckler, em Porto Feliz/SP): novo layout, código reescrito em Flutter e publicação na web e no Google Play (iOS depois do lançamento). Reaproveita o propósito e o conteúdo, não o código. "Bit a Bit" é só o nome de trabalho do repositório: na etapa 1 ele e "Trilha Digital" tiveram conflito de marca, e a decisão 12 está adiada.

## Fontes da verdade

Leia nesta ordem quando precisar de contexto:

1. `docs/memoria/README.md`: memória compartilhada do projeto (decisões, achados, armadilhas, pendências e índice das etapas). **Comece sempre por ela.**
2. `docs/memoria/etapa-NN.md`: o que cada etapa deixou para as próximas.
3. `docs/questoes-de-produto.md`: questões de produto, com as 12 decisões bloqueantes. Cópia do documento no Claude; não edite sem pedido.
4. `docs/plano/`: plano de implementação por etapa (criado na etapa 0).
5. `docs/regras-de-negocio.md`: regras de negócio (RN-01 a RN-50) e as perguntas P-01 a P-08, respondidas em 05/12/2026.
6. Versão do TCC (só leitura): `github.com/Ryan-R-C/computer-education-for-teenagers-app` e `github.com/Ryan-R-C/computer-education-backend`. Clone em `/tmp` com `git clone --depth 1`; nunca versione esse código aqui.

## Regras que não se negociam

1. **Menores de idade.** Alunos de 15 a 17 anos. Valem o ECA Digital (Lei 15.211/2025, em vigor desde 17/03/2026) e a LGPD. O aluno entra com código da turma e apelido; nada de e-mail, telefone, foto ou data de nascimento. Sem chat, perfil público, ranking individual público, anúncios, compras, moedas virtuais, caixas de recompensa ou analytics de terceiros.
2. **Acessibilidade é requisito, não extra.** Leitor de tela, texto escalável sem quebrar layout, contraste, nada só por cor, áreas de toque grandes, narração em áudio e leitura simplificada.
3. **Pior cenário da escola pública.** Celular Android de entrada, computador antigo de laboratório e internet que cai: app leve e offline depois de baixar o módulo.
4. **Conteúdo é dado.** Lições, desafios, glossário e áudio ficam em arquivos versionados, separados do código.
5. **Não invente regra nem decisão.** Enquanto uma decisão bloqueante ou uma pergunta aberta das RN estiver aberta, não implemente o que depende dela. Ambiguidade vira pergunta para o Ryan e entra em "Pendências" na memória.
6. **Nunca escreva conteúdo didático ou habilidade da BNCC de memória.** Confira na fonte oficial e marque o que precisa de validação por professor.
7. **Tudo em inglês, menos o que o aluno e o professor leem.** Ficam em inglês: identificadores, nomes de pacotes, pastas e arquivos de código, chaves dos arquivos de conteúdo, comentários, testes, mensagens de log, os documentos novos em `docs/`, as mensagens de commit e o título e o corpo dos PRs. Ficam em português: o texto que o aluno e o professor veem (conteúdo e interface), as regras de negócio e as questões de produto, e os documentos que já existem em `docs/`, até alguém traduzi-los de propósito, num PR só para isso.

## Arquitetura (decisões 2, 3, 4, 9 e 10, fechadas na etapa 1)

- Flutter (Android e web em `/app` no lançamento; iOS depois), Clean Architecture por funcionalidade (`lessons`, `challenges`, `classroom`), domínio em Dart puro testado sem Flutter, estado com Riverpod, banco local com fila de sincronização (em conflito, vale o maior progresso).
- Design system como pacote separado no repositório, espelhando tokens do Figma, com tema claro e escuro.
- Site em HTML (apresentação, guia do professor, privacidade) fora do Flutter, por SEO e acessibilidade.
- Backend: Supabase (PostgreSQL), com regras de acesso por turma no banco, login do professor e entrada anônima do aluno vinculada à turma. Não há API própria. O diagrama do documento de produto no Claude ainda mostra FastAPI e está desatualizado.
- Testes: unitários do domínio, widget, golden (layout), diretrizes de acessibilidade (contraste e área de toque), integração dos fluxos principais. CI no GitHub Actions; o build do iOS em macOS entra depois do lançamento.

## Como trabalhar: uma etapa por vez, com memória e compactação

Cada item da "Ordem de implementação" é uma etapa. Use `/proxima-etapa` para retomar. O ciclo é:

1. **Situar-se:** leia a memória (`docs/memoria/README.md` e a da última etapa), o "Estado atual" e o plano da etapa; rode `git log --oneline -15` e `git status`.
2. **Plano curto:** apresente o plano da etapa e espere o ok do Ryan.
3. **Implementar** em fatias pequenas, com teste primeiro.
4. **Verificar:** testes, análise estática e formatação (ver "Comandos").
5. **Fechar:** atualize "Estado atual", grave `docs/memoria/etapa-NN.md`, atualize o índice e as decisões em `docs/memoria/README.md`, faça commit e abra o PR da etapa.
6. **Compactar:** peça ao Ryan para rodar `/compact`. Depois da compactação, o hook `SessionStart` reinjeta o estado atual e a memória; releia a memória antes de começar a etapa seguinte. Se o contexto estiver muito cheio no meio de uma etapa, rode `/registrar-memoria` antes de compactar.

## Git e GitHub

- Um branch por etapa, `etapa-NN/<slug>`, e um PR para `main` por etapa. Nunca faça push direto em `main` nem merge de PR: o Ryan revisa e faz o merge.
- Commits no padrão `tipo(escopo): resumo`, em inglês (ex.: `feat(domain): points for a completed lesson`).
- Nas sessões na nuvem o GraphQL do GitHub não está disponível, então `gh pr create` e `gh issue create` falham. Use REST: `gh api repos/{owner}/{repo}/pulls -f title='...' -f head="$(git branch --show-current)" -f base=main -F body=@/tmp/pr.md`.

## Comandos

O repositório é um workspace do Dart (`pubspec.yaml` na raiz) com `app/`, `packages/domain`, `packages/data`, `packages/design_system` e `packages/content`. O Flutter fica fixado em 3.50.1 no `pubspec.yaml` da raiz, e o CI lê a versão de lá. Ele vem do ambiente na nuvem `bit-a-bit-digital-inclusion` (script de configuração); no ambiente Default, instale à mão com os comandos de `docs/memoria/etapa-00.md`. Confira com `flutter --version`.

Na raiz:

- `flutter pub get`: resolve todos os pacotes (um só `pubspec.lock`, versionado).
- `dart format --set-exit-if-changed .` e `flutter analyze`: formatação e análise de todos os pacotes (lints em `analysis_options.yaml`).

Testes, cada um na pasta do pacote:

- `packages/content`, `packages/domain` e `packages/data`: `dart test`.
- Cobertura do domínio: em `packages/domain`, `dart test --coverage-path=coverage/lcov.info`; depois, na raiz, `tool/check_coverage.sh packages/domain/coverage/lcov.info 90` (o CI exige 90%).
- Cobertura dos dados: em `packages/data`, `dart test --coverage-path=coverage/lcov.info --coverage-package='^data$'` (sem o filtro, o relatório inclui o domínio); depois, na raiz, `tool/check_coverage.sh packages/data/coverage/lcov.info 90`.
- `packages/design_system` e `app`: `flutter test`.
- Tabela de contraste: em `packages/design_system`, `dart run tool/contrast_report.dart` gera a tabela que vai entre os marcadores de `docs/design-system.md` (o teste confere).
- Tokens em código: em `packages/design_system`, `dart run tool/generate_tokens.dart` reescreve `lib/src/generated/tokens.g.dart` a partir de `design/tokens/` (o teste confere).
- Goldens: em `packages/design_system`, `flutter test --update-goldens` regrava `test/components/goldens/` depois de uma mudança visual de propósito; confira as imagens antes do commit.
- `packages/content`: `dart run content:validate ../../content` valida o catálogo e os módulos.
- Banco (Supabase): `tool/db/test.sh` aplica `supabase/migrations/` num PostgreSQL 16 descartável e roda os testes pgTAP de `supabase/tests/database/`. Precisa de `postgresql-16` e `postgresql-16-pgtap` e não roda como root (no contêiner: `runuser -u postgres -- tool/db/test.sh`). Passo a passo do projeto em `docs/backend.md`.
- Origem do conteúdo: `tool/content/check_origin.sh <CONTENT_BASE_URL>` confere CORS e `Range`.

Builds, dentro de `app/`:

- A origem do conteúdo é configuração: `--dart-define=CONTENT_BASE_URL=<endereço>` no `flutter run` ou no `flutter build`. Sem ela, o app não oferece download.
- `flutter build web --release --no-web-resources-cdn`, e depois, na raiz, `tool/check_web_build.sh` (erro se o CanvasKit vier de CDN ou se a fonte reserva puder vir de `fonts.gstatic.com`).
- Catálogo do design system: `flutter run -d chrome --route /catalogo` (só em modo debug).
- `flutter build apk --debug`: precisa do Android SDK, que este ambiente na nuvem não tem; roda no CI.

O CI (`.github/workflows/ci.yml`) roda tudo isso em cada PR para `main`, mais os testes do banco no Supabase CLI; os builds recebem `CONTENT_BASE_URL` da variável de repositório `vars.CONTENT_BASE_URL`.

## Ordem de implementação

Refinada na etapa 0 em 24 etapas e ajustada na etapa 1 (26, com a etapa 5 dividida por módulo); a tabela com dependências, decisões que bloqueiam e status está em `docs/plano/README.md`, e as tarefas em `docs/plano/etapa-NN-<slug>.md`.

0. Fundação (feita). 1. Decisões e regras de negócio (feita). 2. Design system no Figma. 3. Protótipo e teste com alunos. 4. Formato do conteúdo. 5a, 5b e 5c. Reescrita dos três módulos do TCC, um por etapa. 6. Projeto Flutter e CI. 7. Domínio. 8. Dados offline. 9. Design system em código. 10. Telas do aluno. 11. Gamificação e narração. 12. Acessibilidade e testes. 13. Backend e turmas. 14. Professor e sincronização. 15. Módulo Pensamento Computacional. 16. Módulo Segurança e Golpes. 17. Site e web. 18. Preparação do Google Play. 19. Beta fechado. 20. Correções do beta. 21. Piloto. 22. Correções do piloto. 23. Publicação e estudo de caso.

Fora de escopo agora: tutor de IA para alunos, chat, ranking público, compras e outros idiomas. Depois do lançamento: iOS e os módulos "Como a internet e os dados funcionam" e "IA no dia a dia".

## Estado atual

Histórico resumido; os detalhes de cada etapa estão em `docs/memoria/etapa-NN.md`.

- 04/12/2026: etapas 0 e 1 feitas (PRs #1 e #3). Inventário do TCC, plano em 26 etapas, decisões 1 a 11 fechadas, decisão 12 (nome) adiada e RN-01 a RN-49.
- 05/12/2026: etapas 4 e 6 feitas (PRs #4 e #5). Formato do conteúdo com validador em `packages/content`; workspace Flutter (`app/` web e Android, `domain`, `design_system`, `content`) com CI.
- 05/12/2026: etapa 7 feita (PR #6). Domínio em Dart puro em `packages/domain`: correção, tentativa, progresso, trava, pontos, níveis, medalhas, junção, apelido e portas.
- 09/12/2026: etapa 8 feita (PR #7). RN-28 passa a usar o maior número de acertos; RN-50 (apelido). Novo `packages/data`: `rules.json`, catálogo com SHA-256 por arquivo, download com retomada e troca de versão, progresso e fila no sembast (IndexedDB na web), módulos em arquivos no Android. Origem do conteúdo por `CONTENT_BASE_URL`; aviso de atualização com tamanho em MB.
- 09/12/2026: etapa 5a feita (PR #8). Validador: módulo do catálogo só com lições `ready`; fora do catálogo, só com `draft` é rascunho não publicado; texto de IA em `draft` pode aguardar revisão. Rascunho do módulo `historia-da-computacao` (3 lições, fora do catálogo) e `docs/conteudo/revisao-professor.md`.
  - Pendente: revisão humana e validação por professor do módulo; habilidades da BNCC (PDF do MEC bloqueado); narração (etapa 11); revisão das RN pelo Ryan; nome e `applicationId` (antes da etapa 18); CORS e `Range` no servidor de conteúdo (etapa 13); fonte própria na web (etapa 9).
  - Próximo passo: etapa 5b (História da Internet); a etapa 2 (Figma) pode andar em paralelo e destrava a 9.
- 09/12/2026: etapa 5b feita (PR #9). Rascunho do módulo `historia-da-internet` (3 lições: ARPANET, a Web e a internet no Brasil; fora do catálogo), com a correção do mito da guerra nuclear que estava no TCC registrada em `docs/conteudo/revisao-professor.md`.
  - Pendente: revisão humana e validação por professor dos dois módulos; habilidades da BNCC (PDF do MEC ainda inacessível); narração (etapa 11); demais pendências da 5a.
  - Próximo passo: etapa 5c (Arquitetura de Computadores); a etapa 2 (Figma) pode andar em paralelo.
- 09/12/2026: etapa 5c feita (PR #10). Rascunho do módulo `arquitetura-de-computadores` (3 lições: as partes do computador, memórias e armazenamento, e como a CPU trabalha; fora do catálogo). O PDF oficial da BNCC Computação voltou a responder: habilidades propostas para os três módulos, todas a validar com professor (endereço e páginas em `docs/memoria/etapa-05c.md`).
  - Pendente: o módulo de Arquitetura não tem habilidade do ensino médio (citadas EF05CO05, EF15CO06 e EF05CO07 como recomposição); o Ryan decide com o professor se ele entra no lançamento. Revisão humana e validação por professor dos três módulos; narração (etapa 11); demais pendências da 5a.
  - Próximo passo: etapa 15 (Pensamento Computacional), pela trilha de conteúdo; a etapa 2 (Figma) pode andar em paralelo e destrava a 9.
- 09/12/2026: etapa 15 feita (PR #11). Rascunho do módulo novo `pensamento-computacional` (3 lições: decompor problemas, padrões e generalização, e algoritmos; fora do catálogo), só com fontes oficiais (Parecer CNE/CEB nº 2/2022 e BNCC Computação). BNCC: EM13CO01 a 03, com EF15CO04, EF06CO06 e EF15CO02 como recomposição, todas a validar. Figuras próprias desenhadas por `tool/content/draw_pattern_figures.py`.
  - Pendente: revisão humana e validação por professor dos quatro módulos; narração (etapa 11); decisão do Ryan sobre Arquitetura como recomposição; demais pendências da 5a.
  - Próximo passo: etapa 16 (Segurança e Golpes), pela trilha de conteúdo; a etapa 2 (Figma) pode andar em paralelo e destrava a 9.
- 09/12/2026: etapa 16 feita (PR #12). Rascunho do módulo novo `seguranca-e-golpes` (3 lições: como os golpes funcionam, proteger contas e dados, e desconfiar, conferir e pedir ajuda; fora do catálogo), com fontes do CERT.br, do NIC.br e da SaferNet. BNCC: EM13CO08, EM13CO14 e EM13CO25, com EF07CO07, EF08CO08 e EF08CO10 como recomposição, todas a validar. Mensagens falsas desenhadas por `tool/content/draw_scam_examples.py`. Exemplos datados para revisar até 09/12/2027.
  - Pendente: revisão humana e validação por professor dos cinco módulos; narração (etapa 11); catálogo do detector de golpes na versão 2 do módulo; decisão do Ryan sobre Arquitetura como recomposição; demais pendências da 5a.
  - Próximo passo: com os cinco módulos em rascunho, as etapas livres são a 13 (Backend e turmas) e a 2 (Figma), que destrava a 3 e a 9.
- 09/12/2026: etapa 13 feita (PR #13). Backend no Supabase (`supabase/migrations/`): professores por convite, turmas com código `ABC-234` (`ClassCode` no domínio) e fim em até 13 meses, entrada anônima por código e apelido com limite de tentativas, troca de aparelho com janela de 15 minutos (RN-51), progresso por lição, regras de acesso por turma no banco e expiração diária com `pg_cron`. 95 testes pgTAP (`tool/db/test.sh` e Supabase CLI no CI). `tool/content/check_origin.sh` e `CONTENT_BASE_URL` por variável do CI.
  - Pendente: o Ryan cria o projeto em `sa-east-1`, aplica as migrações, convida os professores e publica o conteúdo (`docs/backend.md`); cliente do app e sincronização (etapa 14); jurídico da RN-51 e da política de privacidade; demais pendências dos módulos.
  - Próximo passo: a etapa 2 (Figma), que destrava a 3 e a 9; a 14 espera a 10.
- 11/12/2026: etapa 2 feita em parte (PR #14). Tokens DTCG em `design/tokens/` (fonte da verdade): cores claro e escuro na família do `#1B5E8C`, Atkinson Hyperlegible Next (OFL, a embutir na etapa 9), espaçamento, raios, área de toque de 48 dp. Teste de contraste e daltonismo em `packages/design_system` (36 pares) e regras em `docs/design-system.md`. Figma ([arquivo](https://www.figma.com/design/XZM3Qz4ShCTDodF5e2sWeM)) com variáveis, estilos, ícones e 6 de 9 componentes.
  - Pendente: no Figma, cartão de módulo, cartão de lição e barra de navegação (envio adiado pelo Ryan); esboço das telas fora da sessão, para a revisão do Ryan; logo e ícone (decisão 12).
  - Próximo passo: as etapas 9 e 10 esperam o esboço das telas e a revisão do Ryan; não comece sem o ok.
- 18/12/2026: etapa 9 feita (PR #21; começada pelo Ryan na máquina dele, corrigida e terminada na nuvem). Pacote `design_system` com tokens gerados de `design/tokens/` (`tool/generate_tokens.dart`), tema claro e escuro só com tokens e a extensão `AppColors`, fonte Atkinson Hyperlegible Next embutida com a OFL, anel de foco de 3 dp por fora e 9 componentes (botão, opção de resposta, campo, painel de retorno, progresso, medalha, cartões de módulo e de lição, barra de navegação) com o estado em palavras. 27 goldens (claro, escuro e 200%) e diretrizes de acessibilidade por componente; catálogo em `/catalogo` só em debug; a web não busca fontes no Google.
  - Pendente: no Figma, os 3 componentes novos e os 13 ícones próprios (o código usa os do Material); textos dos componentes provisórios até a etapa 10; destinos da barra de navegação a confirmar na etapa 10; logo e ícone (decisão 12).
  - Próximo passo: refazer o PR #15 (etapa 10) sobre o `main` com este pacote, o esboço do PR #20 e os achados 15-01 a 15-34 da revisão.
- 19/12/2026: etapa 10 feita (PR novo, branch `etapa-10/telas-do-aluno-refeita`), refeita sem código do PR #15. Entrada com código e apelido (simulada até a etapa 14) e sessão salva; Trilha com nível, pontos e download; módulo com trava e reabertura; lição com glossário e imagens com texto alternativo; os três desafios, que só revelam depois de confirmar; fim da lição com o resultado real; abas Medalhas e Leitura. O pacote `data` lê o texto dos módulos (`ModuleContent`), e o catálogo ganhou `title`. Teste do fluxo completo sem rede. Base e integração pelo Claude, fatias por agentes com modelos menores em worktrees.
  - Pendente: o Ryan fecha os PRs #15, #16 e #17; resultados da etapa 3; cliente real da turma (etapa 14); leitura simplificada e narração (etapa 11).
  - Próximo passo: etapa 11, depois de o Ryan escolher o formato do áudio e aprovar a dependência do player.

