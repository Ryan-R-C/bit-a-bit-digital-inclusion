# Memória — Etapa 07: Domínio

Período: 05/12/2026. PR: #6.

## Resultado

As regras do app estão em Dart puro, em `packages/domain/lib/src/`, sem nenhuma dependência nova. A entrada é `lib/domain.dart`.

| Pasta | O que tem | RN |
|---|---|---|
| `rules/` | `GameRules`: os quatro números das regras, que vêm de dados. `GameRules.checked` valida os valores lidos de arquivo | RN-22, RN-28, RN-29 |
| `challenges/` | Os três tipos de pergunta, a resposta (`ChoiceAnswer`, `WordsAnswer`), a correção (`grade`) e a tentativa imutável (`Attempt`) | RN-14 a RN-19, RN-21 |
| `lessons/` | `Lesson` e `Module`, só com o que as regras usam: ids, perguntas e a ordem das lições | RN-05, RN-27 |
| `progress/` | `LessonScore`, `LessonProgress`, `StudentProgress` e a junção (`merge`); `moduleCompletion`, `trailCompletion`, `isLessonOpen` e `nextLesson` | RN-22 a RN-27, RN-35 |
| `gamification/` | `totalPoints`, `levelFor` e as três medalhas (`availableMedals`, `earnedMedals`) | RN-25, RN-28 a RN-30 |
| `classroom/` | `Nickname`, `Student` e `Classroom` | RN-01, RN-04, RN-37, RN-41 |
| `ports/` | Interfaces de repositório para a etapa 8: `ModuleRepository`, `ProgressRepository`, `SyncQueue` e `ProgressRemote` | RN-33, RN-34 |

- **Testes:** 112 no `domain`. O nome de cada teste traz o número da RN, e os quatro defeitos do TCC viraram casos de teste.
- **Cobertura:** 95,1% das linhas. As únicas linhas sem cobertura são `toString`.
- **CI:** gera o relatório com `dart test --coverage-path=coverage/lcov.info`, e `tool/check_coverage.sh` falha abaixo de 90%.

## Decisões (e por quê)

Aprovadas pelo stakeholder, em nome do Ryan, em 05/12/2026, junto com o plano:

1. **Regras como dados.** O domínio recebe um `GameRules` com 70%, 10 pontos, 1 ponto por acerto e 50 pontos por nível. O arquivo `content/rules.json`, validado, entra na etapa 8 (RN-29).
2. **Nível inicial.** O aluno começa no nível 1: de 0 a 49 pontos é o nível 1 (`1 + pontos ~/ 50`).
3. **Trava da ordem (RN-27).** Uma lição abre se for a primeira, se a anterior estiver concluída ou se ela mesma já estiver concluída. Assim, uma atualização do módulo nunca tranca o que o aluno já fez.
4. **Tentativa abandonada.** Não conta para progresso nem pontos e nunca penaliza o aluno; o domínio só registra tentativas terminadas.
5. **Melhor tentativa (RN-24).** Vence o maior percentual; no empate, a de mais acertos. A comparação é feita em inteiros, multiplicando em cruz.
6. **Medalha da narração.** O domínio só recebe o evento "ouviu a narração da lição X até o fim" (`recordNarrationCompleted`). O que conta como "até o fim" é da etapa 11.
7. **Apelido.** De 2 a 20 caracteres, só letras (com acento), números e espaço, sem espaço nas pontas. É único na turma, sem diferenciar maiúsculas de minúsculas, porque a P-01 vincula a sessão nova pelo apelido. A tela de entrada (etapa 10) orienta o aluno a não usar o nome completo. O formato do código da turma fica para a etapa 13.
8. **Cobertura mínima** de 90% no CI.

Também aprovados pelo stakeholder, em nome do Ryan, depois do merge do PR #5 (itens que a etapa 6 deixou para revisão):
- `material_ui`;
- a remoção de `cupertino_icons`;
- a cor provisória `#1B5E8C`;
- a lista do teste de dependências proibidas;
- manter "Ryan, ao criar o projeto" nas duas primeiras decisões da memória.

