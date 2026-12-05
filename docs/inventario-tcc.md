# Inventário da versão do TCC

Levantado na etapa 0 (04/12/2026) a partir de clones rasos dos dois repositórios públicos, só para leitura. Nenhum código foi copiado para este repositório.

| Repositório | Último commit | Stack |
|---|---|---|
| [`computer-education-for-teenagers-app`](https://github.com/Ryan-R-C/computer-education-for-teenagers-app) | `6a318c8`, 27/05/2025 (README) | React 18 + TypeScript, Create React App, styled-components, react-router 6, axios. README diz licença MIT, mas não há arquivo `LICENSE` |
| [`computer-education-backend`](https://github.com/Ryan-R-C/computer-education-backend) | `2f1fddb`, 31/05/2025 (README) | Node (ES modules) + Express 4 + Mongoose 6. `package.json` ainda se chama `alura-node` (base de curso da Alura). Sem testes |

## Resumo em cinco linhas

1. **O conteúdo não está nos repositórios.** Módulos, lições, perguntas e opções eram cadastrados direto no MongoDB (Atlas, pela `DATABASE_URL`), sem seed, dump nem script. O único registro versionado são 7 capturas de tela em `docs/` do repo do app. **Recuperar o banco é a pendência mais importante para a migração** (ver "Pendências").
2. O app tinha 3 módulos com **14 lições** no total (2 + 4 + 8) e 3 tipos de pergunta.
3. "Pontuação" era só acertos e erros por módulo; o progresso era o número de lições concluídas, sem nota mínima.
4. O aluno era anônimo: um id gerado no navegador e guardado no `localStorage`. Nenhum dado pessoal era coletado na prática, embora o modelo `User` tivesse `email`, `nome` e `password`.
5. Nada funcionava offline, a API não tinha autenticação e a acessibilidade não foi tratada. Dá para reaproveitar o propósito, a estrutura (módulo → lição → perguntas), os tipos de pergunta e, depois de revisão, os textos.

## Telas e fluxos

Rotas em `src/routes.tsx` do app. A navegação de baixo tem dois ícones: início (`/`) e tarefas (`/dashboard/`).

| Tela | Rota | O que faz |
|---|---|---|
| Boas-vindas (`LandingPage`) | `/` | Ilustração de astronauta e carrossel de 3 passos ("Computação", "História", "Arquitetura") com texto fixo no código, e botão "Iniciar". Ao abrir, cria o usuário anônimo no backend (`findOrCreateUser`). |
| Módulos (`Dashboard`) | `/dashboard/` | Abas "Pendentes" e "Finalizadas". Cada módulo é um cartão com ícone, título, barra de progresso, contagem `concluídas/total` e botão de play. Tocar abre a próxima lição não concluída. |
| Explicação da lição (`TaskExplanation`) | `/explanation-task/:id` | Imagem no topo, título e parágrafos de texto (`content[]`), botão "Ir para lição". |
| Perguntas da lição (`Tasks`) | `/task/:id` | Barra de progresso das perguntas, contadores de erros (✗) e acertos (✓), imagem, enunciado e opções. "Responder" mostra um painel: azul com "Certo!" ou vermelho com "Resposta correta: …". Um segundo toque avança. Na última pergunta, envia o placar e volta para a lista de módulos. Os ícones de mensagem e bandeira do painel não fazem nada. |

Fluxo do aluno: boas-vindas → lista de módulos → texto da lição → perguntas → lista de módulos (com a barra avançada). Não há login, perfil, professor, turma, medalhas nem tela de resultado.

## Conteúdo dos três módulos

**Onde está:** no MongoDB, nas coleções `tasks`, `subtasks`, `questions` e `options` (nomes de modelo do Mongoose). Não há cópia no código. As imagens das lições e das perguntas são URLs gravadas no banco (campo `image`), provavelmente externas.

**Formato:** documentos ligados por `ObjectId` (o backend devolve tudo aninhado com `populate`):

```text
Task (módulo): title, icon (nome de um componente de ícone), subTasks[]
  └─ SubTask (lição): title, content[] (um parágrafo por item), image (URL), questions[]
       └─ Question: question, answer (texto mostrado quando erra), description, image (URL),
                    type, options[]
            └─ Option: title, description, image (URL), isCorrect
```

**O que se sabe pelas capturas de tela** (`docs/*.png` do repo do app):

| Módulo | Ícone | Lições | Indícios do conteúdo |
|---|---|---|---|
| História da Computação | `CpuIcon` | 2 | Lição "ENIAC" (válvulas, área e peso da máquina, "Electronic Numerical Integrator and Computer"). Perguntas: "Qual era o tamanho de um computador da época do ENIAC?", "O que significa 'ENIAC' em português?" (montar com palavras) e "Qual era o instituto que criou a apresentação que inspirou a Xerox e a Apple?". A tela inicial cita "o papel feminino na computação" e "o primeiro computador caseiro". |
| História da Internet | `WebIcon` | 4 | Lição "Como surgiu a Internet?" (ARPANET, 1969, ligação entre universidades). |
| Arquitetura de computadores | `ConnectionIcon` | 8 | A tela inicial cita RAM, ROM e CPU. Em `src/assets/` há imagens de HD, memória, placa-mãe, RAM, ROM, modem e circuito, que não são usadas no código e parecem ter sido preparadas para este módulo. |

Os textos vistos têm erros de digitação ("importânte", "Agencias", "infomação") e afirmações históricas simplificadas que precisam ser conferidas na fonte e validadas por um professor antes de qualquer reaproveitamento (regra 6 do CLAUDE.md). Este inventário não confere os fatos.

## Perguntas e respostas

Três tipos, pelo campo `type` da pergunta, escolhidos em `src/pages/Tasks/index.tsx`:

| `type` | Tela | Como corrige |
|---|---|---|
| `choise` ou `option` | Opções de texto, uma só escolha | Certo se a opção tocada tem `isCorrect: true` |
| `select` | Montar a resposta tocando palavras, que sobem para uma área de resposta (ex.: "computador integrador numérico eletrônico", com o distrator "inteligente") | Certo se o **conjunto** escolhido é igual ao conjunto das opções com `isCorrect`. **A ordem não é conferida**, embora a tela sugira montar uma frase |
| `image` | Opções com imagem, uma só escolha | Igual a `choise` |

`src/types.ts` declara `'selectImage'`, mas o código usa `'image'`; só o banco diz qual valor foi gravado. Os campos `description` (da pergunta e da opção) não aparecem em nenhuma tela.

## Regras de pontuação e progresso

Em `TaskControllerProvider.tsx`, `TaskList.tsx` e `Dashboard/index.tsx` do app e em `userScoresController.js` do backend:

- Cada pergunta respondida soma 1 em acertos ou em erros, na memória do app.
- Ao terminar a lição, o app chama `POST /userScores-createOrUpdate`, que faz *upsert* por (usuário, módulo) com `$inc` de `hits`, `misses` e `level: 1`.
- `level` é, na prática, **o número de lições concluídas no módulo**, sem nota mínima: errar tudo também conclui.
- Progresso do cartão: `min(level, total de lições) / total`. O módulo vai para "Finalizadas" quando `level >= total`. A próxima lição aberta é `subTasks[level]` (ou a última, se já terminou).
- Refazer a última lição continua somando `level` acima do total.
- Não há pontos, níveis de jogador, medalhas, sequência diária nem ranking.

**Defeitos encontrados** (servem de casos de teste para o domínio novo):

1. Acertos e erros ficam num contexto global e nunca são zerados: somam entre lições na mesma sessão, e o placar enviado mistura lições.
2. O acerto ou erro da última pergunta não entra no envio, porque o envio usa o estado antes da atualização.
3. `isCorrectAnswer` não volta a `false` entre perguntas: tocar "Responder" sem escolher nada repete o resultado da pergunta anterior.
4. `level` cresce sem limite ao refazer lições.

## Dados guardados

Coleções do MongoDB (`src/models/` do backend):

| Coleção | Campos | Uso real |
|---|---|---|
| `tasks` | `title`, `icon`, `tasksFinished` (não usado), `subTasks[]` | Módulos |
| `subtasks` | `title`, `content[]`, `image`, `questions[]` | Lições |
| `questions` | `question`, `answer`, `description`, `image`, `type`, `options[]` | Perguntas |
| `options` | `title`, `description`, `image`, `isCorrect` | Opções |
| `users` | `email`, `nome`, `nickName`, `password` | O app só grava `_id`, gerado no navegador (24 caracteres hexadecimais, imitando um `ObjectId`). Os outros campos nunca são preenchidos |
| `userscores` | `user`, `task`, `hits`, `misses`, `level` | Progresso por aluno e módulo |

No navegador (`localStorage`): `userId`, `userScore` e `taskId`.

**Segurança e privacidade:**

- Todas as rotas são CRUD abertas, sem autenticação, com CORS liberado para qualquer origem. Qualquer pessoa podia listar todos os usuários (`GET /users`), apagar conteúdo ou alterar placares.
- Senha, se fosse usada, seria gravada sem hash.
- A fonte Poppins vinha do Google Fonts, o que envia o IP do aluno ao Google. Na versão nova, a fonte vai embutida no app.
- Não havia política de privacidade nem prazo para apagar dados.

## Layout e acessibilidade

- Fonte Poppins; azul de destaque (botões, ícones e barra); vermelho no painel de erro. `src/config/theme.ts` define um laranja (`#ed6b47`) que não aparece nas telas.
- Feito para celular (as capturas têm 350 × 778), com alturas fixas em `vh`.
- `<html lang="en">` num app em português; imagens com `alt=""`, inclusive as das perguntas; botões feitos com `div` e `section` clicáveis, sem papel nem rótulo para leitor de tela; navegação só por toque; resultado indicado por cor e por texto curto.

## O que dá para reaproveitar

| Item | Reaproveitar? | Condição |
|---|---|---|
| Propósito e público | Sim | — |
| Estrutura módulo → lição (texto) → perguntas | Sim, como ponto de partida do formato de conteúdo (etapa de formato) | Acrescentar glossário, áudio, versão simplificada e identificadores estáveis |
| Tipos de pergunta | Sim: escolha única, escolha com imagem e montar a resposta | No "montar", decidir se a ordem conta (pergunta para o Ryan, já registrada) |
| Mostrar a resposta certa ao errar | Sim | Acrescentar explicação curta (o campo `description` existia e não era usado) |
| Abas "Pendentes" e "Finalizadas" | Talvez | Depende do design system novo |
| Textos das 14 lições e as perguntas | Sim, se o banco for recuperado | Corrigir a escrita, conferir cada fato na fonte, marcar para validação por professor e mapear para a BNCC |
| Imagens históricas das lições | Talvez | Eram URLs externas: conferir a licença de cada uma (muitas fotos históricas são de domínio público, mas é preciso confirmar item a item) e guardar a cópia no pacote do módulo, para funcionar offline |
| Imagens de `src/assets/` (49 MB, 14 arquivos) | Provavelmente não | Só `astronaut.png` e `featured_border.svg` eram usados. `computer_02.jpg` traz nos metadados a descrição de uma ilustração de banco de imagens, de licença desconhecida. O documento de produto pede ilustrações próprias |
| Código (React, Express) | Não | Decisão do projeto: reaproveitar propósito e conteúdo, não código |

## Pendências levantadas

Respondidas na etapa 1 (04/12/2026, ver `docs/memoria/etapa-01.md`): o banco segue pendente e o conteúdo será reescrito sem ele; nenhuma imagem do TCC é reaproveitada; a ordem conta em "montar a resposta"; os registros de 2024 seguem pendentes.

- **Recuperar o conteúdo:** o Ryan ainda tem acesso ao MongoDB do TCC? Se tiver, exportar as coleções `tasks`, `subtasks`, `questions` e `options` com `mongoexport` (JSON) e guardar fora do repositório público até a revisão. Sem isso, só restam as capturas de tela e a lembrança do Ryan, e os três módulos viram conteúdo novo.
- **Origem e licença das imagens** usadas nas lições e perguntas.
- **Tipo `select`:** a ordem das palavras deve contar na versão nova?
- **Resultados do uso na escola:** existe algum registro (texto do TCC, questionário, número de alunos, observações)? Serve de linha de base para o estudo de caso.
