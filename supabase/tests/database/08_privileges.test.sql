-- Privileges the API must never have, written down as tests: nobody makes
-- themselves a teacher, students enter only through join_classroom,
-- progress rows keep their owner and lesson and only move forward, and the
-- private schema stays private (RN-01 to RN-04, RN-24, RN-35, RN-38).
begin;
select plan(21);
select tests.seed();

-- Someone signed in with email but not invited as a teacher.
insert into auth.users (id, email) values (tests.id('a3'), 'x@exemplo.test');
select tests.authenticate_as(tests.id('a3'));
select throws_ok(
  $$ insert into public.teachers (id) values (tests.id('a3')) $$,
  '42501', null, 'a signed-in user cannot make themselves a teacher');
reset role;

-- A teacher cannot invite another teacher or skip create_classroom.
select tests.authenticate_as(tests.id('a1'));
select throws_ok(
  $$ insert into public.teachers (id) values (tests.id('a3')) $$,
  '42501', null, 'a teacher cannot add teachers');
select throws_ok(
  $$ insert into public.classrooms (teacher_id, name, code, ends_on)
     values (tests.id('a1'), 'Direta', 'MNP234', private.today() + 30) $$,
  '42501', null, 'classes are created only through create_classroom');
select throws_ok(
  $$ update public.classrooms set teacher_id = tests.id('b1')
     where id = tests.id('ca') $$,
  '42501', null, 'a teacher cannot hand a class to another teacher');
select throws_ok(
  $$ update public.students set classroom_id = tests.id('cb')
     where id = tests.id('d1') $$,
  '42501', null, 'a teacher cannot move a student to another class');
select throws_ok(
  $$ update public.students set nickname = 'Outra'
     where id = tests.id('d1') $$,
  '42501', null, 'a teacher cannot rename a student');
select throws_ok(
  $$ delete from public.lesson_progress where student_id = tests.id('d1') $$,
  '42501', null, 'a teacher cannot delete progress');
reset role;

-- Student Ana (session 1, class ca).
select tests.authenticate_as(tests.id('1'));
select throws_ok(
  $$ insert into public.students (classroom_id, nickname, user_id)
     values (tests.id('cb'), 'Intrusa', tests.id('1')) $$,
  '42501', null, 'students enter only through join_classroom');
select throws_ok(
  $$ update public.students set nickname = 'Outra'
     where id = tests.id('d1') $$,
  '42501', null, 'a student cannot change their nickname');
select throws_ok(
  $$ update public.students set relink_until = now() + interval '1 day'
     where id = tests.id('d1') $$,
  '42501', null, 'a student cannot open their own device change window');
-- Students may update the key columns, because the app's upsert sets
-- them (20261225120000_lesson_progress_upsert.sql), but the merge trigger
-- keeps the stored keys: the row stays where it was.
update public.lesson_progress set student_id = tests.id('d2')
where student_id = tests.id('d1');
select is(
  (select count(*)::int from public.lesson_progress
   where student_id = tests.id('d1') and lesson_id = 'abaco'),
  1, 'a student cannot give their progress to a classmate');
update public.lesson_progress set lesson_id = 'babbage'
where student_id = tests.id('d1');
select is(
  (select count(*)::int from public.lesson_progress
   where student_id = tests.id('d1') and lesson_id = 'abaco'),
  1, 'a student cannot move progress to another lesson');
select throws_ok(
  $$ delete from public.lesson_progress where student_id = tests.id('d1') $$,
  '42501', null, 'a student cannot delete progress (it only moves forward)');
select throws_ok(
  $$ select * from private.join_attempts $$,
  '42501', null, 'wrong-code attempts are not readable through the API');
select throws_ok(
  $$ select private.new_class_code() $$,
  '42501', null, 'class codes are made only inside create_classroom');
select throws_ok(
  $$ select private.delete_student_session() $$,
  '42501', null, 'the session-deleting trigger function is not callable');
reset role;

-- No session at all.
select tests.as_anon();
select throws_ok(
  $$ select public.allow_device_change(tests.id('d1')) $$,
  '42501', null, 'no session: cannot open a device change window');
select throws_ok(
  $$ select * from public.classroom_expiry_warnings $$,
  '42501', null, 'no session: cannot read expiry warnings');
reset role;

-- The progress row keeps its shape whoever writes it.
select throws_ok(
  $$ insert into public.lesson_progress
       (student_id, module_id, lesson_id, best_correct, best_total,
        max_correct)
     values (tests.id('d1'), 'historia-da-internet', 'web', 6, 5, 6) $$,
  '23514', null, 'a best score cannot have more right answers than questions');
select throws_ok(
  $$ insert into public.lesson_progress
       (student_id, module_id, lesson_id, best_correct, best_total,
        max_correct)
     values (tests.id('d1'), 'historia-da-internet', 'arpanet', 4, 5, 3) $$,
  '23514', null, 'the most right answers is never below the best score');
select throws_ok(
  $$ insert into public.lesson_progress (student_id, module_id, lesson_id)
     values (tests.id('d1'), 'Historia da Internet', 'brasil') $$,
  '23514', null, 'module ids follow the content id format');

select * from finish();
rollback;
