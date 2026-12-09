# Memória — Etapa 08: Dados offline

Período: 09/12/2026. PR: a preencher ao abrir.

## Resultado

- **Começo da etapa:** as decisões do stakeholder depois do merge do PR #6 foram registradas: RN-28 com o maior número de acertos, RN-50 (apelido) e aprovação das decisões do Claude na etapa 7.
- **Domínio:** `LessonProgress.maxCorrectCount` guarda o maior número de acertos já obtido na lição; a junção fica com o maior dos dois lados, e `totalPoints` usa esse número. Assim, os pontos e o nível não caem quando uma atualização muda o número de perguntas (RN-28, RN-29). 116 testes.
- **Conteúdo (`packages/content`):**
  - `catalog.json` lista cada arquivo do módulo com `path`, `sizeBytes` e `sha256`; o validador confere tudo e mostra o hash certo quando não bate;
  - `content/rules.json`, com esquema próprio, é validado (1 a 100%; pontos ≥ 0; pontos por nível ≥ 1).
  - 94 testes.
- **Pacote novo `packages/data`** (Dart puro, roda no Android e na web):

  | Pasta | O que tem |
  |---|---|
  | `codecs/` | `decodeRules`, `decodeCatalog` (recusa caminho que sai da pasta do módulo), `decodeModule` (só o que as regras usam) e `encodeProgress`/`decodeProgress` (JSON com `schemaVersion`) |
  | `storage/` | `BlobStore` (arquivos dos módulos por `<módulo>/<versão>/<caminho>`), `MemoryBlobStore` e `SembastBlobStore` (web) |
  | `download/` | `ContentRemote` e `HttpContentRemote` (com `Range`), `ContentUpdater` (catálogo e regras), `availableDownloads` e `ModuleDownloader` |
  | `local/` | `ModuleIndex` (versões instaladas, catálogo e regras guardados), `LocalModuleRepository`, `LocalProgressRepository` e `LocalSyncQueue` |

  60 testes, cobertura de 94,6%. O critério de pronto está em `test/offline_lesson_test.dart`: a rede cai no meio do download, o download continua, a rede some, a lição roda inteira, o app reabre e a fila continua lá.
- **App:**
  - `features/lessons/data/`: abre o armazenamento por plataforma (import condicional), `IoBlobStore` no Android, provedores Riverpod e `contentBaseUri()`.
  - `features/lessons/presentation/module_update_notice.dart`: o aviso de módulo novo ou atualização.
  - 18 testes.
- **CI:** novo passo de teste do `data`, com cobertura mínima de 90%.

## Decisões (e por quê)

Aprovadas pelo stakeholder, em nome do Ryan, em 09/12/2026:

1. **Dependências:**
   - `sembast` e `sembast_web`: publicador verificado, 160/160 no pub.dev e compatíveis com Wasm;
   - `crypto`, `http` e `path_provider`;
   - versões fixadas no `pubspec.lock`.

   O teste de dependências proibidas rodou antes e depois de adicioná-las.
2. **Na web, `path_provider` nunca é chamado.** O import condicional (`dart.library.js_interop`) separa os dois lados, e um teste confere isso.
3. **Progresso quando a lição muda de versão.** Ficam a conclusão, a melhor nota, o maior número de acertos e as medalhas. A tentativa em andamento é descartada, sem penalizar o aluno: as tentativas não são gravadas.
4. **Aviso de atualização.** O app só avisa; o aluno escolhe quando baixar. O aviso mostra o tamanho em MB e sugere o Wi-Fi da escola. O módulo antigo funciona até o novo terminar de baixar.
5. **Nenhum endereço fixo no código.** A origem vem de `--dart-define=CONTENT_BASE_URL=...`; sem ela, não há download. Os testes usam rede simulada, e um teste procura `http://` e `https://` em `lib/`.

Decisões do Claude nesta etapa (revisar no PR):

- **Banco: sembast, e não drift.** Os dados pequenos ficam num banco `app.db`: progresso, fila, catálogo, regras e versões instaladas. O drift pediria `sqlite3.wasm` e um worker servidos com a web, além de geração de código, e não usamos SQL no aparelho.
- **Arquivos dos módulos fora do banco principal.** O sembast mantém o banco aberto inteiro em memória. Por isso:
  - no Android, os arquivos vão para arquivos comuns (`IoBlobStore`);
  - na web, cada versão de módulo tem o próprio banco IndexedDB, aberto só quando usado, com no máximo 15 MB em memória. Cada arquivo é gravado em pedaços, e acrescentar não regrava o que já estava salvo.
