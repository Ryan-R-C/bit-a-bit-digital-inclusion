# Memória — Etapa 04: Formato do conteúdo

Período: 05/12/2026. PR: #4.

## Resultado

- **Formato do pacote de módulo** em JSON:
  - `content/schema/` tem `module.schema.json`, `lesson.schema.json` e `catalog.schema.json` (JSON Schema 2020-12).
  - `content/catalog.json` está vazio, porque ainda não há módulos.
  - `content/README.md` descreve a estrutura, as regras e as versões.
- **Validador em Dart puro** em `packages/content`:
  - Só tem as dependências `path` e `test`.
  - Tem 79 testes. Os testes de regra citam a RN.
  - O comando `dart run content:validate <pasta>` sai com 0 sem erros, 1 com erros e 64 em erro de uso.
  - Cada erro informa um código estável (`IssueCode`) e o arquivo com o caminho do campo (`arquivo#/questions/0/options`).
- **Módulo de exemplo** em `packages/content/test/fixtures/content/`, com:
  - 2 lições, sendo uma `ready` e outra `draft`;
  - os 3 tipos de pergunta;
  - 2 imagens WebP de 64 px e uma narração Opus de 3 s em silêncio, geradas com PIL e ffmpeg.

  É só texto marcado como exemplo. O código BNCC `EXEMPLO-01` é falso de propósito.
- **Respostas às P-01 a P-08 registradas** nas RN-04, RN-27 a RN-30, RN-32, RN-39 e RN-41. Os bloqueios das etapas 7, 11, 13 e 14 saíram do plano.

## Decisões (e por quê)

Aprovadas pelo stakeholder, em nome do Ryan, em 05/12/2026:
- **Limites:** até 15 MB por módulo, imagens WebP de até 200 KB e narração mono a 32 kbps. O motivo é o celular de entrada e a rede da escola.
- **Status da lição:** `status: draft | ready`. Em `draft`, a falta de narração só gera aviso; em `ready`, é erro. A narração só é gerada nas etapas 5 e 11.
- **Validação por professor:** `teacherValidation.validatedBy` guarda só o nome ou as iniciais escolhidos pelo professor, com até 40 caracteres. Não há outro dado pessoal.
- **Dependências:** só `test` e `path`. Não há biblioteca de JSON Schema: o esquema serve para o editor, e o validador é a fonte da verdade. Um teste (`schema_sync_test.dart`) garante que os dois têm os mesmos objetos e campos.

Respostas às perguntas, dadas pelo stakeholder, em nome do Ryan, em 05/12/2026:
- **P-01:** o professor vincula a sessão nova ao mesmo apelido, sem senha para o aluno.
- **P-02:** as lições de um módulo são feitas em ordem; os módulos ficam livres entre si. A trava é do domínio; o pacote só guarda a ordem.
- **P-03:** 10 pontos por lição concluída, mais 1 por acerto na melhor tentativa.
- **P-04:** um nível a cada 50 pontos, definido no pacote de regras.
- **P-05:** são três medalhas: módulo concluído; "chegou a 100% numa lição", em qualquer tentativa (é o ajuste do stakeholder, para premiar a persistência); e narração ouvida numa lição inteira.
- **P-06:** o professor define a meta (lições concluídas pela turma até uma data), e os alunos veem só a barra da turma.
- **P-07:** progresso por apelido, só para o professor e nunca projetado para a turma; segue "validar com jurídico".
- **P-08:** o professor informa a data de fim; o app avisa 7 dias antes de apagar a turma.

Decisões do Claude no formato, aprovadas pelo stakeholder, em nome do Ryan, depois do merge do PR #4 (05/12/2026): fonte obrigatória em parágrafos e verbetes, campo desconhecido é erro, hash do catálogo com `crypto` na etapa 8 e mensagens do validador em inglês.
- **Fontes:** ficam no `module.json` e são citadas por id. Todo parágrafo e todo verbete do glossário exigem pelo menos uma fonte (RN-09). Nas perguntas, a fonte é opcional.
- **Ids:** em kebab-case. O id do módulo é o nome da pasta, e o id da lição é o nome do arquivo. Os ids das perguntas são únicos no módulo inteiro, pensando no progresso por pergunta.
- **Campos desconhecidos** são erro, para pegar erros de digitação. `$schema` é aceito.
- **Catálogo:** guarda id, versão e `sizeBytes` (soma dos arquivos da pasta). Não guarda hash, porque calcular SHA-256 pediria o pacote `crypto`, que ficou fora das dependências aprovadas.
- **Narração:** aceita `.opus`, `.ogg`, `.mp3` e `.m4a`; a escolha do formato fica para a etapa 11. A taxa é conferida pelo tamanho do arquivo e pela duração declarada, com 10% de folga e mais 8 KB para o cabeçalho.
- **Arquivos de mídia:** um arquivo que nada usa gera aviso; um arquivo fora de `module.json`, `lessons/` e `media/` gera erro.
- **Mensagens do validador** em inglês, pela regra 7 (são saída de ferramenta).

## Achados sobre o ambiente, as ferramentas e as fontes

- O Dart 3.14.0 do Flutter 3.50.1 funciona. `dart pub get` acessa o pub.dev normalmente.
- O Dart imprime o aviso "running flutter as root" no container; é inofensivo.
- PIL 13 e ffmpeg (com libopus) estão instalados no container.
- `jsonschema` do Python também está, e serviu para conferir o exemplo contra o esquema. Essa conferência não está nos testes.

## Regras de implementação que não estão nas RN

- O `.gitattributes` desliga a conversão de fim de linha em `content/**` e nas fixtures. O `sizeBytes` do catálogo depende dos bytes exatos dos arquivos.
- Mudou o esquema? Atualize `schemaObjectFields` em `lib/src/fields.dart`. O teste de sincronia acusa a diferença.
- Ao editar o exemplo, recalcule o `sizeBytes` do `catalog.json` das fixtures. A mensagem de erro mostra o valor certo.

## Pendências

- **Etapa 6:** juntar `packages/content` ao workspace e rodar no CI `dart test` e `dart run content:validate content`.
- **Etapa 8:** integridade do download (hash), como o app avisa que há atualização e se o progresso de uma pergunta que mudou é mantido.
- **Versão do módulo:** o validador não sabe se um arquivo mudou sem a versão subir. Talvez valha um teste no CI comparando com a `main`.
- **Etapa 11:** escolher o formato de áudio (Opus ou MP3, pensando no navegador).

## Armadilhas

- `pubspec.lock` não é versionado no pacote. Quando o workspace nascer na etapa 6, o lock passa a ser um só, na raiz.
- `MemorySource.writeString` regrava o JSON sem formatação. Nos testes, o tamanho do módulo muda e o `sizeBytes` do catálogo deixa de bater. Os testes de catálogo levam isso em conta.

## Próximo passo

Qualquer uma destas pode começar:
- etapa 5a (reescrita da História da Computação, que depende do formato e das fontes oficiais);
- etapa 6 (projeto Flutter e CI);
- etapa 2 (Figma, sem logo).

A etapa 7 também foi desbloqueada, mas depende da etapa 6.
