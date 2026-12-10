-- Student entry: anonymous session + class code + nickname (RN-01, RN-02,
-- RN-50), the code valid only while the class is active, and a limit of
-- wrong codes per session.
begin;
select plan(19);
select tests.seed();

-- An expired class: today is its end date (RN-41).
insert into public.classrooms (id, teacher_id, name, code, created_on, ends_on)
values (tests.id('ce'), tests.id('a1'), 'Velha', 'EEE234',
        private.today() - 200, private.today());

select tests.new_session('4');
select tests.authenticate_as(tests.id('4'));
select is(public.join_classroom('aaa-234', 'Duda') ->> 'status', 'joined',
  'joins with the code in any case and with the hyphen');
select is(public.join_classroom('AAA234', 'Duda') ->> 'status',
  'already_joined', 'a session joins only one class');
select is(public.join_classroom('BBB234', 'Duda') ->> 'status',
  'already_joined', 'a session cannot join a second class');
select results_eq($$ select name from public.classrooms $$,
  $$ values ('1º A') $$, 'the student sees only their own class');
select results_eq($$ select nickname from public.students $$,
  $$ values ('Duda') $$, 'the student sees only their own row (RN-03)');
reset role;

select is(
  (select classroom_id from public.students where user_id = tests.id('4')),
  tests.id('ca'), 'the new student is in the class of the code');

select tests.new_session('5');
select tests.authenticate_as(tests.id('5'));
select is(public.join_classroom('AAA234', 'ANA') ->> 'status',
  'nickname_taken', 'nickname is unique in the class ignoring case (RN-50)');
select is(public.join_classroom('BBB234', 'Ana') ->> 'status', 'joined',
  'the same nickname is fine in another class');
reset role;

select tests.new_session('6');
select tests.authenticate_as(tests.id('6'));
select is(public.join_classroom('AAA234', 'Ângela') ->> 'status', 'joined',
  'accented nickname');
reset role;
select tests.new_session('7');
select tests.authenticate_as(tests.id('7'));
select is(public.join_classroom('AAA234', 'âNGELA') ->> 'status',
  'nickname_taken', 'case is ignored for accented letters too');
select is(public.join_classroom('AAA234', 'A') ->> 'status',
  'invalid_nickname', 'nickname too short');
select is(public.join_classroom('AAA234', ' Ana2') ->> 'status',
  'invalid_nickname', 'space at the ends');
select is(public.join_classroom('AAA234', 'ana@mail.com') ->> 'status',
  'invalid_nickname', 'only letters, digits and spaces');
select is(public.join_classroom('ZZZ999', 'Eva') ->> 'status',
  'invalid_code', 'unknown code');
select is(public.join_classroom('EEE234', 'Eva') ->> 'status',
  'invalid_code', 'the code of an expired class no longer works');
reset role;

-- Ten wrong codes in an hour block the session, even for a right code.
select tests.new_session('8');
select tests.authenticate_as(tests.id('8'));
select is(
  (select count(*)::int from generate_series(1, 10) as attempt
   where public.join_classroom('ZZZ99' || (attempt % 8 + 2), 'Eva')
           ->> 'status' = 'invalid_code'),
  10, 'ten wrong codes are refused');
select is(public.join_classroom('AAA234', 'Eva') ->> 'status',
  'too_many_attempts', 'the eleventh try is blocked');
reset role;

-- Old attempts do not count.
update private.join_attempts set attempted_at = now() - interval '61 minutes'
where user_id = tests.id('8');
select tests.authenticate_as(tests.id('8'));
select is(public.join_classroom('AAA234', 'Eva') ->> 'status', 'joined',
  'after an hour the session may try again');
reset role;

-- A teacher (not an anonymous session) cannot enter as a student.
select tests.authenticate_as(tests.id('a1'));
select is(public.join_classroom('AAA234', 'Prof') ->> 'status',
  'not_anonymous', 'only anonymous sessions enter as students');
reset role;

select * from finish();
rollback;
