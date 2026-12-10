# Regras de negócio

Escritas na etapa 1 (04/12/2026), depois do fechamento das decisões. O domínio (etapa 7), o backend (etapa 13) e o formato do conteúdo (etapa 4) implementam estas regras; cada teste de regra cita o número da RN.

## Como ler

- **Origem:** de onde vem a regra.
  - `D1` a `D12`: as decisões de `docs/questoes-de-produto.md`.
  - `Produto`: o próprio documento de produto.
  - `stakeholder, em nome do Ryan`: resposta dada pelo stakeholder em nome do Ryan, em 04/12/2026 (registrada em `docs/memoria/etapa-01.md`) ou, nas perguntas P-01 a P-08, em 05/12/2026.
  - `Inventário`: comportamento do TCC descrito em `docs/inventario-tcc.md`.
  - `Proposta`: regra proposta pelo Claude. Só vale depois do ok do stakeholder, em nome do Ryan, registrado na própria linha.
- **Validar:** `professor` (validar com um professor antes do piloto), `jurídico` (validar com alguém da área jurídica antes do lançamento).
- **Perguntas** ficam no fim, com a etapa que bloqueavam e a resposta. Uma regra que depende de pergunta aberta diz isso.
- Mudar uma RN exige registrar a mudança na memória, com data e origem. Não reaproveite números de regras apagadas.

## Entrada do aluno

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-01 | O aluno entra no app só com o código da turma e um apelido. O app não pede nem guarda e-mail, telefone, foto, nome completo, data de nascimento ou localização. | D5; Produto (privacidade, decisão de desenho 1); CLAUDE.md, regra 1 | jurídico |
| RN-02 | A entrada cria uma sessão anônima no backend, vinculada a uma única turma. Sem código de turma válido, o aluno não entra. | D4 (stakeholder, em nome do Ryan) | — |
| RN-03 | O apelido do aluno é visível só para o professor da turma. Nenhum aluno vê o apelido, o progresso ou as respostas de outro aluno. | Produto (privacidade, decisão de desenho 2) | jurídico |
| RN-04 | Quando o aluno troca de aparelho ou apaga os dados do app, ele entra de novo com o código da turma e o professor vincula a sessão nova ao mesmo apelido. O aluno não tem senha. | stakeholder, em nome do Ryan, resposta à P-01 em 05/12/2026 | jurídico |
| RN-50 | O apelido tem de 2 a 20 caracteres, só letras (com ou sem acento), números e espaço, sem espaço no começo nem no fim. É único na turma, sem diferenciar maiúsculas de minúsculas, porque o professor vincula a sessão nova pelo apelido (RN-04). A tela de entrada orienta o aluno a não usar o nome completo. | stakeholder, em nome do Ryan, na etapa 7 (05/12/2026); incluída aqui em 09/12/2026 | jurídico |
| RN-51 | Na troca de aparelho (RN-04), o aluno que entra com o código da turma e um apelido que já existe na turma é recusado e orientado a pedir ao professor. O professor toca em "liberar troca de aparelho" naquele aluno, o que abre uma janela de 15 minutos: a próxima entrada com esse apelido assume o aluno e o progresso dele, e a sessão antiga é apagada. A janela vale uma vez e só enquanto a turma está ativa. Assim, ninguém toma o lugar de um colega só por saber o código. | Proposta do Claude, aprovada pelo stakeholder, em nome do Ryan, em 09/12/2026 (etapa 13); detalha a RN-04 | jurídico |

