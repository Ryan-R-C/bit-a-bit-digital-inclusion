-- A lesson's best score is both numbers or neither (LessonScore in
-- packages/domain; RN-24), whoever writes the row.
begin;
select plan(8);
select tests.seed();

select throws_ok(
  $$ insert into public.lesson_progress
       (student_id, module_id, lesson_id, best_correct, max_correct)
     values (tests.id('d1'), 'historia-da-internet', 'web', 3, 3) $$,
  '23514', null, 'right answers without the number of questions are refused');
select throws_ok(
  $$ insert into public.lesson_progress
       (student_id, module_id, lesson_id, best_total)
     values (tests.id('d1'), 'historia-da-internet', 'arpanet', 5) $$,
  '23514', null, 'the number of questions without right answers is refused');
select throws_ok(
  $$ insert into public.lesson_progress
       (student_id, module_id, lesson_id, best_correct, best_total)
     values (tests.id('d1'), 'historia-da-internet', 'brasil', 0, 0) $$,
  '23514', null, 'a score needs at least one question');
select lives_ok(
  $$ insert into public.lesson_progress (student_id, module_id, lesson_id)
     values (tests.id('d1'), 'historia-da-internet', 'protocolos') $$,
  'a lesson with no finished attempt has no score');
select lives_ok(
  $$ insert into public.lesson_progress
       (student_id, module_id, lesson_id, best_correct, best_total)
     values (tests.id('d1'), 'historia-da-internet', 'roteadores', 0, 4) $$,
  'zero right answers is a score');

-- The same through the API, as the student.
select tests.authenticate_as(tests.id('1'));
select throws_ok(
  $$ update public.lesson_progress set best_total = null
     where student_id = tests.id('d1') and lesson_id = 'abaco' $$,
  '23514', null, 'a student cannot drop half of their score');
select throws_ok(
  $$ insert into public.lesson_progress
       (student_id, module_id, lesson_id, best_correct, max_correct)
     values (tests.id('d1'), 'historia-da-internet', 'navegadores', 2, 2) $$,
  '23514', null, 'a student cannot write half a score');
select lives_ok(
  $$ update public.lesson_progress set best_correct = 5, best_total = 5,
       max_correct = 5
     where student_id = tests.id('d1') and lesson_id = 'abaco' $$,
  'a student records a better whole score');
reset role;

select * from finish();
rollback;
