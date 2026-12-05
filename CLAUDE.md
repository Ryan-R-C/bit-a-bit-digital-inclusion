# Bit a Bit — Inclusão Digital (TCC 2.0)

Versão final do app de ensino de computação do TCC do Ryan (fev. 2024, React + Node/Express + MongoDB, usado por alunos do ensino médio da Escola Monsenhor Seckler, em Porto Feliz/SP): novo layout, código reescrito em Flutter e publicação na web e no Google Play (iOS depois do lançamento). Reaproveita o propósito e o conteúdo, não o código. "Bit a Bit" é só o nome de trabalho do repositório: na etapa 1 ele e "Trilha Digital" tiveram conflito de marca, e a decisão 12 está adiada.

## Fontes da verdade

Leia nesta ordem quando precisar de contexto:

1. `docs/memoria/README.md`: memória compartilhada do projeto (decisões, achados, armadilhas, pendências e índice das etapas). **Comece sempre por ela.**
2. `docs/memoria/etapa-NN.md`: o que cada etapa deixou para as próximas.
3. `docs/questoes-de-produto.md`: questões de produto, com as 12 decisões bloqueantes. Cópia do documento no Claude; não edite sem pedido.
4. `docs/plano/`: plano de implementação por etapa (criado na etapa 0).
5. `docs/regras-de-negocio.md`: regras de negócio (RN-01 a RN-49) e as perguntas P-01 a P-08, respondidas em 05/12/2026.
6. Versão do TCC (só leitura): `github.com/Ryan-R-C/computer-education-for-teenagers-app` e `github.com/Ryan-R-C/computer-education-backend`. Clone em `/tmp` com `git clone --depth 1`; nunca versione esse código aqui.

## Regras que não se negociam

1. **Menores de idade.** Alunos de 15 a 17 anos. Valem o ECA Digital (Lei 15.211/2025, em vigor desde 17/03/2026) e a LGPD. O aluno entra com código da turma e apelido; nada de e-mail, telefone, foto ou data de nascimento. Sem chat, perfil público, ranking individual público, anúncios, compras, moedas virtuais, caixas de recompensa ou analytics de terceiros.
2. **Acessibilidade é requisito, não extra.** Leitor de tela, texto escalável sem quebrar layout, contraste, nada só por cor, áreas de toque grandes, narração em áudio e leitura simplificada.
3. **Pior cenário da escola pública.** Celular Android de entrada, computador antigo de laboratório e internet que cai: app leve e offline depois de baixar o módulo.
4. **Conteúdo é dado.** Lições, desafios, glossário e áudio ficam em arquivos versionados, separados do código.
5. **Não invente regra nem decisão.** Enquanto uma decisão bloqueante ou uma pergunta aberta das RN estiver aberta, não implemente o que depende dela. Ambiguidade vira pergunta para o Ryan e entra em "Pendências" na memória.
6. **Nunca escreva conteúdo didático ou habilidade da BNCC de memória.** Confira na fonte oficial e marque o que precisa de validação por professor.
7. **Código em inglês.** Identificadores, nomes de pacotes, pastas e arquivos de código, chaves dos arquivos de conteúdo, comentários, testes e mensagens de log ficam em inglês. Ficam em português: o texto que o aluno e o professor veem (conteúdo e interface), a documentação em `docs/`, as mensagens de commit e os PRs.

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
- Commits no padrão `tipo(escopo): resumo`, em português (ex.: `feat(domain): pontos por lição concluída`).
- Nas sessões na nuvem o GraphQL do GitHub não está disponível, então `gh pr create` e `gh issue create` falham. Use REST: `gh api repos/{owner}/{repo}/pulls -f title='...' -f head="$(git branch --show-current)" -f base=main -F body=@/tmp/pr.md`.

## Comandos

O repositório é um workspace do Dart (`pubspec.yaml` na raiz) com `app/`, `packages/domain`, `packages/design_system` e `packages/content`. O Flutter fica fixado em 3.50.1 no `pubspec.yaml` da raiz, e o CI lê a versão de lá. Ele vem do ambiente na nuvem `bit-a-bit-digital-inclusion` (script de configuração); no ambiente Default, instale à mão com os comandos de `docs/memoria/etapa-00.md`. Confira com `flutter --version`.

Na raiz:

- `flutter pub get`: resolve todos os pacotes (um só `pubspec.lock`, versionado).
- `dart format --set-exit-if-changed .` e `flutter analyze`: formatação e análise de todos os pacotes (lints em `analysis_options.yaml`).

Testes, cada um na pasta do pacote:

