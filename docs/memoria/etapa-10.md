# Memória — Etapa 10: Telas do aluno

Refeita do zero numa sessão na nuvem em 19/12/2026, depois do merge do PR #21, a partir da revisão que reprovou o PR #15 (achados 15-01 a 15-34) e do esboço aprovado no PR #20. A pedido do Ryan ("planeje todas as correções e execute em uma worktree de agentes com modelos menores"), o Claude fez a base e a integração, e oito agentes com modelos menores fizeram as fatias em paralelo, cada um na sua worktree. Do PR #15 não se aproveitou código. Plano em `docs/plano/etapa-10-telas-do-aluno.md`.

## Resultado

- **Casca** (`app/lib/shell/app_shell.dart`): até a entrada na turma só aparece `EnterClassScreen`, sem a barra (RN-02, 15-13). Depois aparecem as abas Trilha, Medalhas e Leitura, com o `AppNavigationBar` do design system.
- **Entrada** (`features/classroom`):
  - O código vale com ou sem hífen e em minúsculas (`ClassCode.tryParse`, `maxLength` 7).
  - O apelido passa por `composeLatinAccents` (novo no domínio, para o NFC sem dependência) e por `Nickname.validate`, com uma mensagem para cada erro e o aviso para não usar o nome completo (RN-50).
  - A porta `ClassroomGateway` tem as respostas do `join_classroom` do Supabase. Por enquanto vale o `SimulatedClassroomGateway`, que aceita qualquer código válido; o cliente real é da etapa 14.
  - O aluno (apelido e turma) fica gravado no sembast (`StudentStore`) e continua na turma ao reabrir o app.
- **Trilha:**
  - No topo, nível, pontos, a barra até o próximo nível e o progresso geral (decisão de 18/12).
  - Os módulos do catálogo local aparecem baixados, para baixar (com o tamanho em MB) ou com versão nova (`ModuleUpdateNotice`).
  - O download mostra o progresso e uma mensagem para cada exceção. Sem `CONTENT_BASE_URL`, a Trilha não oferece download.
  - Tem "Procurar módulos novos" e puxar para atualizar.
- **Módulo:** o título e a descrição vêm do conteúdo. As lições aparecem como concluída (com o melhor resultado), aberta ou bloqueada, com o motivo escrito (RN-27). A lição concluída pode ser refeita (RN-23) e a próxima fica em destaque.
- **Lição:**
  - Os parágrafos vêm do pacote do módulo.
  - As imagens usam o `alt` como rótulo semântico e mostram crédito e licença; se a imagem falta, aparece o texto alternativo.
  - Os termos do glossário abrem numa folha inferior, e há um botão que lista os termos da lição.
  - No fim, "Começar os desafios".
- **Desafios:**
  - Os três tipos: escolha com texto, escolha com imagem (com o `alt`) e montar a resposta (a ordem importa).
  - "Confirmar" só depois de escolher. Nada revela a certa antes, e depois de confirmar não dá para trocar (RN-18).
  - O retorno é "Certo" ou "Ainda não", com a resposta certa e a explicação (RN-19, RN-21).
  - A correção é do domínio. No fim, `progressProvider.recordAttempt` grava no aparelho e põe na fila (RN-34, 15-20).
- **Fim da lição:**
  - "Você acertou X de N", com os números reais.
  - Passou ou não, pelo `passingPercent` das regras (RN-22).
  - Pontos, nível e medalhas novas (só as três da RN-30).
  - Botões "Refazer a lição" e "Voltar ao módulo".
- **Medalhas e Leitura:**
  - A aba Medalhas mostra as três medalhas da RN-30, com o estado em palavras.
  - A aba Leitura tem só um aviso: o texto segue a fonte do celular, e a leitura simplificada e a narração ficam para a etapa 11.
- **Dados:**
  - Novos `ModuleContent`, `decodeModuleContent` e `LocalModuleContentRepository` em `packages/data`, com o texto, o glossário, as imagens e o texto das perguntas (15-16).
  - O catálogo ganhou `title`, obrigatório e igual ao do `module.json`, conferido pelo validador, para a Trilha mostrar o nome de um módulo ainda não baixado.