## Conteúdo

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-05 | O conteúdo se organiza em módulo, lição e pergunta. Cada lição tem um texto, uma versão em leitura simplificada, narração em áudio e perguntas. O módulo tem glossário. | Produto (conteúdo e acessibilidade); Inventário (estrutura do TCC) | — |
| RN-06 | Cada módulo é um pacote de arquivos versionado, separado do código. Um módulo novo ou corrigido não exige versão nova do app. Cada pacote tem identificador estável e número de versão. | Produto ("conteúdo como dado"); CLAUDE.md, regra 4 | — |
| RN-07 | No lançamento entram 5 módulos: História da Computação, História da Internet e Arquitetura de Computadores (revisados), Pensamento Computacional e Segurança Digital e Golpes (novos). "Como a internet e os dados funcionam" e "IA no dia a dia" ficam para depois do lançamento. | D6 | — |
| RN-08 | Os três módulos do TCC são reescritos a partir das capturas de tela do TCC e de fontes oficiais. Se o export do banco do TCC aparecer, ele serve só como referência. | stakeholder, em nome do Ryan | — |
| RN-09 | Todo fato do conteúdo tem fonte registrada no pacote. Toda habilidade da BNCC citada vem do documento oficial. Nada é escrito de memória. | CLAUDE.md, regra 6; Produto (conteúdo) | professor |
| RN-10 | Toda lição fica marcada como "a validar com professor" até um professor validar, e a marcação registra quem validou e quando. | CLAUDE.md, regra 6 | professor |
| RN-11 | Nenhuma imagem do TCC é reaproveitada. As imagens são ilustrações próprias ou de licença aberta. Cada imagem tem fonte, licença e texto alternativo registrados e fica dentro do pacote do módulo. | stakeholder, em nome do Ryan; Inventário | — |
| RN-12 | IA só é usada pelo autor, para rascunhos de lições e perguntas e para gerar a narração. Todo texto e todo áudio gerados passam por revisão humana antes de entrar num pacote. O aluno não conversa com IA. | D7 | — |
| RN-13 | A narração em áudio é gerada antes e vai dentro do pacote do módulo, para tocar sem internet e sem custo por uso. | Produto (acessibilidade) | — |

## Perguntas e correção

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-14 | Há três tipos de pergunta: escolha única com texto, escolha única com imagem e montar a resposta com palavras. Um tipo novo exige mudar estas regras. | Inventário | — |
| RN-15 | Na escolha única (texto ou imagem), a resposta está certa quando a opção escolhida é a opção correta. Cada pergunta tem exatamente uma opção correta. | Inventário; Proposta do Claude, aprovada pelo stakeholder, em nome do Ryan em 05/12/2026 (exatamente uma) | — |
| RN-16 | Em "montar a resposta", a resposta está certa só quando as palavras escolhidas são exatamente as da resposta, **na mesma ordem**. Palavras a mais (distratores) ou a menos tornam a resposta errada. | stakeholder, em nome do Ryan; Inventário (distratores) | professor |
| RN-17 | Cada resposta está certa ou errada; não há acerto parcial. | Inventário | professor |
| RN-18 | Não dá para enviar uma resposta vazia. O resultado de uma pergunta nunca é herdado da pergunta anterior. | Proposta do Claude, aprovada pelo stakeholder, em nome do Ryan em 05/12/2026 (corrige o defeito 3 do inventário) | — |
| RN-19 | Depois de cada erro, o app mostra a resposta certa e uma explicação curta. Por isso, toda pergunta tem explicação no pacote. | stakeholder, em nome do Ryan; Inventário (campo `description` existia e não era usado) | professor |
| RN-20 | O resultado de cada resposta é indicado por texto e ícone, nunca só por cor, e é anunciado ao leitor de tela. | CLAUDE.md, regra 2; Inventário (layout) | — |

## Tentativas e conclusão de lição

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-21 | Uma tentativa é responder uma vez cada pergunta da lição, do começo ao fim. O placar da tentativa começa zerado e conta todas as respostas, inclusive a última. | Proposta do Claude, aprovada pelo stakeholder, em nome do Ryan em 05/12/2026 (corrige os defeitos 1 e 2 do inventário) | — |
| RN-22 | A lição é concluída quando uma tentativa tem pelo menos 70% de acertos, ou seja, acertos ÷ perguntas ≥ 0,70. Exemplos: 7 de 10 conclui; 4 de 6 (66,7%) não conclui; 5 de 6 conclui. | stakeholder, em nome do Ryan | professor |
| RN-23 | O aluno pode refazer qualquer lição quantas vezes quiser, concluída ou não. | stakeholder, em nome do Ryan | professor |
| RN-24 | Vale a melhor tentativa: o resultado guardado da lição é o maior percentual de acertos já obtido, e uma lição concluída nunca deixa de estar concluída. | stakeholder, em nome do Ryan | professor |
| RN-25 | Errar nunca tira pontos já ganhos. Uma tentativa pior que a melhor não muda pontos, nível, medalhas nem progresso. | stakeholder, em nome do Ryan | professor |
| RN-26 | O módulo é concluído quando todas as suas lições estão concluídas. O progresso do módulo é lições concluídas ÷ lições do módulo e nunca passa de 100%. | Inventário (corrige o defeito 4) | — |
| RN-27 | As lições de um módulo são feitas em ordem: a próxima lição só abre quando a anterior é concluída. Os módulos ficam livres entre si. A trava é regra do domínio; o pacote de conteúdo só guarda a ordem das lições. | stakeholder, em nome do Ryan, resposta à P-02 em 05/12/2026 | professor |

