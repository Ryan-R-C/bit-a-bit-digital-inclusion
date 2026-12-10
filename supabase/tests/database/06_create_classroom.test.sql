-- The teacher creates a class and gets its code (RN-37); only invited
-- teachers can.
begin;
select plan(9);
select tests.seed();

select tests.authenticate_as(tests.id('a1'));
create temporary table created on commit drop as
  select * from public.create_classroom(
    '2º B', private.today() + 100, '{historia-da-computacao,seguranca-e-golpes}');
select matches((select code from created), '^[23456789ABCDEFGHJKMNPQRSTUVWXYZ]{6}$',
  'the code has 6 characters without look-alikes');
select is((select teacher_id from created), tests.id('a1'),
  'the class belongs to the teacher');
select is((select created_on from created), private.today(),
  'created today');
select is(
  (select count(distinct code)::int from generate_series(1, 200) as n,
     lateral public.create_classroom('T' || n, private.today() + 30, '{}')),
  200, 'codes are unique');
select throws_ok(
  $$ select public.create_classroom('X', private.today() + 30,
       '{"Not An Id"}') $$,
  '23514', null, 'module ids follow the content id format');
select throws_ok(
  $$ select public.create_classroom('X', private.today(), '{}') $$,
  '23514', null, 'the end must be after today');
select throws_ok(
  $$ select public.create_classroom('', private.today() + 30, '{}') $$,
  '23514', null, 'the class needs a name');
reset role;

-- Someone signed in with email but not invited as a teacher.
insert into auth.users (id, email) values (tests.id('a2'), 'x@exemplo.test');
select tests.authenticate_as(tests.id('a2'));
select throws_ok(
  $$ select public.create_classroom('X', private.today() + 30, '{}') $$,
  '42501', null, 'only invited teachers create classes');
reset role;
select tests.authenticate_as(tests.id('1'));
select throws_ok(
  $$ select public.create_classroom('X', private.today() + 30, '{}') $$,
  '42501', null, 'students cannot create classes');
reset role;

select * from finish();
rollback;