- **Hash por arquivo no catálogo**, e não um hash por módulo. Assim, o download continua arquivo a arquivo, e só o arquivo estragado é baixado de novo.
- **Troca de versão atômica.** A versão nova é baixada ao lado da antiga, e a troca é uma escrita só (`ModuleIndex.install`). Depois disso, os arquivos antigos são apagados.
- **`rules.json` baixado com o catálogo** e guardado para uso offline. Um arquivo inválido é recusado, e as regras anteriores continuam valendo.
- **Pacote `data` separado do app**, em Dart puro, sem `dart:io`, para ser testado com `dart test` e compilar para a web. Há teste de pureza. O `data` não depende de `content`, porque o validador usa `dart:io`.
- **Tamanho em MB com base 1024**, arredondado para cima, com uma casa decimal e vírgula: "0,1 MB" no mínimo. É a mesma base do limite de 15 MB.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Cobertura num workspace:** `dart test --coverage-path` inclui no relatório os pacotes do workspace de que o pacote depende. No `data`, use `--coverage-package='^data$'`.
- **Parâmetros nomeados privados (Dart 3.14):** `{required this._campo}` é aceito, e quem chama usa o nome sem `_`. O lint `prefer_initializing_formals` pede isso.
- **sembast:**
  - `databaseFactoryMemoryFs` simula arquivos e mantém os dados depois de fechar, o que serve para testar "fechar e reabrir o app";
  - `newDatabaseFactoryMemory()` começa vazio a cada teste;
  - o tipo `Blob` vem de `package:sembast/blob.dart`.
- **Web conferida de verdade:** um build web temporário (JS) rodou no Chromium com o `SembastBlobStore` e a `LocalSyncQueue` no IndexedDB, sem erros. O build com `--wasm` também compilou.
- **`path_provider` 2.1.6** traz `jni` e `objective_c` como dependências transitivas; o build Android do CI confere.

## Regras de implementação que não estão nas RN

- **Os caminhos no servidor são relativos à origem:** `catalog.json`, `rules.json` e `modules/<id>/<caminho>`.
- **Erros do download:**
  - `ContentUnavailableException`: rede ou servidor. O que já foi baixado fica.
  - `CorruptDownloadException`: o arquivo não bateu com o catálogo e foi apagado.
  - `NotEnoughSpaceException`: falta espaço.

  A etapa 10 transforma cada um numa mensagem para o aluno.
- **Fila:** `markSent(enviado)` só esvazia a fila se nada novo chegou. Caso contrário, mantém o retrato, que já inclui o enviado. Reenviar não causa problema, porque a junção é idempotente.
- **`LocalModuleRepository.downloadedModules()`** segue a ordem do último catálogo. Módulos que saíram do catálogo continuam instalados e vão para o fim.

## Pendências

- **Espaço livre do aparelho:** a porta `StorageSpace` existe, mas o app usa `UnknownStorageSpace`, porque o Dart não informa o espaço livre sem um plugin. Disco cheio ao gravar vira `NotEnoughSpaceException`. Pedir ao Ryan a aprovação de um plugin, se for preciso.
- **Etapa 13:** servir o conteúdo com CORS e `Range` (206) e definir o `CONTENT_BASE_URL` de cada build.
- **Etapa 10:** telas que usam os provedores e o aviso; mensagens para os três erros de download.
- **Lições `draft` em pacote publicado:** o app lê todas as lições listadas no `module.json`. Decidir, na etapa 5a, se um pacote publicado pode ter lição `draft` (o validador hoje aceita).

## Armadilhas

- **Mudou um arquivo de um módulo?** Atualize o `sha256` e o `sizeBytes` dele e o `sizeBytes` do módulo no catálogo. O validador mostra o hash certo.
- **Um comentário com "https://"** em `app/lib` ou `packages/data/lib` quebra o teste que procura endereços fixos. Escreva `<endereço>`.
- **Os testes do `data` leem o exemplo de `packages/content/test/fixtures/content`.** Mudou o exemplo? Rode os testes dos dois pacotes.