Decisões do Claude nesta etapa (revisar no PR):
- **Conclusão guardada à parte.** A conclusão da lição fica num campo próprio (`completed`), e não é deduzida da melhor nota. Assim, a lição continua concluída mesmo que o percentual mínimo mude depois (RN-24).
- **Medalhas guardadas (`keptMedals`).** `StudentProgress.keepMedals(modules)` guarda as medalhas já ganhas, para que a de módulo concluído não suma quando uma atualização acrescenta uma lição ao módulo (RN-35: "nada volta atrás").
- **Fila de sincronização.** A porta `SyncQueue` guarda um só retrato do progresso já juntado, em vez de eventos com id único. Isso é possível porque a junção é comutativa, associativa e idempotente, e há teste dessas propriedades. O plano da etapa 8 foi ajustado para isso.
- **Lição identificada por módulo e lição.** O id da lição só é único dentro do módulo, então o progresso usa os dois.
- **Apelido só com letras latinas.** "Letras com acento" virou A–Z mais as letras acentuadas do Latin-1, sem × e ÷. Letras de outros alfabetos são recusadas.

## Achados sobre o ambiente, as ferramentas e as fontes

- **Cobertura sem dependência nova:** o pacote `test` (já no lock) gera lcov com `--coverage-path`. Não precisa do pacote `coverage`.
- **Registros como chave:** chaves de `Map` do tipo `(String, String)` têm igualdade por valor no Dart 3.

## Regras de implementação que não estão nas RN

- **Imutabilidade:** as entidades do domínio são imutáveis. `Attempt.answer` devolve o próximo estado, e `StudentProgress` devolve uma cópia a cada mudança.
- **Pontos, nível e medalhas são calculados**, nunca somados: vêm de `StudentProgress` com `GameRules` (RN-35). Não grave pontos à parte.
- **Correção:** a resposta vazia lança `EmptyAnswerException` (RN-18). Uma opção ou palavra que não está na pergunta lança `ArgumentError`, porque é erro de programação e não do aluno.
- **Montar a resposta:** compara as palavras como texto exato (maiúsculas e acentos contam), na ordem. Uma palavra repetida em `words` pode aparecer na resposta quantas vezes foi oferecida.
- **Apelido:** a entrada deve chegar em NFC. Um "é" escrito como "e" mais o acento combinado é recusado.

## Pendências

- **Com o Ryan, sobre pontos depois de uma atualização do módulo.** Se uma atualização muda o número de perguntas de uma lição, a nova melhor tentativa pode ter percentual maior e menos acertos. Exemplo: 8 de 10 vale 18 pontos, e 5 de 5 vale 15. Nesse caso, os pontos caem, e o nível pode cair, o que contraria a RN-29 ("nunca diminui"). Opções:
  - (a) os pontos da lição usam o maior número de acertos já obtido;
  - (b) guardar o maior nível já alcançado;
  - (c) aceitar, porque é raro.

  Não foi implementada nenhuma proteção.
- **RN do apelido:** a regra do apelido está só na memória e no código. Pedir ao Ryan para incluí-la em `docs/regras-de-negocio.md` (por exemplo, como RN-50 ou como complemento da RN-01).
- **Etapa 8:**
  - `content/rules.json` com esquema e validação;
  - serializar o `StudentProgress`;
  - implementar as portas.
- **Etapa 13:** formato do código da turma; apelido único também no banco.
- **Etapa 21 (avaliação):** o documento de produto pede "em qual lição os alunos desistem", só em números agregados por turma (RN-45). Como o domínio descarta a tentativa abandonada, o início da tentativa terá de ser registrado à parte. Nada disso foi implementado.

## Armadilhas

- **Testes do `domain`:** rode `dart test` dentro de `packages/domain`. Para ver a cobertura, rode `dart test --coverage-path=coverage/lcov.info` e depois, na raiz, `tool/check_coverage.sh packages/domain/coverage/lcov.info 90`. A pasta `coverage/` está no `.gitignore`.
- **`Lesson` e `Module` do domínio não são o JSON do conteúdo.** O mapeamento do pacote de módulo para o domínio é da camada de dados (etapa 8). O domínio não importa `package:content`.
