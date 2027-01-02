# Entrada do aluno

| RN | Regra | Origem | Validar |
|---|---|---|---|
| RN-01 | O aluno entra no app só com o código da turma e um apelido. O app não pede nem guarda e-mail, telefone, foto, nome completo, data de nascimento ou localização. | D5; Produto (privacidade, decisão de desenho 1); CLAUDE.md, regra 1 | jurídico |
| RN-02 | A entrada cria uma sessão anônima no backend, vinculada a uma única turma. Sem código de turma válido, o aluno não entra. | D4 (stakeholder, em nome do Ryan) | — |
| RN-03 | O apelido do aluno é visível só para o professor da turma. Nenhum aluno vê o apelido, o progresso ou as respostas de outro aluno. | Produto (privacidade, decisão de desenho 2) | jurídico |
| RN-04 | Quando o aluno troca de aparelho ou apaga os dados do app, ele entra de novo com o código da turma e o professor vincula a sessão nova ao mesmo apelido. O aluno não tem senha. | stakeholder, em nome do Ryan, resposta à P-01 em 05/12/2026 | jurídico |
| RN-50 | O apelido tem de 2 a 20 caracteres, só letras (com ou sem acento), números e espaço, sem espaço no começo nem no fim. É único na turma, sem diferenciar maiúsculas de minúsculas, porque o professor vincula a sessão nova pelo apelido (RN-04). A tela de entrada orienta o aluno a não usar o nome completo. | stakeholder, em nome do Ryan, na etapa 7 (05/12/2026); incluída aqui em 09/12/2026 | jurídico |
| RN-51 | Na troca de aparelho (RN-04), o aluno que entra com o código da turma e um apelido que já existe na turma é recusado e orientado a pedir ao professor. O professor toca em "liberar troca de aparelho" naquele aluno, o que abre uma janela de 15 minutos: a próxima entrada com esse apelido assume o aluno e o progresso dele, e a sessão antiga é apagada. A janela vale uma vez e só enquanto a turma está ativa. Assim, ninguém toma o lugar de um colega só por saber o código. | Proposta do Claude, aprovada pelo stakeholder, em nome do Ryan, em 09/12/2026 (etapa 13); detalha a RN-04 | jurídico |
