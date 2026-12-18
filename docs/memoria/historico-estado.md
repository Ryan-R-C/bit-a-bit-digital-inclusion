# Histórico do "Estado atual"

Movido do `CLAUDE.md` em 18/12/2026 sem alterações, para o arquivo de regras ficar curto. O estado vivo está em `docs/ESTADO.md`.

## Estado atual (até 11/12/2026)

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

