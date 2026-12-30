# Backend: Supabase e servidor de conteúdo

Passo a passo para o Ryan criar e configurar o backend (etapa 13). Nenhuma etapa cria contas ou projetos pelo Ryan; nada aqui exige segredo no repositório.

## O que fica onde

| Parte | Onde | No repositório |
|---|---|---|
| Banco (professores, turmas, alunos, progresso) | Supabase, região South America (São Paulo), `sa-east-1` | `supabase/migrations/` |
| Regras de acesso por turma (RLS) | no próprio banco | mesmas migrações; testes em `supabase/tests/database/` |
| Login do professor e entrada anônima do aluno | Supabase Auth | ajustes em `supabase/config.toml` (repetir no painel) |
| Apagar turmas vencidas | `pg_cron`, todo dia às 00:05 de Brasília | `supabase/migrations/20261209120100_expiry_schedule.sql` |
| Conteúdo publicado (`catalog.json`, `rules.json`, `modules/`) | bucket público `content` do Supabase Storage | `content/` |

## 1. Criar o projeto

1. Em supabase.com, crie a organização e o projeto. Na região, escolha **South America (São Paulo)**. Guarde a senha do banco num gerenciador de senhas, nunca no repositório.
2. Anote a referência do projeto (o `<ref>` de `https://<ref>.supabase.co`).

## 2. Autenticação

No painel, em **Authentication**:

1. **Sign In / Providers:** deixe ligado "Allow new users to sign up". A entrada anônima cria um usuário novo, e o Claude entendeu que desligar o cadastro geral também a bloqueia; o passo 6 confere.
2. Ligue **Allow anonymous sign-ins** (entrada do aluno, RN-02).
3. No provedor **Email**, desligue o cadastro aberto: professores só entram por convite (decisão de 09/12/2026). No `config.toml` isso é `[auth.email] enable_signup = false`. Deixe desligados telefone e provedores externos.
4. **Rate Limits:** suba "anonymous sign-ins" de 30 para **150 por hora por IP**. O laboratório da escola sai por um só IP, e com 30 a segunda turma da hora ficaria de fora.
5. Não ligue CAPTCHA nem Turnstile: carregam recurso de terceiros no app (RN-44). O limite de tentativas de código por sessão fica no banco.
6. Depois de aplicar as migrações (passo 3), confira que um aluno consegue entrar sem e-mail.

## 3. Aplicar as migrações

Na máquina do Ryan, com o Supabase CLI:

```bash
supabase link --project-ref <ref>
```

```bash
supabase db push
```

Sem o CLI, copie no **SQL Editor** cada arquivo de `supabase/migrations/`, em ordem de nome.

Confira o agendamento diário:

```sql
select jobname, schedule, command from cron.job;
```

Deve aparecer `delete-expired-data`, `5 3 * * *` (03:05 UTC = 00:05 em Brasília).

## 4. Convidar um professor

1. **Authentication > Users > Invite user**, com o e-mail do professor.
2. No **SQL Editor**, dê o papel de professor a essa conta:

```sql
insert into public.teachers (id)
select id from auth.users where email = 'e-mail-do-professor@escola.exemplo';
```

Só quem tem linha em `public.teachers` cria turmas. Uma conta de e-mail sem essa linha não vê nada.

## 5. Publicar o conteúdo

1. **Storage > New bucket**, nome `content`, marcado como **Public**.
2. Envie, mantendo as pastas: `content/catalog.json`, `content/rules.json` e `content/modules/<id>/...` **só dos módulos que estão no catálogo**. Rascunhos fora do catálogo não sobem.
3. A origem do conteúdo é `https://<ref>.supabase.co/storage/v1/object/public/content`.
4. Confira CORS e `Range` (o download retoma de onde parou):

```bash
tool/content/check_origin.sh https://<ref>.supabase.co/storage/v1/object/public/content
```

O script precisa terminar com "The origin is ready for the app." Se falhar em CORS ou `Range`, a web não baixa ou não retoma o download.

O Storage guarda os arquivos em cache por cerca de uma hora: depois de trocar `catalog.json`, o app pode levar esse tempo para ver a versão nova.

## 6. `CONTENT_BASE_URL` em cada build

- **CI:** em GitHub, **Settings > Secrets and variables > Actions > Variables**, crie a variável de repositório `CONTENT_BASE_URL` com a origem do passo 5. Não é segredo. Os jobs de build web e Android passam a usá-la; sem ela, o app é construído sem download.
- **Na máquina:** `flutter run --dart-define=CONTENT_BASE_URL=<origem>` (ou `flutter build ...`, dentro de `app/`).

## 7. Chaves

- A chave pública do projeto (anon ou publishable) vai no app na etapa 14. Ela é pública por desenho: quem protege os dados são as regras de acesso no banco.
- A chave secreta (service_role ou secret) **nunca** vai no app nem no repositório.

## 8. O que o banco guarda (para a política de privacidade)

| Dado | Onde | Quem vê | Quando some |
|---|---|---|---|
| E-mail do professor (único dado pessoal) | `auth.users` | o próprio professor e o administrador do projeto | quando a conta é apagada |
| Turma: nome dado pelo professor, código, módulos, datas | `public.classrooms` | o professor da turma; o aluno vê a própria turma | na data de fim (no máximo 13 meses) ou quando o professor apaga |
| Apelido do aluno | `public.students` | o próprio aluno e o professor da turma (RN-03, RN-39) | com a turma, ou quando o professor remove o aluno |
| Sessão anônima | `auth.users`, sem e-mail | ninguém | com o aluno; sessão que não entrou em turma some em 1 dia |
| Progresso por lição | `public.lesson_progress` | o próprio aluno e o professor da turma | com o aluno |
| Medals kept (RN-30): kind and, for a module medal, the module | `public.kept_medals` (`supabase/migrations/20261230120000_kept_medals.sql`) | only the student | with the student |
| Tentativas de código errado | `private.join_attempts` | ninguém (fora da API) | em 1 dia |

**Para validar com o jurídico:** o Supabase guarda registros técnicos próprios (por exemplo, IP e navegador no log de autenticação), com retenção definida pelo plano. A política de privacidade precisa citar isso.

## 9. Testes do banco

- `tool/db/test.sh` aplica as migrações num PostgreSQL 16 descartável, com uma imitação mínima do Supabase (`tool/db/supabase_shim.sql`), e roda os testes pgTAP. Precisa de `postgresql-16` e `postgresql-16-pgtap`, e não roda como root (`runuser -u postgres -- tool/db/test.sh` num contêiner).
- No CI, o job "Database (PostgreSQL 16)" roda esse script, e o job "Database (Supabase CLI)" roda as mesmas migrações e testes no Supabase local do CLI (`supabase start` e `supabase test db`).