## Pontos, níveis e medalhas

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-28 | O aluno ganha pontos por lição concluída. Refazer uma lição só rende pontos se a nova tentativa for melhor que a melhor anterior. Repetir uma lição não acumula pontos. Uma lição concluída vale 10 pontos, mais 1 ponto por acerto, contando o maior número de acertos já obtido na lição. Assim, os pontos não caem quando uma atualização do módulo muda o número de perguntas e a melhor tentativa passa a ser uma com menos acertos. | Produto (gamificação: "pontos e níveis por lição concluída"); stakeholder, em nome do Ryan (melhor tentativa); stakeholder, em nome do Ryan, resposta à P-03 em 05/12/2026; stakeholder, em nome do Ryan, depois da etapa 7 (maior número de acertos, registrado em 09/12/2026) | professor |
| RN-29 | O nível do aluno vem dos pontos acumulados e nunca diminui. O aluno sobe um nível a cada 50 pontos. As faixas ficam no pacote de regras, não no código. | Produto (gamificação); RN-25; stakeholder, em nome do Ryan, resposta à P-04 em 05/12/2026 | — |
| RN-30 | Medalhas premiam conquistas claras e previsíveis, como "terminou o módulo de Internet". Toda medalha mostra antes como se ganha. Não há medalha aleatória. As medalhas são três: uma por módulo concluído; uma por chegar a 100% de acertos numa lição, em qualquer tentativa (premia a persistência, não o acerto de primeira); e uma por usar a narração em áudio numa lição inteira. | Produto (gamificação); stakeholder, em nome do Ryan, resposta à P-05 em 05/12/2026 (com o ajuste dos 100%) | professor |
| RN-31 | Pontos, nível e medalhas são vistos só pelo próprio aluno e pelo professor da turma. | Produto (privacidade); CLAUDE.md, regra 1 | jurídico |

## Turma e meta coletiva

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-32 | A turma tem desafios com meta coletiva. O que os alunos veem do desafio é só o total da turma, sem identificar nenhum aluno. O professor define a meta: um número de lições concluídas pela turma até uma data. Os alunos veem só a barra da turma. | Produto (gamificação); RN-03; stakeholder, em nome do Ryan, resposta à P-06 em 05/12/2026 | jurídico |

## Offline e sincronização

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-33 | O aluno baixa o módulo inteiro de uma vez (lições, imagens, glossário e áudio). Depois do download, o módulo funciona sem internet. | D9; Produto (offline) | — |
| RN-34 | O progresso é gravado primeiro no aparelho e entra numa fila de sincronização que sobrevive ao fechamento do app. A fila é enviada quando a rede volta. | D9; Produto (arquitetura) | — |
| RN-35 | Em conflito entre o aparelho e o servidor, vale o maior progresso, lição por lição: a lição fica concluída se estiver concluída em algum lado, e o resultado guardado é a melhor tentativa entre os dois. Pontos, nível e medalhas são recalculados a partir desse resultado, e nada volta atrás. | Produto ("vale o maior progresso"); RN-24 | — |

## Professor

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-36 | O professor usa o mesmo app que o aluno (Android e web), com um papel de professor. Ele entra com conta própria e é o adulto responsável pela turma no app. | D8; D4; Produto (privacidade, decisão de desenho 4) | jurídico |
| RN-37 | O professor cria a turma, recebe o código da turma e escolhe quais módulos a turma usa. | Produto (público) | — |
| RN-38 | O professor vê o progresso só das suas turmas. Um professor ou aluno de uma turma nunca lê dados de outra; essa regra é aplicada no banco, não só no app. | D4; Produto (privacidade) | jurídico |
| RN-39 | O professor vê o progresso de cada aluno pelo apelido, porque é o adulto responsável e precisa saber quem está com dificuldade. Essa tela é só do professor e nunca é projetada para a turma. | stakeholder, em nome do Ryan, resposta à P-07 em 05/12/2026 | jurídico |
| RN-40 | A escola informa os responsáveis antes do uso. O app não coleta autorização dos responsáveis. | Produto (privacidade, decisão de desenho 4) | jurídico |

## Retenção e exclusão de dados

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-41 | O progresso fica guardado por turma e é apagado ao fim do ano letivo, ou antes, se a escola pedir. O professor informa a data de fim ao criar a turma; ao chegar a data, a turma é apagada. O app avisa o professor 7 dias antes de apagar. A escola pede a exclusão antecipada ao professor, e o professor apaga a turma. | Produto (privacidade, decisão de desenho 5); stakeholder, em nome do Ryan, resposta à P-08 em 05/12/2026 (com o aviso de 7 dias) | jurídico |
| RN-42 | Apagar uma turma apaga as sessões, os apelidos e o progresso dos alunos dela, no servidor. | Produto (privacidade); Proposta do Claude, aprovada pelo stakeholder, em nome do Ryan em 05/12/2026 (escopo da exclusão) | jurídico |

