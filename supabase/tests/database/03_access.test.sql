-- Done criterion: a student never reads another student's data nor another
-- class; a teacher sees only their own classes (RN-03, RN-38, RN-39).
begin;
select plan(22);
select tests.seed();

-- Student Ana (session 1, class ca).
select tests.authenticate_as(tests.id('1'));
select results_eq($$ select nickname from public.students $$,
  $$ values ('Ana') $$, 'student reads only their own student row');
select results_eq($$ select student_id from public.lesson_progress $$,
  $$ values (tests.id('d1')) $$, 'student reads only their own progress');
select results_eq($$ select id from public.classrooms $$,
  $$ values (tests.id('ca')) $$, 'student reads only their own class');
select is_empty(
  $$ select 1 from public.lesson_progress where student_id = tests.id('d2') $$,
  'student cannot read a classmate''s progress');
select is_empty(
  $$ select 1 from public.lesson_progress where student_id = tests.id('d3') $$,
  'student cannot read progress from another class');
select is_empty($$ select 1 from public.teachers $$,
  'student cannot read teachers');
select throws_ok(
  $$ insert into public.lesson_progress (student_id, module_id, lesson_id)
     values (tests.id('d2'), 'historia-da-computacao', 'babbage') $$,
  '42501', null, 'student cannot write a classmate''s progress');
select is(
  tests.rows_changed(
    $$ update public.lesson_progress set completed = true where student_id = tests.id('d2') $$),
  0, 'student cannot change a classmate''s progress');
select lives_ok(
  $$ insert into public.lesson_progress
       (student_id, module_id, lesson_id, completed, best_correct, best_total,
        max_correct)
     values (tests.id('d1'), 'historia-da-computacao', 'babbage', true, 3, 4,
             3) $$,
  'student writes their own progress');
select is(
  tests.rows_changed(
    $$ update public.classrooms set name = 'Hack' $$),
  0, 'student cannot change the class');
select is(
  tests.rows_changed($$ delete from public.students $$),
  0, 'student cannot delete students');
select throws_ok(
  $$ select public.create_classroom('Minha', private.today() + 30, '{}') $$,
  '42501', null, 'student cannot create a class');
reset role;

-- Teacher A.
select tests.authenticate_as(tests.id('a1'));
select results_eq($$ select id from public.classrooms $$,
  $$ values (tests.id('ca')) $$, 'teacher sees only their own classes');
select results_eq($$ select nickname from public.students order by nickname $$,
  $$ values ('Ana'), ('Bia') $$,
  'teacher sees the nicknames of their own students (RN-39)');
select results_eq(
  $$ select distinct student_id from public.lesson_progress order by student_id $$,
  $$ values (tests.id('d1')), (tests.id('d2')) $$,
  'teacher sees the progress of their own students only');
select results_eq($$ select id from public.teachers $$,
  $$ values (tests.id('a1')) $$, 'teacher reads only their own teacher row');
select throws_ok(
  $$ insert into public.lesson_progress (student_id, module_id, lesson_id)
     values (tests.id('d1'), 'historia-da-computacao', 'babbage') $$,
  '42501', null, 'teacher cannot write student progress');
select throws_ok(
  $$ update public.classrooms set code = 'CCC234' $$,
  '42501', null, 'nobody changes a class code');
select lives_ok(
  $$ update public.classrooms set name = '1º A manhã' $$,
  'teacher renames their class');
reset role;

-- Teacher B cannot touch class A.
select tests.authenticate_as(tests.id('b1'));
select is(
  tests.rows_changed(
    $$ update public.classrooms set name = 'Hack' where id = tests.id('ca') $$),
  0, 'teacher cannot change another teacher''s class');
select is(
  tests.rows_changed(
    $$ delete from public.students where classroom_id = tests.id('ca') $$),
  0, 'teacher cannot delete another teacher''s students');
select is_empty(
  $$ select 1 from public.lesson_progress where student_id = tests.id('d1') $$,
  'teacher cannot read another class''s progress');
reset role;

select * from finish();
rollback;
