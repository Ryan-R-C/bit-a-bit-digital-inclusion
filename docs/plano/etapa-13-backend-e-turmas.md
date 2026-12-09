# Etapa 13 — Backend e turmas

**Objetivo:** servidor mínimo para turmas, código da turma, conta de professor e progresso, com acesso restrito por turma.
**Depende de:** etapa 7. **Decisões que bloqueiam:** 1, 4 (Supabase), 5 e 8, fechadas. **Perguntas das RN:** P-01 (troca de aparelho) e P-08 (fim do ano letivo, aviso de 7 dias e exclusão), respondidas em 05/12/2026 (RN-04 e RN-41). **Branch:** `etapa-13/backend-e-turmas`.

## Tarefas

- [ ] Servir o conteúdo publicado (`catalog.json`, `rules.json` e `modules/<id>/<arquivo>`), por exemplo no Supabase Storage, com CORS para a web e respostas a `Range` (206) para o download continuar de onde parou. Definir o `CONTENT_BASE_URL` de cada build (etapa 8).
- [ ] Esquema: professor, turma (código, ano letivo, módulos escolhidos), aluno (apelido, sem dado pessoal), progresso, eventos de sincronização.
- [ ] Regras de acesso no banco: aluno só lê e escreve o próprio progresso; professor só vê as próprias turmas.
- [ ] Login do professor; entrada do aluno por código da turma e apelido, com sessão anônima vinculada à turma. Definir o formato do código da turma (aberto na etapa 7). Apelido único na turma sem diferenciar maiúsculas, também no banco (RN-04).
- [ ] Expiração: apagar dados da turma no fim do ano letivo ou a pedido da escola (tarefa agendada e teste).
- [ ] Migrações versionadas no repositório e testes das regras de acesso.
- [ ] Hospedagem em região que atenda à LGPD; registrar na memória.
- [ ] Nada de segredos no repositório.

## Critério de pronto

Testes automatizados provam que um aluno não lê dados de outro aluno nem de outra turma e que a expiração apaga tudo da turma.
