# Memória do projeto

Documento compartilhado entre as sessões do Claude Code, as conversas no claude.ai e quem mais trabalhar no projeto. Guarda o que precisa sobreviver à compactação do contexto e não está no código, nas regras de negócio nem no plano.

O hook `SessionStart` mostra o resumo deste arquivo no início de cada sessão e depois de cada `/compact`. Leia-o inteiro antes de começar uma etapa.

## Como usar

- **Curto, datado e factual.** Uma linha por item, com data (DD/MM/AAAA) e, nas decisões, o porquê e quem decidiu.
- **Não duplique.** O que está no código, nas RN ou no plano fica lá; aqui vai só o ponteiro.
- **Ao fechar cada etapa**, grave `docs/memoria/etapa-NN.md` (modelo abaixo), acrescente a linha no índice e mova para cá as decisões, os achados e as pendências que valem para o projeto inteiro.
- **Antes de um `/compact` no meio de uma etapa**, rode `/registrar-memoria`.
- **Conversas fora do Claude Code** (por exemplo, no claude.ai) que mudarem alguma decisão devem ser registradas aqui, com a origem.

## Decisões

| Data | Decisão | Por quê | Quem / origem |
|---|---|---|---|
| 04/12/2026 | Repositório público `Ryan-R-C/bit-a-bit-digital-inclusion`, separado dos repos do TCC | Segue o padrão dos outros projetos do portfólio; o nome pode mudar com a decisão 12 | Ryan, ao criar o projeto |
| 04/12/2026 | Fluxo por etapas com memória em `docs/memoria/` e `/compact` ao fim de cada etapa | Manter o contexto pequeno sem perder decisões | Ryan, ao criar o projeto |
| 04/12/2026 | Plano com 24 etapas em `docs/plano/` (as 11 originais divididas) | Cada etapa cabe numa sessão; esperas externas separadas das correções | Claude, etapa 0 |
| 04/12/2026 | Decisões 1 a 11 fechadas como recomendado: portfólio com piloto; Flutter; Riverpod; Supabase com entrada anônima vinculada à turma; código da turma + apelido; offline após download; professor no app; IA só para o autor; web e Android primeiro; Google Play pessoal | Detalhes e porquês em `etapa-01.md` | stakeholder, em nome do Ryan, etapa 1 |
| 04/12/2026 | Decisão 6 com corte: 3 módulos revisados + Pensamento Computacional + Segurança e Golpes. "Internet e dados" e "IA no dia a dia" depois do lançamento | Conteúdo é o gargalo; o banco do TCC não foi recuperado | stakeholder, em nome do Ryan, etapa 1 |
| 04/12/2026 | Decisão 12 adiada: "Bit a Bit" e "Trilha Digital" têm conflito (Google Play e INPI). "Bit a Bit" fica só como nome de trabalho | Checagem em `etapa-01.md` | Claude, pela regra do Ryan |
| 04/12/2026 | Lição concluída com ≥ 70% de acertos; refazer à vontade; vale a melhor tentativa; erro não tira pontos; explicação após cada erro | RN-19, RN-21 a RN-25; validar com professor | stakeholder, em nome do Ryan, etapa 1 |
| 05/12/2026 | Código em inglês (identificadores, pacotes, pastas, chaves do conteúdo, comentários, testes); texto para o usuário, docs, commits e PRs em português. Regra 7 do CLAUDE.md | Pedido do stakeholder, em nome do Ryan | stakeholder, em nome do Ryan, depois da etapa 1 |
| 04/12/2026 | Conteúdo do TCC reescrito das capturas e de fontes oficiais (o dump, se aparecer, é só referência); nenhuma imagem do TCC; ordem conta em "montar a resposta" | RN-08, RN-11, RN-16 | stakeholder, em nome do Ryan, etapa 1 |
| 05/12/2026 | Respostas às P-01 a P-08 aceitas como propostas, com ajustes: medalha "chegou a 100% numa lição" (P-05) e aviso ao professor 7 dias antes de apagar a turma (P-08) | RN-04, RN-27 a RN-30, RN-32, RN-39, RN-41 | stakeholder, em nome do Ryan, etapa 4 |
| 05/12/2026 | Formato do conteúdo em JSON, com JSON Schema para o editor e validador em Dart puro como fonte da verdade; limites: 15 MB por módulo, WebP até 200 KB, narração mono a 32 kbps; lição `draft`/`ready` | Celular de entrada e rede da escola; detalhes em `etapa-04.md` e `content/README.md` | stakeholder, em nome do Ryan, etapa 4 |
| 05/12/2026 | Workspace do Dart na raiz (`app/`, `packages/domain`, `packages/design_system`, `packages/content`), Flutter fixado em 3.50.1, Riverpod; nomes provisórios: pacote `app`, `applicationId` `io.github.ryanrc.digitalinclusion`, título "Inclusão Digital (provisório)"; CanvasKit empacotado na web | Laboratório com internet fraca e privacidade; o `applicationId` é revisto quando a decisão 12 fechar, antes de qualquer envio ao Google Play (etapa 18) | stakeholder, em nome do Ryan, etapa 6 |
| 05/12/2026 | As respostas e aprovações desde 04/12/2026 foram dadas pelo stakeholder, em nome do Ryan; as origens nas RN e na memória dizem isso | Pedido do stakeholder | stakeholder, em nome do Ryan, etapa 6 |
| 05/12/2026 | Aprovados os itens da etapa 6 em revisão: `material_ui`, remoção de `cupertino_icons`, cor provisória `#1B5E8C`, lista de dependências proibidas | Revisão do PR #5 | stakeholder, em nome do Ryan, depois do merge do PR #5 |
| 05/12/2026 | Domínio: `GameRules` com os números como dados (`content/rules.json` na etapa 8); nível começa em 1; lição abre se for a primeira, se a anterior ou ela mesma estiver concluída; tentativa abandonada não conta; melhor tentativa = maior percentual, depois mais acertos; medalha da narração por evento; cobertura mínima de 90% no CI | Detalhes em `etapa-07.md` | stakeholder, em nome do Ryan, etapa 7 |
| 05/12/2026 | Apelido: 2 a 20 caracteres, letras (com acento), números e espaço, sem espaço nas pontas, único na turma sem diferenciar maiúsculas; a entrada orienta a não usar o nome completo. Código da turma: formato na etapa 13 | P-01 vincula a sessão nova pelo apelido (RN-04) | stakeholder, em nome do Ryan, etapa 7 |
| 09/12/2026 | Pontos da lição contam o maior número de acertos já obtido nela (opção a), e não os acertos da melhor tentativa. RN-28 atualizada | Uma atualização do módulo podia baixar pontos e nível, contra a RN-29 | stakeholder, em nome do Ryan, depois do merge do PR #6 |
| 09/12/2026 | Regra do apelido incluída como RN-50 | Estava só na memória e no código | stakeholder, em nome do Ryan, depois do merge do PR #6 |
| 09/12/2026 | Aprovadas as decisões do Claude na etapa 7: conclusão guardada à parte, medalhas guardadas (`keptMedals`), fila de sincronização com um só retrato juntado, apelido com letras do Latin-1 | Revisão do PR #6 | stakeholder, em nome do Ryan, depois do merge do PR #6 |
| 09/12/2026 | Dados offline: sembast (IndexedDB na web) para progresso, fila, catálogo e regras; módulos em arquivos no Android e um banco por versão de módulo na web; catálogo com SHA-256 por arquivo; `rules.json` baixado com o catálogo; nenhum endereço fixo no código (origem em `CONTENT_BASE_URL`); dependências `sembast`, `sembast_web`, `crypto`, `http` e `path_provider` | Detalhes em `etapa-08.md` | stakeholder, em nome do Ryan (dependências), e Claude (desenho), etapa 8 |
| 09/12/2026 | Atualização de módulo: o app só avisa, com o tamanho em MB e a sugestão do Wi-Fi da escola; o aluno escolhe quando baixar; o módulo antigo funciona até o novo terminar; o progresso fica, e a tentativa em andamento é descartada sem penalizar | Poupar o plano de dados; RN-35 | stakeholder, em nome do Ryan, etapa 8 |
| 09/12/2026 | Aprovadas as decisões do Claude na etapa 8. Espaço livre: sem plugin novo; o app mostra o tamanho antes de baixar e a etapa 10 trata disco cheio (`NotEnoughSpaceException`) com mensagem clara | Revisão do PR #7 | stakeholder, em nome do Ryan, depois do merge do PR #7 |
| 09/12/2026 | Módulo do catálogo só tem lições `ready`; fora do catálogo, só `draft` gera o aviso "rascunho não publicado" (com `ready`, erro). RN-12: "pacote" = módulo publicado; em `draft`, `aiAssistance` pode vir sem revisão (aviso). **`reviewedBy`/`reviewedOn` e `teacherValidation` só são preenchidos por quem revisou de fato (Ryan ou professor), nunca pelo Claude nem pelo stakeholder** | Rascunhos versionados sem publicar | stakeholder, em nome do Ryan, etapa 5a |
| 09/12/2026 | Aprovadas as decisões do Claude na 5a (frase do Patinho Feio atribuída à USP, imagem do SRI em CC BY-SA 3.0 com crédito, hook pela última linha do índice). BNCC fica pendente até o PDF do MEC responder; **tentar de novo em cada etapa de conteúdo** | Revisão do PR #8 | stakeholder, em nome do Ryan, depois do merge do PR #8 |
| 09/12/2026 | Aprovado o trabalho da 5b, incluindo a correção do mito da guerra nuclear que estava no TCC (registrada em `docs/conteudo/revisao-professor.md`); lições seguem em `draft`, sem campos de revisão | Revisão do PR #9 | stakeholder, em nome do Ryan, depois do merge do PR #9 |
| 09/12/2026 | BNCC: Arquitetura de Computadores cita EF05CO05, EF15CO06 e EF05CO07 como recomposição no ensino médio (não há habilidade do ensino médio sobre o tema); habilidades da 5a e da 5b propostas em commit separado; todas a validar com professor; o PDF não é versionado | PDF oficial voltou a responder na 5c | stakeholder, em nome do Ryan, etapa 5c |
| 09/12/2026 | Aprovadas as decisões do Claude na 5c: texto oficial da habilidade em `description`, monitor só como saída, foto do processador sujeita à preferência do professor; lições seguem em `draft` | Revisão do PR #10 | stakeholder, em nome do Ryan, depois do merge do PR #10 |
| 09/12/2026 | Pensamento Computacional: 3 lições; BNCC EM13CO01 a 03 como principais e EF15CO04, EF06CO06 e EF15CO02 como recomposição, a validar; figuras próprias em CC BY 4.0 desenhadas por script versionado (`tool/content/`), com texto alternativo que descreve o padrão sem dar a resposta e nada que dependa só de cor; sem tipo novo de pergunta; EM13CO04 e EM13CO05 ficam para um módulo futuro | Plano da etapa 15 | stakeholder, em nome do Ryan, etapa 15 |
| 09/12/2026 | Aprovadas as decisões do Claude na etapa 15; as 12 lições dos quatro módulos seguem em `draft`, sem campos de revisão | Revisão do PR #11 | stakeholder, em nome do Ryan, depois do merge do PR #11 |
| 09/12/2026 | Segurança e Golpes: só fontes oficiais (o detector de golpes não tem repositório; o catálogo entra na versão 2); BNCC EM13CO08, EM13CO14 e EM13CO25 como principais e EF07CO07, EF08CO08 e EF08CO10 como recomposição, a validar; EM13CO26 candidata; mensagens falsas desenhadas por script com nomes fictícios, links `.test`, sem telefone e com "EXEMPLO DE GOLPE"; exemplos datados com "revisar até" de 12 meses; tom sem alarmismo e sem culpar quem caiu, com adulto de confiança, professor e SaferNet | Plano da etapa 16 | stakeholder, em nome do Ryan, etapa 16 |
| 09/12/2026 | Aprovadas as decisões do Claude na etapa 16; os cinco módulos do lançamento seguem em `draft`, 15 lições sem campos de revisão; figuras de golpe com "EXEMPLO DE GOLPE" e domínio `.test` | Revisão do PR #12 | stakeholder, em nome do Ryan, depois do merge do PR #12 |
| 09/12/2026 | Backend: código da turma com 6 caracteres sem ambíguos (`ABC-234`), válido só com a turma ativa e com limite de tentativas por sessão; troca de aparelho com janela de 15 minutos liberada pelo professor (RN-51); professor por e-mail e senha, só por convite, e **o e-mail do professor é o único dado pessoal guardado** (política de privacidade); turma de no máximo 13 meses; Supabase em `sa-east-1` com o conteúdo num bucket público; testes com imitação do `auth` no PostgreSQL 16 e no Supabase CLI do CI. O Ryan cria o projeto (`docs/backend.md`) | Plano da etapa 13; decisões do Claude em `etapa-13.md` | stakeholder, em nome do Ryan, etapa 13 |
| 10/12/2026 | Aprovadas as decisões do Claude na etapa 13: 10 tentativas de código erradas por hora, horário de Brasília, sessões sem turma apagadas em 1 dia, professor remove aluno, nome da turma, papel de professor por SQL, 150 entradas anônimas por hora por IP, sem CAPTCHA | Revisão do PR #13 | stakeholder, em nome do Ryan, depois do merge do PR #13 |
| 11/12/2026 | Design system: tokens DTCG em `design/tokens/` são a fonte da verdade (o Figma espelha); Figma no time "Projetos" com coleções "Cor · Claro" e "Cor · Escuro" (Starter não tem modos); Atkinson Hyperlegible Next (OFL) embutida no app; família do azul `#1B5E8C`; certo e "Ainda não" sempre com ícone e texto, conferidos com simulação de daltonismo; "Ainda não" no lugar de "Errado"; rótulos provisórios; envio ao Figma adiado (faltam 3 componentes) | Plano da etapa 2; decisões do Claude em `etapa-02.md` | stakeholder, em nome do Ryan, etapa 2 |
| 18/12/2026 | Design system em código: tokens gerados de `design/tokens/` por função em Dart puro (teste de sincronia); `AppColors` com `notYet` (cores `error`); fonte variável com peso também em `fontVariations`; anel de foco pintado por fora; estado em palavras nos componentes; cartão de módulo concluído reabre (RN-23) e lição bloqueada sem ação (RN-27); goldens com a fonte real e tolerância de 0,5%; catálogo só em debug (`/catalogo`); ícones do Material até os próprios saírem do Figma; fonte reserva da web apontada para o app | As 4 propostas do plano, seguidas pelo Ryan no PR #21; detalhes em `etapa-09.md` | Ryan (propostas) e Claude (implementação), etapa 9 |
| 19/12/2026 | Telas do aluno refeitas sem código do PR #15: entrada simulada até a etapa 14 (`SimulatedClassroomGateway`); NFC do apelido por `composeLatinAccents` no domínio, sem dependência; catálogo com `title` obrigatório igual ao do `module.json`; texto dos módulos lido por `ModuleContent` no pacote `data`; destinos da barra Trilha, Medalhas e Leitura | Achados 15-01 a 15-34, esboço do PR #20 e decisões de 18/12; detalhes em `etapa-10.md` | Claude (base, integração) e agentes com modelos menores (fatias), etapa 10 |
| 23/12/2026 | Narração só em Opus (`.opus`, contêiner Ogg), mono a 32 kbps; o validador e o JSON Schema recusam `.ogg`, `.mp3` e `.m4a` | Melhor qualidade a 32 kbps; Android e navegadores tocam Opus | Ryan, etapa 11 (substituída no mesmo dia) |
| 23/12/2026 | Narration in MP3 only (`.mp3`), mono at 32 kbps; the validator and the JSON Schema reject `.opus`, `.ogg` and `.m4a`. Made with `tool/content/narrate.py` (Piper, voice `pt_BR-cadu-medium`), steps in `docs/narration.md` | Compatibility with old phones and every browser; a free, offline tool with CC0 voice data | Ryan (format and direction), Claude (tool and voice), etapa 11 |
| 24/12/2026 | `supabase_flutter` 2.18.6 in the app; Supabase starts only when `SUPABASE_URL` and `SUPABASE_ANON_KEY` are given with `--dart-define` (no address or key in the repository) | The teacher screens and the real sync need it | Ryan approved the dependency, etapa 14 |
| 25/12/2026 | Entry failure copy: "Não conseguimos conectar. Confira a internet e tente de novo."; a progress push that takes more than 1 minute counts as failed | Reused by every teacher screen | Ryan, etapa 14 (#73, #75) |
| 25/12/2026 | The teacher enters through a "Sou professor" link on the student entry screen (shown only when Supabase is configured); no teacher sign-in while a student is on the device, since Supabase keeps one session per device | A teacher sign-in would drop the student's anonymous session | Ryan, etapa 14 (#76) |
| 25/12/2026 | A class can be created with no modules; the teacher picks them later on the class screen | The catalog is empty until the modules are reviewed | Ryan, etapa 14 (#77) |
| 30/12/2026 | Aluno que não existe mais no servidor (removido, turma apagada ou troca de aparelho liberada): o aparelho volta à tela de entrada e apaga o progresso guardado nele; os módulos baixados ficam. Se o servidor não confirma (sessão perdida por outro motivo), o progresso fica escondido até a próxima entrada: fica se o mesmo apelido entrar na mesma turma e é apagado se for outro aluno | O servidor já apagou o progresso (RN-42), os computadores do laboratório são compartilhados, e um aluno que ainda está na turma não perde o que não foi enviado | Ryan, ao revisar o #78 |
| 31/12/2026 | Botão "Sair" para o aluno, na Trilha, para o computador compartilhado do laboratório (RN-03): pergunta antes, tenta enviar o que está na fila e volta à tela de entrada apagando o progresso do aparelho, sem aviso de remoção. Para voltar com o mesmo apelido, neste ou em outro aparelho, o professor libera a troca de aparelho a cada vez (RN-51). Sem conexão e com progresso não enviado, o app avisa que essa parte será perdida e sai se o aluno confirmar | Sem saída, o próximo aluno via a trilha do anterior | Ryan, 31/12/2026, entre três caminhos (guardar no computador, liberação a cada volta, sem botão) e três para o progresso não enviado |
| 31/12/2026 | Regras para todos os projetos: `CLAUDE.md` com o fluxo de trabalho; memória no repositório (`.claude/MEMORY.md` só aponta para `docs/STATUS.md` e `docs/memoria/`); pedir `/compact` ao fim de cada etapa, depois de atualizar a memória; a sessão principal coordena e revisa, e cada tarefa vai para um subagente numa worktree própria (no máximo dois ao mesmo tempo); PRs empilhados, com a ordem de merge na descrição | Várias sessões do Claude Code trabalham nos projetos do Ryan, e cada uma precisa retomar de onde parou | Ryan, 31/12/2026, por outra sessão (texto dele copiado pelo servidor) |

As decisões bloqueantes estão em `docs/questoes-de-produto.md` (coluna "Status"); as regras, em `docs/rules/` (um arquivo por área).

## Achados e armadilhas

- 04/12/2026: a versão do TCC está em dois repositórios públicos: `computer-education-for-teenagers-app` (React + TypeScript, Create React App, styled-components) e `computer-education-backend` (Node + Express). O WebFetch no GitHub foi bloqueado na conversa do claude.ai, mas `git clone --depth 1` funcionou numa sessão na nuvem.
- 04/12/2026: o diagrama de arquitetura do documento de produto no Claude (e a cópia em `docs/questoes-de-produto.md`) ainda mostra FastAPI. Está **desatualizado**: o backend é Supabase (decisão 4). A tabela de módulos do documento também ainda lista 4 módulos novos; valem as RN.
- 04/12/2026: **o conteúdo do TCC não está nos repos**, só no MongoDB (sem seed nem dump). Inventário em `docs/inventario-tcc.md`.
- 04/12/2026: **Flutter na nuvem:** ambiente pessoal `bit-a-bit-digital-inclusion` instala o Flutter 3.50.1 em `/opt/flutter` com links em `/usr/local/bin`. No ambiente Default, instalar à mão (comandos em `etapa-00.md`). Sem Android SDK por enquanto.
- 05/12/2026: o `sizeBytes` do `content/catalog.json` depende dos bytes exatos dos arquivos; por isso o `.gitattributes` desliga a conversão de fim de linha em `content/`. Mudou um campo do formato? Atualize o esquema e `packages/content/lib/src/fields.dart` juntos (há teste de sincronia).
- 05/12/2026: no Flutter 3.50, `package:flutter/material.dart` está obsoleto; use `package:material_ui/material_ui.dart`. Os comandos do workspace estão em "Comandos" no CLAUDE.md (`flutter build` roda dentro de `app/`). Sem Android SDK na nuvem: o APK só é construído no CI.
- 05/12/2026: o domínio (`packages/domain`) é imutável e calcula pontos, nível e medalhas a partir do progresso; nunca grave pontos à parte. A junção de progresso é comutativa e idempotente, por isso a fila de sincronização pode guardar um só retrato juntado. Cobertura com `dart test --coverage-path` e `tool/check_coverage.sh` (sem dependência nova).
- 09/12/2026: `packages/data` é Dart puro e sem `dart:io` (há teste), porque o app web o importa. Cobertura dele com `--coverage-package='^data$'`, senão o relatório inclui o domínio. Mudou um arquivo de módulo? Atualize `sha256` e `sizeBytes` no catálogo (o validador mostra o hash certo).
- 09/12/2026: conteúdo: o PDF oficial da BNCC Computação no `gov.br/mec` respondeu "Acesso Temporariamente Interrompido" (cópias de secretarias não valem); a API do Wikimedia Commons dá 429, mas as páginas `File:` e `upload.wikimedia.org` funcionam; WebP com Pillow (sem `cwebp`). Detalhes em `etapa-05a.md`. Na 5b, o original de uma foto do Commons deu 429 várias vezes, mas a miniatura de tamanho padrão (a da página, ex. 960 px) baixou.
- 09/12/2026: **PDF oficial da BNCC Computação** no endereço `https://www.gov.br/mec/pt-br/cne/pdf/pareceres-do-cne/ceb/2022/anexo-ao-parecer-cneceb-no-2-2022-bncc-computacao.pdf` (funcionou na 5c; os antigos dão 404/403). O texto extraído vem sem espaços entre as palavras: confira cada habilidade. Páginas de cada código em `etapa-05c.md`. No ensino médio, nenhuma habilidade trata de arquitetura nem de história da computação.
- 09/12/2026: **Parecer CNE/CEB nº 2/2022** (texto do relator, não o anexo) em `https://www.gov.br/mec/pt-br/cne/pdf/bncc-ensino-medio/parecer-cne-ceb-no-2-2022-aprovado-em-17-de-fevereiro-de-2022`: definição oficial de pensamento computacional e dos três eixos na página 14. O BNCC+ (UFPA, 2026) foi avaliado só por um professor, sem alunos; notas em `etapa-15.md`.
- 09/12/2026: **Segurança e golpes:**
  - os fascículos da Cartilha do CERT.br estão em `cartilha.cert.br/fasciculos/<nome>/fasciculo-<nome>.pdf`, sob CC BY-NC-ND 4.0: cite e escreva com palavras próprias;
  - o guia "Internet com Responsa" (NIC.br, 2025) traz os canais de ajuda para adolescentes;
  - a página de golpes do Banco Central é um aplicativo em JavaScript, ilegível por `curl`;
  - a fonte do Pillow não tem acentos: o script das mensagens usa a DejaVu Sans.
  - Detalhes em `etapa-16.md`.
- 09/12/2026: **Banco:** testes com `runuser -u postgres -- tool/db/test.sh` (PostgreSQL 16 e pgTAP por `apt-get`; `initdb` recusa o root). Baixar o Supabase CLI neste contêiner foi recusado: não tente de novo; o job do CI roda o CLI. O Supabase limita entradas anônimas a 30 por hora por IP por padrão, e o laboratório sai por um só IP: o projeto usa 150. Detalhes em `etapa-13.md`.
- 11/12/2026: **Figma:** o plano Starter só permite 1 modo por coleção; o servidor MCP do Figma reconecta com frequência (recarregue as ferramentas com `ToolSearch`); script com erro é desfeito por inteiro. Contraste e daltonismo: `dart run tool/contrast_report.dart` em `packages/design_system`. Detalhes em `etapa-02.md`.
- 18/12/2026: **Formatação:** o `dart format` do workspace segue o SDK fixado (Dart 3.14, `sdk: ^3.14.0`); outra versão reformata `domain`, `data`, `content` e `app` e derruba o CI. Rode `flutter --version` antes e não faça commit de reformatação em massa. **Goldens:** o `flutter_test_config.dart` do `design_system` carrega a Atkinson e os ícones do Material do SDK; sem isso o golden sai com a fonte Ahem. Detalhes em `etapa-09.md`.
- 19/12/2026: **Agentes em worktree** começam na `main` antiga, não no `HEAD` da sessão: o pedido precisa mandar fazer `git merge --ff-only <base>`. **Testes de widget com sembast** pedem `tester.runAsync` (`openDevice` e `settle` em `app/test/features/lessons/module_test_support.dart`); para a casca, `emptyDeviceOverrides()`. O branch `etapa-10/telas-do-aluno` é o do PR #15: não publique nele.
- 04/12/2026: nas sessões do Claude Code na nuvem o GraphQL do GitHub não está disponível; use `gh api` (REST) para PRs e issues (aprendido no projeto Gradus).
- 02/01/2027: the business rules moved from `docs/regras-de-negocio.md` (now a stub) to `docs/rules/`, one file per area, and they and `docs/questoes-de-produto.md` are now in English; the document in Claude stays in Portuguese. Text the app shows (buttons, module names, markings) stays in Portuguese, with an English gloss. Changed one of these files? Update its hash in `docs/spec/02-rules.md`.

## Pendências

- Decisão 12 (nome): escolher antes do logo (etapas 2 e 9), no máximo antes da etapa 17.
- Figma ([arquivo](https://www.figma.com/design/XZM3Qz4ShCTDodF5e2sWeM)), envio adiado pelo Ryan: faltam cartão de módulo, cartão de lição e barra de navegação (já em código, etapa 9), a página de fundamentos, a vitrine do tema escuro e a exportação dos 13 ícones próprios em SVG. O esboço das telas está no PR #20.
- `applicationId` definitivo (decisão 12) antes de qualquer envio ao Google Play: etapa 18.
- Etapa 10 (refeita): termos do glossário destacados no texto e o tempo de espera depois de muitas tentativas de código ficaram de fora (detalhes em `etapa-10.md`). O botão "Próxima lição" no fim entrou no #35.
- Narration: Ryan listens to each file and fills `reviewedBy` in its `audio.aiAssistance` (RN-12); check it in airplane mode on a device once a narrated module is in the catalog (details in `etapa-11.md`).
- Com o Ryan: export do MongoDB do TCC (opcional, só referência) e registro do uso na escola em 2024 (até lá, não citar números de 2024).
- Validação jurídica (ECA Digital e LGPD) antes do lançamento.
- BNCC Computação: habilidades propostas para os cinco módulos a partir do PDF oficial (etapas 5c, 15 e 16); falta validar com um professor. **Com o Ryan e o professor:** o módulo Arquitetura de Computadores entra no lançamento como recomposição (não há habilidade do ensino médio)?
- Módulos `historia-da-computacao`, `historia-da-internet`, `arquitetura-de-computadores`, `pensamento-computacional` e `seguranca-e-golpes`: revisão humana do texto (Ryan), validação por professor (`docs/conteudo/revisao-professor.md`) e narração (etapa 11), antes de entrar no catálogo.
- Candidatas a módulo futuro: EM13CO04 (metaprogramação) e EM13CO05 (limites da computação), deixadas de fora da etapa 15, e EM13CO26 (direito digital), da etapa 16.
- Segurança e Golpes: revisar os exemplos datados até 09/12/2027 (tabela em `docs/conteudo/revisao-professor.md`); encaixar o catálogo do detector de golpes numa versão 2 do módulo quando o projeto existir.
- Crédito das figuras próprias diz "Projeto Bit a Bit" (nome de trabalho): atualizar quando a decisão 12 fechar.
- **Com o Ryan (`docs/backend.md`):** criar o projeto Supabase em `sa-east-1`, configurar a autenticação, aplicar as migrações, convidar os professores, publicar o conteúdo no bucket `content`, rodar `tool/content/check_origin.sh` e criar a variável `CONTENT_BASE_URL` no GitHub. Conferir que a entrada anônima funciona com o cadastro por e-mail desligado.
- Stage 14: the class goal (RN-32, open), the presentation mode, and the sync tests against a real Supabase project. Medals on the server (#83), the sync tests with the network dropping and two devices (#84) and the removed student's device (#87) are on `main`; the student "Sair" is in #92.
- Jurídico: RN-51 e o que o Supabase registra por conta própria (IP no log de autenticação), para a política de privacidade.
- "Em qual lição os alunos desistem", só agregado por turma (RN-45): registrar o início da tentativa à parte, na etapa 21 (o domínio descarta a tentativa abandonada).
- **With Ryan (stage 17):** who runs `docs/lab-test-script.md`, from which address (offline use needs HTTPS), and the school's authorization. Shared lab computers now have the student "Sair" (decision of 31/12); the run checks whether students use it and how long the device changes take the teacher.

## Índice das etapas

| Etapa | Memória | Data | Resumo |
|---|---|---|---|
| 0 | `etapa-00.md` (PR #1) | 04/12/2026 | Fundação: inventário do TCC, plano de 24 etapas, ambiente com Flutter |
| 1 | `etapa-01.md` (PR #3; o #2 foi mesclado por engano em `etapa-00/fundacao`) | 04/12/2026 | Decisões 1 a 11 fechadas, 12 adiada; RN-01 a RN-49 e P-01 a P-08; plano com 26 etapas |
| 4 | `etapa-04.md` (PR #4) | 05/12/2026 | Formato do conteúdo (JSON Schema e validador em `packages/content`, 79 testes); respostas às P-01 a P-08 |
| 6 | `etapa-06.md` (PR #5) | 05/12/2026 | Workspace Flutter (`app/` web e Android, `domain`, `design_system`, `content`), lints estritos, teste de dependências proibidas e CI |
| 7 | `etapa-07.md` (PR #6) | 05/12/2026 | Domínio em Dart puro: correção, tentativa, progresso, trava, pontos, níveis, medalhas, junção, apelido e portas; 112 testes, cobertura 95% |
| 8 | `etapa-08.md` (PR #7) | 09/12/2026 | RN-28 (maior número de acertos) e RN-50; `packages/data`: regras, catálogo com SHA-256, download com retomada e troca de versão, progresso e fila no sembast; origem por configuração; 60 testes, cobertura 94,6% |
| 5a | `etapa-05a.md` (PR #8) | 09/12/2026 | Validador: catálogo só com `ready`, rascunho fora do catálogo, IA aguardando revisão; rascunho do módulo História da Computação (3 lições, 8 fontes, 2 imagens abertas); ~25 min de trabalho do Claude |
| 5b | `etapa-05b.md` (PR #9) | 09/12/2026 | Rascunho do módulo História da Internet (3 lições, 7 fontes, 2 imagens abertas); mito da guerra nuclear do TCC corrigido; BNCC ainda bloqueada |
| 5c | `etapa-05c.md` (PR #10) | 09/12/2026 | Rascunho do módulo Arquitetura de Computadores (3 lições, 11 fontes, 3 fotos abertas); PDF oficial da BNCC acessível: habilidades propostas nos três módulos (Arquitetura só como recomposição); ~10 min pelo relógio do contêiner |
| 15 | `etapa-15.md` (PR #11) | 09/12/2026 | Rascunho do módulo novo Pensamento Computacional (3 lições, 14 perguntas, 2 fontes oficiais, 10 figuras próprias por script); BNCC EM13CO01 a 03 e recomposição; ~5 min pelo relógio do contêiner |
| 16 | `etapa-16.md` (PR #12) | 09/12/2026 | Rascunho do módulo novo Segurança Digital e Golpes (3 lições, 16 perguntas, 8 fontes do CERT.br, NIC.br, SaferNet e BNCC, 3 mensagens falsas por script); BNCC EM13CO08, 14 e 25 e recomposição; exemplos datados; ~5 min pelo relógio do contêiner |
| 13 | `etapa-13.md` (PR #13) | 09/12/2026 | Backend no Supabase: migrações com turmas, alunos, progresso, RLS por turma, entrada anônima com código e apelido, troca de aparelho (RN-51) e expiração diária; 95 testes pgTAP (PostgreSQL 16 e Supabase CLI no CI); `ClassCode` no domínio; checagem de CORS e `Range`; `docs/backend.md` para o Ryan |
| 2 | `etapa-02.md` (PR #14) | 11/12/2026 | Tokens DTCG em `design/tokens/` (claro e escuro, texto, dimensões), teste de contraste e daltonismo (36 pares, 26 testes no pacote), `docs/design-system.md`; Figma com variáveis, estilos, ícones e 6 de 9 componentes (resto adiado); ~2h30 pelo relógio do contêiner |
| 9 | `etapa-09.md` (PR #21) | 18/12/2026 | Pacote `design_system`: tokens gerados, tema claro e escuro, fonte embutida com OFL, anel de foco, 9 componentes, catálogo em debug, 27 goldens e diretrizes de acessibilidade por componente (claro, escuro, 200%); começada pelo Ryan na máquina dele, corrigida e terminada na nuvem |
| 10 | `etapa-10.md` | 19/12/2026 | Telas do aluno refeitas: entrada com sessão salva, Trilha com nível e download, módulo com trava, lição com glossário e imagens, os três desafios, fim da lição, abas Medalhas e Leitura; texto dos módulos no `data`; `title` no catálogo; fluxo completo sem rede em teste; base e integração pelo Claude, oito fatias por agentes com modelos menores em worktrees |

## Modelo de `etapa-NN.md`

```markdown
# Memória — Etapa NN: título

Período: DD/MM a DD/MM/AAAA. PR: #N.

## Resultado
O que ficou pronto, com caminhos de arquivos e números (testes, tamanho do app etc.).

## Decisões (e por quê)

## Achados sobre o ambiente, as ferramentas e as fontes

## Regras de implementação que não estão nas RN

## Pendências

## Armadilhas

## Próximo passo
```
