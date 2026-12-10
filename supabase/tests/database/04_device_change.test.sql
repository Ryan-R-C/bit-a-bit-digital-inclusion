-- Device change (RN-04, RN-51): the teacher opens a 15-minute window, and the next
-- entry with that nickname takes the student over.
begin;
select plan(13);
select tests.seed();

select tests.new_session('9');
select tests.authenticate_as(tests.id('9'));
select is(public.join_classroom('AAA234', 'ana') ->> 'status',
  'nickname_taken', 'without the teacher, a taken nickname is refused');
reset role;

select tests.authenticate_as(tests.id('b1'));
select throws_ok($$ select public.allow_device_change(tests.id('d1')) $$,
  '42501', null, 'another teacher cannot open the window');
reset role;
select tests.authenticate_as(tests.id('2'));
select throws_ok($$ select public.allow_device_change(tests.id('d1')) $$,
  '42501', null, 'a student cannot open the window');
reset role;

select tests.authenticate_as(tests.id('a1'));
select is(public.allow_device_change(tests.id('d1')),
  now() + interval '15 minutes', 'the teacher opens a 15-minute window');
reset role;

select tests.authenticate_as(tests.id('9'));
select is(public.join_classroom('AAA234', 'ana') ->> 'status', 'relinked',
  'the new session takes the student over');
select results_eq($$ select student_id from public.lesson_progress $$,
  $$ values (tests.id('d1')) $$, 'the new session sees the student progress');
select results_eq($$ select nickname from public.students $$,
  $$ values ('Ana') $$, 'the nickname is kept as it was');
reset role;

select is(
  (select relink_until from public.students where id = tests.id('d1')),
  null, 'the window closes once used');
select is_empty($$ select 1 from auth.users where id = tests.id('1') $$,
  'the old anonymous session is deleted (RN-42)');

-- A second new session cannot use the same window again.
select tests.new_session('10');
select tests.authenticate_as(tests.id('10'));
select is(public.join_classroom('AAA234', 'Ana') ->> 'status',
  'nickname_taken', 'the window works once');
reset role;

-- An expired window does not work.
select tests.authenticate_as(tests.id('a1'));
select public.allow_device_change(tests.id('d2'));
reset role;
update public.students set relink_until = now() - interval '1 minute'
where id = tests.id('d2');
select tests.authenticate_as(tests.id('10'));
select is(public.join_classroom('AAA234', 'Bia') ->> 'status',
  'nickname_taken', 'after 15 minutes the window is closed');
reset role;

select is(
  (select user_id from public.students where id = tests.id('d2')),
  tests.id('2'), 'the student keeps the old session');

-- The window does not open for an expired class: the code no longer works.
update public.classrooms set created_on = private.today() - 100,
  ends_on = private.today() where id = tests.id('ca');
update public.students set relink_until = now() + interval '5 minutes'
where id = tests.id('d2');
select tests.authenticate_as(tests.id('10'));
select is(public.join_classroom('AAA234', 'Bia') ->> 'status',
  'invalid_code', 'an expired class takes no one, not even with the window');
reset role;

select * from finish();
rollback;