- **Design system:** os destinos padrão da barra agora são Trilha, Medalhas e Leitura (3 goldens regravados e conferidos). A fatia F também tinha feito o anel de foco só com teclado e as diretrizes no escuro a 200% e em 320 dp, mas a versão do PR #21 entrou primeiro e foi a mantida.
- **Testes:** app 127 (incluindo o fluxo completo sem rede em `app/test/flow/offline_flow_test.dart`), design_system 129, domain 133 (cobertura 95,5%), data 74 (cobertura 95,7%) e content 105. Análise e formatação limpas. O build web não busca nada fora do app.

## Decisões (e por quê)

- **Base empilhada:** a etapa partiu do branch do #21 antes do merge, e a `main` entrou depois. O branch se chama `etapa-10/telas-do-aluno-refeita`, porque `etapa-10/telas-do-aluno` é o branch do PR #15.
- **Entrada simulada até a etapa 14.** O plano já previa um servidor simulado, e o cliente `supabase_flutter` é dependência nova, a aprovar na etapa 14.
- **NFC sem pacote:** `composeLatinAccents` compõe só os 6 acentos dos caracteres que o `Nickname` aceita. É o mínimo para a RN-50 sem dependência nova.
- **Título no catálogo:** sem ele, o módulo não baixado aparecia com o id sem acento. É uma mudança de formato, mas não de regra, e o catálogo publicado ainda está vazio.
- **Nomes das medalhas:** "100% numa lição" e "Narração" vêm do `AppMedal`; o primeiro é o texto sugerido na revisão do PR #19.
- **"Voltar ao módulo"** dá dois `pop`, porque o fim da lição substitui o desafio e a pilha fica Módulo → Lição → Fim.

## Achados sobre o ambiente, as ferramentas e as fontes

- Os agentes em worktree começam na `main` antiga, não no `HEAD` da sessão. Cada um precisou de `git merge --ff-only <base>`, e o pedido para ele tem que dizer isso.
- Um agente parou no limite de uso de 5 horas e a worktree dele foi descartada sem mudanças. Foi preciso relançá-lo.
- Nos testes de widget, sembast e download precisam de `tester.runAsync`: use os auxiliares `openDevice` e `settle` de `app/test/features/lessons/module_test_support.dart`. Telas com indicador de carregamento infinito travam o `pumpAndSettle`. Para a casca, use `emptyDeviceOverrides()` de `app/test/support/empty_device.dart`.

## Regras de implementação que não estão nas RN

- Nenhum texto didático, título de módulo ou pergunta no código: tudo vem do `ModuleContent`. Os textos de interface ("Confirmar", "Ainda não") ficam no código.
- Sem regras carregadas (`gameRulesProvider` nulo), a tentativa não é gravada e a tela pede para atualizar o conteúdo.
- O disco cheio de verdade, sem plugin de espaço livre, aparece como erro genérico de download. A mensagem "libere X MB" só sai com `NotEnoughSpaceException`.

## Pendências

- **Com o Ryan:** fechar os PRs #15, #16 e #17 sem merge (decisão de 18/12); não foram fechados sem o ok dele.
- Etapa 3: conferir os resultados do teste com alunos quando acontecer e ajustar as telas.
- Etapa 11: leitura simplificada (o `simplifiedBody` já é lido), narração, player e o processo do áudio. O botão "Leitura simples" do esboço ainda não existe.
- Etapa 14: cliente real da turma (trocar o `SimulatedClassroomGateway`), mensagem de "sem conexão" na entrada e sincronização da fila.
- Botão "Próxima lição" do esboço no fim da lição: ficou de fora; o aluno volta ao módulo.
- O tempo de espera depois de muitas tentativas (10 por hora no backend) não aparece no texto; a tela diz só "Espere um pouco e tente de novo".
- Glossário: os termos aparecem como botões abaixo do parágrafo, não destacados no texto; as RN não definem o formato.

## Armadilhas

- Não publique no branch `etapa-10/telas-do-aluno`: ele é o do PR #15.
- Mudou o formato do catálogo? Atualize o schema, `fields.dart`, o validador, o `catalog_codec` e as fixtures de `content`, `data` e `app`.
- `git add` só com caminhos explícitos: a pasta `.claude/worktrees/` aparece como não versionada.

## Próximo passo

Etapa 11 (gamificação e narração): antes, o Ryan escolhe o formato do áudio (Opus ou MP3) e aprova a dependência do player.
