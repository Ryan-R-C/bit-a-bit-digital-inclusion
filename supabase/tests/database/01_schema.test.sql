-- Row level security is on everywhere and a request without a session
-- reaches nothing (RN-38).
begin;
select plan(10);
select tests.seed();

select ok(
  (select bool_and(relrowsecurity) from pg_class
   where oid in ('public.teachers'::regclass, 'public.classrooms'::regclass,
                 'public.students'::regclass,
                 'public.lesson_progress'::regclass)),
  'every table has row level security'
);
select is_empty(
  $$ select 1 from information_schema.columns
     where table_schema = 'public'
       and column_name in ('email', 'phone', 'birth_date', 'photo_url',
                           'full_name') $$,
  'no personal data column in public; the teacher email stays in auth (RN-01)'
);

select tests.as_anon();
select throws_ok($$ select * from public.classrooms $$, '42501', null,
  'no session: cannot read classes');
select throws_ok($$ select * from public.students $$, '42501', null,
  'no session: cannot read students');
select throws_ok($$ select * from public.lesson_progress $$, '42501', null,
  'no session: cannot read progress');
select throws_ok($$ select * from public.teachers $$, '42501', null,
  'no session: cannot read teachers');
select throws_ok($$ select public.join_classroom('AAA234', 'Zeca') $$,
  '42501', null, 'no session: cannot join a class');
select throws_ok(
  $$ select public.create_classroom('X', private.today() + 10, '{}') $$,
  '42501', null, 'no session: cannot create a class');
reset role;

select tests.authenticate_as(tests.id('1'));
select throws_ok($$ select private.delete_expired_data() $$, '42501', null,
  'a signed-in user cannot run the expiry job');
reset role;

select tests.authenticate_as(null);
select throws_ok($$ select public.join_classroom('AAA234', 'Zeca') $$,
  '28000', null, 'authenticated role without a user cannot join');
reset role;

select * from finish();
rollback;