- `packages/content` e `packages/domain`: `dart test`.
- `packages/design_system` e `app`: `flutter test`.
- `packages/content`: `dart run content:validate ../../content` valida o catálogo e os módulos.

Builds, dentro de `app/`:

- `flutter build web --release --no-web-resources-cdn`, e depois, na raiz, `tool/check_web_build.sh` (erro se o CanvasKit vier de CDN; aviso se houver `fonts.gstatic.com`).
- `flutter build apk --debug`: precisa do Android SDK, que este ambiente na nuvem não tem; roda no CI.

O CI (`.github/workflows/ci.yml`) roda tudo isso em cada PR para `main`.

## Ordem de implementação

Refinada na etapa 0 em 24 etapas e ajustada na etapa 1 (26, com a etapa 5 dividida por módulo); a tabela com dependências, decisões que bloqueiam e status está em `docs/plano/README.md`, e as tarefas em `docs/plano/etapa-NN-<slug>.md`.

0. Fundação (feita). 1. Decisões e regras de negócio (feita). 2. Design system no Figma. 3. Protótipo e teste com alunos. 4. Formato do conteúdo. 5a, 5b e 5c. Reescrita dos três módulos do TCC, um por etapa. 6. Projeto Flutter e CI. 7. Domínio. 8. Dados offline. 9. Design system em código. 10. Telas do aluno. 11. Gamificação e narração. 12. Acessibilidade e testes. 13. Backend e turmas. 14. Professor e sincronização. 15. Módulo Pensamento Computacional. 16. Módulo Segurança e Golpes. 17. Site e web. 18. Preparação do Google Play. 19. Beta fechado. 20. Correções do beta. 21. Piloto. 22. Correções do piloto. 23. Publicação e estudo de caso.

Fora de escopo agora: tutor de IA para alunos, chat, ranking público, compras e outros idiomas. Depois do lançamento: iOS e os módulos "Como a internet e os dados funcionam" e "IA no dia a dia".

## Estado atual

- 04/12/2026: repositório criado com a base: questões de produto, este arquivo, memória compartilhada, skills `/proxima-etapa` e `/registrar-memoria` e hook `SessionStart`. As 12 decisões estão abertas.
  - Próximo passo: etapa 0 (fundação).
- 04/12/2026: etapa 0 feita. Inventário do TCC (`docs/inventario-tcc.md`), plano em 24 etapas (`docs/plano/`), memória `docs/memoria/etapa-00.md` e ambiente na nuvem com Flutter 3.50.1. Achado principal: o conteúdo do TCC só existe no MongoDB. Nenhum código do app.
  - Pendente: as 12 decisões e o export do banco do TCC.
  - Próximo passo: etapa 1 (decisões e regras de negócio).
- 04/12/2026: etapa 1 feita. Decisões 1 a 11 fechadas e 12 (nome) adiada, porque "Bit a Bit" e "Trilha Digital" têm conflito. Regras em `docs/regras-de-negocio.md` (RN-01 a RN-49). Plano ajustado para 26 etapas. Nenhum código do app.
  - Pendente: revisão das RN pelo Ryan; nome. (O PR #3 entrou na `main` em 05/12/2026.)
  - Próximo passo: etapa 4 (formato do conteúdo); as etapas 2 e 6 podem andar em paralelo.
- 05/12/2026: etapa 4 feita. Formato do conteúdo em `content/` (JSON Schema, catálogo e `content/README.md`) e validador em Dart puro em `packages/content` (79 testes, comando `content:validate`). Respostas do Ryan às P-01 a P-08 registradas nas RN; as etapas 7, 11, 13 e 14 não estão mais bloqueadas por elas.
  - Pendente: revisão das RN pelo Ryan; nome; hash do download e aviso de atualização (etapa 8).
  - Próximo passo: etapa 5a (História da Computação) ou etapa 6 (projeto Flutter e CI); a etapa 2 pode andar em paralelo.
- 05/12/2026: etapa 6 feita. Workspace do Dart com `app/` (Flutter, web e Android, Riverpod, pastas por funcionalidade), `packages/domain`, `packages/design_system` (temas provisórios) e `packages/content`; lints estritos; teste de dependências proibidas; CI no GitHub Actions. Nome e `applicationId` provisórios (`io.github.ryanrc.digitalinclusion`).
  - Pendente: revisão das RN pelo Ryan; nome (rever o `applicationId` antes de qualquer envio ao Google Play); fonte própria do app na web (etapa 9); hash do download (etapa 8).
  - Próximo passo: etapa 7 (domínio) ou 5a (História da Computação); a etapa 2 pode andar em paralelo.
