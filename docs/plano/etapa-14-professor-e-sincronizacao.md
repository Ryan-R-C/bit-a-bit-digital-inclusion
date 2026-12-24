# Etapa 14 — Professor e sincronização

**Objetivo:** papel de professor no app e progresso sincronizado com o servidor.
**Depende de:** etapas 13, 8 e 10. **Decisões que bloqueiam:** 4, 8 e 9, fechadas. **Perguntas das RN:** P-06 (meta coletiva) e P-07 (progresso por apelido), respondidas em 05/12/2026 (RN-32 e RN-39). **Branch:** `etapa-14/professor-e-sincronizacao`.

## Tarefas

- [ ] Telas do professor: entrar, criar turma, ver e compartilhar o código, escolher módulos, acompanhar progresso (por apelido, só para o professor e nunca projetado para a turma, RN-39), apagar a turma.
- [ ] Modo de apresentação para aula com projetor (texto grande, sem dados de alunos na tela).
- [ ] Enviar a fila de sincronização ao servidor quando a rede voltar; conflito "vale o maior progresso"; reenvio idempotente. Em parte: o caso de uso no domínio (#68) e a mescla no banco (#69); falta ligar no app, com o cliente do Supabase.
- [ ] Meta coletiva da turma (sem ranking individual).
- [ ] Testes de sincronização com rede caindo e com dois aparelhos.

## Critério de pronto

Sincronização testada com queda de rede; professor só vê a própria turma; meta coletiva sem dados individuais expostos a outros alunos.
