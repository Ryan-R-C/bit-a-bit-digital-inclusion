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

1. **Situar-se:** leia a memória (`docs/memoria/README.md` e a da última etapa), o `docs/ESTADO.md` e o plano da etapa; rode `git log --oneline -15` e `git status`.
2. **Plano curto:** apresente o plano da etapa e espere o ok do Ryan.
3. **Implementar** em fatias pequenas, com teste primeiro.
4. **Verificar:** testes, análise estática e formatação (ver "Comandos").
5. **Fechar:** atualize `docs/ESTADO.md`, grave `docs/memoria/etapa-NN.md`, atualize o índice e as decisões em `docs/memoria/README.md`, faça commit e abra o PR da etapa.
6. **Compactar:** peça ao Ryan para rodar `/compact`. Depois da compactação, o hook `SessionStart` reinjeta `docs/ESTADO.md` e a memória; releia a memória antes de começar a etapa seguinte. Se o contexto estiver muito cheio no meio de uma etapa, rode `/registrar-memoria` antes de compactar.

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

## Onde estamos

O estado atual fica em `docs/ESTADO.md` (no máximo 30 linhas), que o hook `SessionStart` injeta no início e depois de cada `/compact`. Atualize esse arquivo ao fechar cada etapa ou sessão. O histórico das etapas fica em `docs/memoria/` (o antigo "Estado atual" está em `docs/memoria/historico-estado.md`). Não escreva estado nem histórico neste arquivo.

## Não faça

- Não comece etapa com dependência ou bloqueio aberto em `docs/plano/README.md` (ex.: a 10 depende da 3 e da 9).
- Não empilhe etapas numa mesma branch nem misture arquivos de outra etapa; cada etapa sai de `origin/main`.
- Não faça commit de reformatação de pacotes que você não mexeu.
- Não use dado fixo, `TODO` ou teste sem assert real para fingir uma entrega.
- Não diminua os mínimos de contraste nem de área de toque para um teste passar.
- Não marque etapa como feita antes do merge do PR com CI verde.
- Use `package:material_ui/material_ui.dart`, nunca `package:flutter/material.dart` (achado de 05/12 em `docs/memoria/`).

## Trama (plugin trama-agent)

Este repositório adotou a Trama em modo `ADOPTION` (`.trama/config.toml`). Com o plugin `trama-agent`, a skill de entrada `using-trama` entra no início de cada sessão, lê o estado e chama a skill da etapa.

- **Instalar:** ao confiar na pasta, o Claude Code oferece o plugin declarado em `.claude/settings.json`. À mão: `/plugin marketplace add Ryan-R-C/trama#trama-agent-v0.1.0` (o mesmo ref do `.claude/settings.json`; com outro, o Claude Code recusa) e `/plugin install trama-agent@trama`. As skills chamam `uv run trama`, então o CLI precisa estar no PATH: `uv tool install "git+https://github.com/Ryan-R-C/trama@trama-agent-v0.1.0#subdirectory=tools/trama"`, na mesma versão do plugin. Só funciona quando existir no trama a tag `trama-agent-v0.1.0`, que fixa a versão do plugin.
- **Portões:** só o dono digita `/trama-agent:approve spec docs/spec/02-rules.md` e `/trama-agent:approve plan <plano>`. Nenhuma sessão roda `trama approve` nem edita `.trama/approvals/`.
- **Fontes:** regras em `docs/regras-de-negocio.md`, `docs/questoes-de-produto.md`, indexadas com hash em `docs/spec/02-rules.md`. Plano: `docs/plano/` (etapas; índice em `docs/plano/README.md`). Mudou uma regra? Atualize o hash no mesmo commit; isso reabre o portão da spec.
- **Plano:** quando a Trama chamar `trama-agent:plan`, converta só o próximo pedaço do plano do projeto em tarefas de `docs/plans/`. Não replaneje o projeto.
- **Implementar:** uma tarefa, ou um cartão em Approved ou In Progress, se implementa com `/proxima-etapa` (uma etapa por branch, teste primeiro, para no seu ok antes de implementar). Não use `trama-agent:implement`, que gera esqueletos em Python no formato do scaffold da Trama.
- **Arquitetura:** o ADR `docs/adr/0001` aponta para as decisões que já existem; não chame `trama-agent:architecture` para redesenhar.
- **Sem o CLI:** se `uv run trama` falhar (CLI não instalado), siga este `CLAUDE.md` como antes e avise o dono. Não trate nenhum portão como aprovado.
- **Revisar:** rode os comandos da seção Comandos e o CI; a skill `registrar-memoria` grava a memória antes do `/compact`; depois, `trama-agent:review <ID>` grava `docs/reviews/<ID>.md`.
