# Memória — Etapa 13: Backend e turmas

Período: 09/12/2026. PR: #13.

## Resultado

- **Domínio** (`packages/domain`, 128 testes, cobertura 95,4%):
  - `ClassCode`: código da turma com geração, leitura e exibição.
  - `Classroom.code` passa a ser um `ClassCode`.
  - `Classroom.latestEndFor`: limite de 13 meses para a data de fim.
- **Banco** (`supabase/migrations/`):
  - `20261209120000_classrooms.sql` cria as tabelas `teachers`, `classrooms`, `students` e `lesson_progress`, mais `private.join_attempts`. Tem também as regras de acesso (RLS), as funções `create_classroom`, `join_classroom` e `allow_device_change`, a visão `classroom_expiry_warnings` e a função `private.delete_expired_data()`.
  - `20261209120100_expiry_schedule.sql` agenda a expiração todo dia às 00:05 de Brasília, com `pg_cron`.
- **Testes do banco:** 95 testes pgTAP em `supabase/tests/database/`.
  - Provam o critério de pronto: um aluno não lê dados de outro aluno nem de outra turma, e a expiração apaga tudo da turma.
  - Uma checagem de mutação confirmou que eles pegam uma regra de acesso aberta e uma expiração errada.
- **Como os testes rodam:**
  - `tool/db/test.sh` sobe um PostgreSQL 16 descartável com `tool/db/supabase_shim.sql`, uma imitação mínima do Supabase.
  - No CI, o job "Database (PostgreSQL 16)" roda esse script, e o job "Database (Supabase CLI)", com o CLI 3.5.0, roda as mesmas migrações e testes no Supabase local.
- **Conteúdo:**
  - `tool/content/check_origin.sh <origem>` confere CORS, `206` com `Content-Range` e a pré-checagem de CORS (preflight) do cabeçalho `Range`. Foi testado contra um servidor local bom e um ruim.
  - Os builds web e Android do CI recebem `--dart-define=CONTENT_BASE_URL` da variável de repositório `vars.CONTENT_BASE_URL`.
- **Documentação:**
  - `docs/backend.md` tem o passo a passo para o Ryan: projeto, autenticação, migrações, convite de professor, bucket `content`, variável do CI, chaves e a tabela de dados guardados (para a política de privacidade).
  - `supabase/config.toml` traz as configurações de autenticação que o painel deve repetir.
- **Regra nova:** RN-51 (troca de aparelho).

## Decisões (e por quê)

Aprovadas pelo stakeholder, em nome do Ryan, em 09/12/2026, com o plano:

1. **Código da turma:** 6 caracteres do alfabeto `23456789ABCDEFGHJKMNPQRSTUVWXYZ` (sem 0, O, 1, I e L), exibido como `ABC-234`.
   - O aluno digita em maiúsculas ou minúsculas, com ou sem hífen e espaços.
   - O código só vale enquanto a turma está ativa (`hoje < ends_on`).
   - Há limite de tentativas por sessão no banco.
2. **Troca de aparelho:** janela de 15 minutos liberada pelo professor, registrada como RN-51 ("validar com jurídico").
3. **Professor:** e-mail e senha, só por convite no piloto, com o cadastro aberto desligado. **O e-mail do professor é o único dado pessoal guardado** (fica em `auth.users`); isso entra na política de privacidade.
4. **Data de fim:** no máximo 13 meses depois da criação (`check` no banco e `Classroom.latestEndFor` no domínio).
5. **Hospedagem:** Supabase em `sa-east-1` (São Paulo), com o conteúdo num bucket público do Storage. O Ryan cria o projeto, aplica as migrações e confere CORS e `Range`; o Claude não cria contas nem projetos.
6. **Testes:** imitação do `auth` com PostgreSQL 16, aqui e no CI, mais um job com o Supabase CLI (versão fixada). Não tentar baixar o CLI neste contêiner.

Decisões do Claude nesta etapa (para revisão):

- **Limite de tentativas:** 10 códigos errados por hora por sessão. Só código errado conta; apelido ocupado não conta.
- **Expiração:**
  - A turma é apagada quando a data de fim chega: o job apaga turmas com `ends_on <= hoje`, e "hoje" é a data de Brasília.
  - O mesmo job apaga sessões anônimas que não entraram em turma em 1 dia e tentativas com mais de 1 dia.
- **Apagar um aluno apaga a sessão anônima dele.** Um gatilho em `students` faz isso, valha o caminho que for: o professor remove o aluno, a turma é apagada ou expira. Na troca de aparelho, a sessão antiga também é apagada (RN-42).
- **Professor pode remover um aluno da turma.** É um `delete` com RLS.
- **Turma tem um `name`** (de 1 a 40 caracteres, como "1º A"), para o professor distinguir as turmas. Não guarda "ano letivo": a data de fim já cobre isso.
- **Papel de professor:** é uma linha em `public.teachers`, inserida pelo Ryan por SQL depois do convite. Uma conta de e-mail sem essa linha não cria turma nem vê nada.
- **Só sessão anônima entra como aluno:** quem entra com conta de professor recebe `not_anonymous`.
- **`join_classroom` devolve um status em vez de lançar erro.** Se lançasse, a tentativa de código errado registrada seria desfeita junto com o erro.
- **Progresso:** uma linha por lição, espelhando `LessonProgress`. A junção "vale o maior" no servidor (RN-35), as medalhas guardadas e o cliente `supabase_flutter` ficam para a etapa 14.
- **Limite de entradas anônimas:** 150 por hora por IP (o padrão do Supabase é 30). Um laboratório de escola sai por um só IP.
- **Sem CAPTCHA nem Turnstile,** que a documentação do Supabase recomenda, porque carregam recurso de terceiros (RN-44).

