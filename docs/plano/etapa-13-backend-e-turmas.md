# Etapa 13 — Backend e turmas

**Objetivo:** servidor mínimo para turmas, código da turma, conta de professor e progresso, com acesso restrito por turma.
**Depende de:** etapa 7. **Decisões que bloqueiam:** 1, 4 (Supabase), 5 e 8, fechadas. **Perguntas das RN:** P-01 (troca de aparelho) e P-08 (fim do ano letivo, aviso de 7 dias e exclusão), respondidas em 05/12/2026 (RN-04 e RN-41). **Branch:** `etapa-13/backend-e-turmas`.

## Tarefas

- [x] Servir o conteúdo publicado (`catalog.json`, `rules.json` e `modules/<id>/<arquivo>`), por exemplo no Supabase Storage, com CORS para a web e respostas a `Range` (206) para o download continuar de onde parou. Definir o `CONTENT_BASE_URL` de cada build (etapa 8).
- [x] Esquema: professor, turma (código, ano letivo, módulos escolhidos), aluno (apelido, sem dado pessoal), progresso, eventos de sincronização.
- [x] Regras de acesso no banco: aluno só lê e escreve o próprio progresso; professor só vê as próprias turmas.
- [x] Login do professor; entrada do aluno por código da turma e apelido, com sessão anônima vinculada à turma. Definir o formato do código da turma (aberto na etapa 7). Apelido único na turma sem diferenciar maiúsculas, também no banco (RN-04).
- [x] Expiração: apagar dados da turma no fim do ano letivo ou a pedido da escola (tarefa agendada e teste).
- [x] Migrações versionadas no repositório e testes das regras de acesso.
- [x] Hospedagem em região que atenda à LGPD; registrar na memória.
- [x] Nada de segredos no repositório.

## Critério de pronto

Testes automatizados provam que um aluno não lê dados de outro aluno nem de outra turma e que a expiração apaga tudo da turma.

## Resultado

Feita em 09/12/2026. Detalhes em `docs/memoria/etapa-13.md`.

- Migrações em `supabase/migrations/`, testes pgTAP em `supabase/tests/database/` (95 testes), rodados por `tool/db/test.sh` (PostgreSQL 16) e pelo Supabase CLI no CI.
- Código da turma (`ClassCode`) e limite de 13 meses (`Classroom.latestEndFor`) no domínio.
- Troca de aparelho registrada como RN-51.
- `tool/content/check_origin.sh` confere CORS e `Range` da origem do conteúdo; `CONTENT_BASE_URL` dos builds vem da variável `vars.CONTENT_BASE_URL` do CI.
- Projeto Supabase, migrações aplicadas, convite dos professores e conteúdo publicado: com o Ryan, pelo passo a passo em `docs/backend.md`. A hospedagem é `sa-east-1` (São Paulo).
