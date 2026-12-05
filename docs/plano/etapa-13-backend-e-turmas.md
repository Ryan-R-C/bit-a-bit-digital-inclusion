# Etapa 13 — Backend e turmas

**Objetivo:** servidor mínimo para turmas, código da turma, conta de professor e progresso, com acesso restrito por turma.
**Depende de:** etapa 7. **Decisões que bloqueiam:** 1 (escopo e suporte), 4 (Supabase, Firebase ou outro), 5 (entrada do aluno), 8 (papel do professor). **Branch:** `etapa-13/backend-e-turmas`.

## Tarefas

- [ ] Esquema: professor, turma (código, ano letivo, módulos escolhidos), aluno (apelido, sem dado pessoal), progresso, eventos de sincronização.
- [ ] Regras de acesso no banco: aluno só lê e escreve o próprio progresso; professor só vê as próprias turmas.
- [ ] Login do professor; entrada do aluno por código da turma e apelido, com sessão anônima vinculada à turma.
- [ ] Expiração: apagar dados da turma no fim do ano letivo ou a pedido da escola (tarefa agendada e teste).
- [ ] Migrações versionadas no repositório e testes das regras de acesso.
- [ ] Hospedagem em região que atenda à LGPD; registrar na memória.
- [ ] Nada de segredos no repositório.

## Critério de pronto

Testes automatizados provam que um aluno não lê dados de outro aluno nem de outra turma e que a expiração apaga tudo da turma.
