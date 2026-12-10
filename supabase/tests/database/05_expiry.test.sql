-- Expiry (RN-41, RN-42): at its end date the class is deleted with its
-- students, their sessions and progress; the teacher can delete it before.
begin;
select plan(20);
select tests.seed();

-- A class that ends today, with one student.
insert into public.classrooms (id, teacher_id, name, code, created_on, ends_on)
values (tests.id('ce'), tests.id('a1'), 'Fim', 'EEE234',
        private.today() - 200, private.today());
insert into auth.users (id, is_anonymous) values (tests.id('e1'), true);
insert into public.students (id, classroom_id, nickname, user_id)
values (tests.id('de'), tests.id('ce'), 'Edu', tests.id('e1'));
insert into public.lesson_progress (student_id, module_id, lesson_id)
values (tests.id('de'), 'historia-da-internet', 'arpanet');

-- Leftovers: an old wrong-code attempt, and anonymous sessions that never
-- joined a class (one old, one recent).
insert into auth.users (id, is_anonymous, created_at) values
  (tests.id('f1'), true, now() - interval '2 days'),
  (tests.id('f2'), true, now() - interval '1 hour');
insert into private.join_attempts (user_id, attempted_at)
values (tests.id('f2'), now() - interval '2 days'),
       (tests.id('f2'), now());

select is(
  private.delete_expired_data(),
  '{"classrooms": 1, "orphan_sessions": 1, "join_attempts": 1}'::jsonb,
  'the daily job reports what it deleted');
select is_empty($$ select 1 from public.classrooms where id = tests.id('ce') $$,
  'the expired class is deleted');
select is_empty($$ select 1 from public.students where id = tests.id('de') $$,
  'its students are deleted');
select is_empty(
  $$ select 1 from public.lesson_progress where student_id = tests.id('de') $$,
  'their progress is deleted');
select is_empty($$ select 1 from auth.users where id = tests.id('e1') $$,
  'their anonymous sessions are deleted');
select is((select count(*)::int from public.classrooms), 2,
  'active classes stay');
select is((select count(*)::int from public.lesson_progress), 3,
  'progress of active classes stays');
select is((select count(*)::int from public.teachers), 2, 'teachers stay');
select is_empty($$ select 1 from auth.users where id = tests.id('f1') $$,
  'an old session that never joined is deleted');
select isnt_empty($$ select 1 from auth.users where id = tests.id('f2') $$,
  'a recent session that has not joined yet stays');

-- The teacher deletes a class before its end (RN-41, the school asks).
select tests.authenticate_as(tests.id('b1'));
select is(
  tests.rows_changed(
    $$ delete from public.classrooms where id = tests.id('ca') $$),
  0, 'another teacher cannot delete the class');
reset role;
select tests.authenticate_as(tests.id('a1'));
select is(
  tests.rows_changed(
    $$ delete from public.classrooms where id = tests.id('ca') $$),
  1, 'the teacher deletes their class');
reset role;
select is_empty(
  $$ select 1 from public.students where classroom_id = tests.id('ca') $$,
  'the deleted class has no students left');
select is_empty(
  $$ select 1 from auth.users where id in (tests.id('1'), tests.id('2')) $$,
  'and no sessions left');
select results_eq($$ select student_id from public.lesson_progress $$,
  $$ values (tests.id('d3')) $$, 'only the other class progress remains');

-- At most 13 months, and an end after the start.
select throws_ok(
  $$ insert into public.classrooms (teacher_id, name, code, created_on, ends_on)
     values (tests.id('b1'), 'Longa', 'MNP234', '2027-01-31', '2028-03-01') $$,
  '23514', null, 'a class cannot last more than 13 months');
select lives_ok(
  $$ insert into public.classrooms (teacher_id, name, code, created_on, ends_on)
     values (tests.id('b1'), 'Limite', 'MNP235', '2027-01-31', '2028-02-29') $$,
  '13 months is the limit (the last day of a shorter month)');

-- The 7-day warning, for the teacher only.
update public.classrooms set ends_on = private.today() + 5
where id = tests.id('cb');
select tests.authenticate_as(tests.id('b1'));
select results_eq(
  $$ select id, days_left from public.classroom_expiry_warnings $$,
  $$ values (tests.id('cb'), 5) $$,
  'the teacher is warned 7 days or less before the end');
select throws_ok(
  $$ update public.classrooms set ends_on = created_on + 400
     where id = tests.id('cb') $$,
  '23514', null, 'the teacher cannot push the end past 13 months');
reset role;
select tests.authenticate_as(tests.id('3'));
select is_empty($$ select 1 from public.classroom_expiry_warnings $$,
  'students get no warning rows');
reset role;

select * from finish();
rollback;