## Achados sobre o ambiente, as ferramentas e as fontes

- **Postgres e pgTAP:** o contêiner tem o PostgreSQL 16. O pgTAP veio por `apt-get install postgresql-16-pgtap`, depois de um `apt-get update`.
- **`initdb` recusa o root:** rode `runuser -u postgres -- tool/db/test.sh`.
- **Docker e Supabase CLI:**
  - O `dockerd` sobe com `sudo`, mas baixar o Supabase CLI e a imagem dele foi recusado pelo sistema de permissões. O stakeholder pediu para não tentar de novo.
  - O job do CLI no CI é a única execução no Supabase real.
- **Limite de entradas anônimas:** o padrão do Supabase é de 30 por hora por IP, e dá para mudar no painel ou em `[auth.rate_limit] anonymous_users` (documentação "Auth rate limits" do Supabase).
- **Função dentro de `check`:** roda com o papel de quem escreve. Por isso `authenticated` precisa de `execute` nas funções de validação do esquema `private`.
- **Contagem de linhas nos testes:** um `with ... update` não pode ficar dentro de uma subconsulta. Os testes usam `tests.rows_changed(sql)`.

## Regras de implementação que não estão nas RN

- **Mesma regra nos dois lados:** o formato do apelido (RN-50) e o alfabeto do código estão no domínio (Dart) e no banco (SQL). Mudou um, mude o outro.
- **Esquema `private`:** guarda as funções auxiliares e a tabela de tentativas, fora da API. As funções que as políticas usam são `security definer`, para que as políticas não chamem umas às outras sem fim.
- **Permissões:** as migrações começam revogando tudo de `anon` e `authenticated` e dão só o necessário, inclusive por coluna. Ninguém muda o código da turma; o aluno não muda `student_id`, módulo nem lição.
- **Testes:** cada arquivo roda numa transação desfeita no fim (`rollback`), menos `00_helpers.test.sql`. Os ids são fixos (`tests.id('d1')`) e os dados vêm de `tests.seed()`.

## Pendências

- **Com o Ryan, por `docs/backend.md`:**
  - criar o projeto em `sa-east-1`;
  - configurar a autenticação: cadastro por e-mail desligado, entrada anônima ligada, limite de 150;
  - aplicar as migrações e conferir o `cron.job`;
  - convidar os professores;
  - criar o bucket `content`, publicar o catálogo e rodar `check_origin.sh`;
  - criar a variável `CONTENT_BASE_URL` no GitHub.
- **Conferir no projeto real** que, com o cadastro por e-mail desligado, a entrada anônima continua funcionando.
- **Etapa 14:**
  - cliente `supabase_flutter` (dependência nova, pedir aprovação);
  - função de sincronização com a junção RN-35 no servidor;
  - medalhas guardadas;
  - telas do professor (turmas, alunos, "liberar troca de aparelho" e aviso de 7 dias);
  - mensagens da entrada para cada status de `join_classroom`.
- **Jurídico:**
  - RN-51;
  - o e-mail do professor como único dado pessoal;
  - os registros técnicos do próprio Supabase (IP no log de autenticação), que a política de privacidade precisa citar.

## Armadilhas

- **Se o job do Supabase CLI falhar e o do PostgreSQL 16 passar,** a imitação divergiu do Supabase real: corrija a imitação ou a migração, nunca apague o teste.
- **`auth.users` real:** as migrações apagam linhas de `auth.users` com `security definer`. O dono das funções é `postgres`, que no Supabase pode fazer isso; o job do CLI confere.
- **Fuso:** "hoje" é `private.today()`, a data de Brasília. Não use `current_date` (UTC) nas regras de data.

## Aprovação

O PR #13 foi mesclado na `main` pelo stakeholder, com os 5 jobs do CI verdes, e as decisões do Claude nesta etapa foram aprovadas: 10 tentativas de código erradas por hora, horário de Brasília, sessões anônimas sem turma apagadas em 1 dia, o professor pode remover aluno, nome da turma, papel de professor concedido por SQL, 150 entradas anônimas por hora por IP e sem CAPTCHA.

## Próximo passo

A etapa 14 (Professor e sincronização) depende da 10, que depende da 3 e da 9, e as duas dependem da 2. A etapa livre agora é a **2 (Design system no Figma)**, que destrava a 3 e a 9. Antes da 14, o Ryan cria o projeto Supabase pelo `docs/backend.md`.