## Proibições

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-43 | O app não tem: chat; perfil público; conteúdo de aluno visível para outros alunos; ranking individual público; anúncios; compras; moedas virtuais; caixas de recompensa ou qualquer prêmio aleatório; sequência diária que pune quem falta; ferramentas de análise ou rastreamento de terceiros. | Produto (gamificação e privacidade); CLAUDE.md, regra 1 | jurídico |
| RN-44 | O app não carrega recursos de terceiros em tempo de execução (por exemplo, fontes do Google). Tudo que não for o backend do próprio app vai dentro do app ou do pacote do módulo. | Inventário (o TCC enviava o IP do aluno ao Google); RN-43 | — |
| RN-45 | Medidas de uso (lições concluídas, tempo por lição, onde os alunos desistem) são calculadas pelo próprio backend e publicadas só em números agregados. | Produto (avaliação); RN-43 | jurídico |

## Plataformas, lojas e documentação

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-46 | O lançamento é na web e no Android. O iOS vem depois do lançamento. | D10 | — |
| RN-47 | A web tem um site em HTML (apresentação, guia do professor e política de privacidade) e o app Flutter em `/app`. | Produto (arquitetura e lançamento) | — |
| RN-48 | A publicação no Google Play usa a conta pessoal do Ryan; o iOS virá por parceria. O Ryan cria as contas e faz os pagamentos na etapa do beta; nenhuma etapa antes disso cria conta ou paga. | D11; stakeholder, em nome do Ryan | — |
| RN-49 | Nenhum documento cita números do uso do TCC na escola em 2024 até o Ryan trazer o registro (texto do TCC). | stakeholder, em nome do Ryan | — |

## Perguntas

Todas respondidas pelo stakeholder, em nome do Ryan, em 05/12/2026; nenhuma está aberta. As respostas já estão nas RN indicadas.

| # | Pergunta | Bloqueava | Proposta do Claude | Resposta (stakeholder, em nome do Ryan) |
|---|---|---|---|---|
| P-01 | O que acontece com o progresso quando o aluno troca de aparelho ou apaga os dados do app? | Etapa 13 | O professor vê o apelido na turma e pode vincular uma sessão nova ao mesmo aluno, sem que o aluno precise de senha | Aceita (RN-04) |
| P-02 | As lições de um módulo precisam ser feitas em ordem? | Etapa 7 | Em ordem: a próxima lição só abre quando a anterior é concluída, porque o conteúdo se apoia na lição anterior | Em ordem dentro do módulo; módulos livres entre si (RN-27) |
| P-03 | Quantos pontos vale uma lição concluída? Muda com o percentual de acertos? | Etapa 7 | 10 pontos por lição concluída, mais 1 ponto por acerto na melhor tentativa | Aceita (RN-28) |
| P-04 | Quais são as faixas de nível? | Etapa 7 | Faixas fixas e curtas (por exemplo, um nível a cada 50 pontos), definidas no pacote de regras e não no código | Aceita (RN-29) |
| P-05 | Quais medalhas existem? | Etapa 11 | Uma por módulo concluído, uma por lição feita sem erro e uma por usar a narração em áudio numa lição inteira | Aceita com ajuste: em vez de "lição feita sem erro", "chegou a 100% numa lição", em qualquer tentativa (RN-30) |
| P-06 | Qual é a meta coletiva da turma e quem a define? | Etapa 14 | O professor escolhe um número de lições concluídas pela turma até uma data; os alunos veem só a barra da turma | Aceita (RN-32) |
| P-07 | O professor vê o progresso de cada aluno, pelo apelido, ou só o agregado da turma? | Etapa 14 | Por apelido, porque o professor é o adulto responsável e precisa saber quem está com dificuldade; nunca projetado para a turma | Aceita; continua "validar com jurídico" (RN-39) |
| P-08 | Como se define o fim do ano letivo para apagar os dados, e quem pede a exclusão antecipada? | Etapa 13 | O professor informa a data de fim ao criar a turma; ao chegar a data, a turma é apagada. A escola pede a exclusão antecipada ao professor, e o professor apaga a turma | Aceita, com aviso ao professor 7 dias antes de apagar (RN-41) |
