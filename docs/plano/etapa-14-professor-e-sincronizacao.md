# Etapa 14 — Professor e sincronização

**Objetivo:** papel de professor no app e progresso sincronizado com o servidor.
**Depende de:** etapas 13, 8 e 10. **Decisões que bloqueiam:** 4, 8 e 9, fechadas. **Perguntas das RN:** P-06 (meta coletiva) e P-07 (progresso por apelido), respondidas em 05/12/2026 (RN-32 e RN-39). **Branch:** `etapa-14/professor-e-sincronizacao`.

## Tarefas

- [ ] Telas do professor: entrar, criar turma, ver e compartilhar o código, escolher módulos, acompanhar progresso (por apelido, só para o professor e nunca projetado para a turma, RN-39), apagar a turma. Feito em PRs abertos (25/12): entrada e lista (#76), criar turma e código (#77), tela da turma com troca de aparelho e remoção (#78), módulos, apagar e aviso de 7 dias (#79); textos do #77 ao #79 esperam a revisão do Ryan.
- [ ] Modo de apresentação para aula com projetor (texto grande, sem dados de alunos na tela).
- [ ] Enviar a fila de sincronização ao servidor quando a rede voltar; conflito "vale o maior progresso"; reenvio idempotente. O caso de uso no domínio (#68, na `main`) e a mescla no banco (#69, no #72); o cliente do Supabase e a entrada do aluno (#73), o envio ao servidor (#74) e a sincronização ligada no app, com busca no início, na entrada e na volta ao app (#75, RN-51), em PRs abertos.
- [ ] Meta coletiva da turma (sem ranking individual).
- [ ] Testes de sincronização com rede caindo e com dois aparelhos. Feitos no #84, que, com o #83 (medalhas guardadas no servidor), chega à `main` pelo #85: passaram no código atual, sem defeito encontrado.

## Critério de pronto

Sincronização testada com queda de rede; professor só vê a própria turma; meta coletiva sem dados individuais expostos a outros alunos.
