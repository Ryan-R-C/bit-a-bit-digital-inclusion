-- Helpers for the other test files, which run after this one (name order).
-- Unlike them, this file commits, so the helpers stay in the database.
begin;

create extension if not exists pgtap with schema extensions;

create schema if not exists tests;
grant usage on schema tests to anon, authenticated;

-- Fixed ids, so the tests read well.
create or replace function tests.id(label text) returns uuid
language sql immutable
as $$
  select ('00000000-0000-0000-0000-' || lpad(label, 12, '0'))::uuid
$$;

-- Acts as a signed-in user (teacher or anonymous student session).
create or replace function tests.authenticate_as(user_id uuid) returns void
language plpgsql
as $$
begin
  perform set_config(
    'request.jwt.claims',
    json_build_object('sub', user_id, 'role', 'authenticated')::text,
    true
  );
  perform set_config('role', 'authenticated', true);
end;
$$;

-- Acts as a request with no session at all.
create or replace function tests.as_anon() returns void
language plpgsql
as $$
begin
  perform set_config('request.jwt.claims', '', true);
  perform set_config('role', 'anon', true);
end;
$$;

-- Two teachers, one class each, and three students with progress:
--   teacher a1: class ca (code AAA234): Ana (d1, session 1), Bia (d2, session 2)
--   teacher b1: class cb (code BBB234): Caio (d3, session 3)
-- Call it as the superuser, inside the test transaction.
create or replace function tests.seed() returns void
language plpgsql
as $$
begin
  insert into auth.users (id, email) values
    (tests.id('a1'), 'prof.a@exemplo.test'),
    (tests.id('b1'), 'prof.b@exemplo.test');
  insert into public.teachers (id) values (tests.id('a1')), (tests.id('b1'));

  insert into public.classrooms (id, teacher_id, name, code, ends_on) values
    (tests.id('ca'), tests.id('a1'), '1º A', 'AAA234', private.today() + 60),
    (tests.id('cb'), tests.id('b1'), '1º B', 'BBB234', private.today() + 60);

  insert into auth.users (id, is_anonymous) values
    (tests.id('1'), true), (tests.id('2'), true), (tests.id('3'), true);
  insert into public.students (id, classroom_id, nickname, user_id) values
    (tests.id('d1'), tests.id('ca'), 'Ana', tests.id('1')),
    (tests.id('d2'), tests.id('ca'), 'Bia', tests.id('2')),
    (tests.id('d3'), tests.id('cb'), 'Caio', tests.id('3'));

  insert into public.lesson_progress
    (student_id, module_id, lesson_id, completed, best_correct, best_total,
     max_correct)
  values
    (tests.id('d1'), 'historia-da-computacao', 'abaco', true, 4, 5, 4),
    (tests.id('d2'), 'historia-da-computacao', 'abaco', false, 2, 5, 2),
    (tests.id('d3'), 'historia-da-computacao', 'abaco', true, 5, 5, 5);
end;
$$;

-- Runs a data-changing statement as the current role and returns how many
-- rows it changed (row level security hides rows instead of failing).
create or replace function tests.rows_changed(statement text) returns int
language plpgsql
as $$
declare
  changed int;
begin
  execute statement;
  get diagnostics changed = row_count;
  return changed;
end;
$$;

-- A new anonymous session, as Supabase creates on anonymous sign-in.
create or replace function tests.new_session(label text) returns uuid
language sql
as $$
  insert into auth.users (id, is_anonymous)
  values (tests.id(label), true)
  returning id
$$;

select plan(1);
select ok(true, 'test helpers ready');
select * from finish();

commit;
