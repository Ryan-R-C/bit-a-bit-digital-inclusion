-- A class's module list holds only content ids (RN-37): no NULL entries,
-- whether the class is created or edited.
begin;
select plan(8);
select tests.seed();

select tests.authenticate_as(tests.id('a1'));
select throws_ok(
  $$ select public.create_classroom('X', private.today() + 30,
       array[null]::text[]) $$,
  '23514', null, 'a module list with only NULL is refused');
select throws_ok(
  $$ select public.create_classroom('X', private.today() + 30,
       array['historia-da-internet', null]) $$,
  '23514', null, 'a NULL next to a real module id is refused');
select throws_ok(
  $$ update public.classrooms set module_ids = '{NULL}'
     where id = tests.id('ca') $$,
  '23514', null, 'the teacher cannot edit a NULL into the list');
select lives_ok(
  $$ select public.create_classroom('X', private.today() + 30, '{}') $$,
  'an empty module list is fine');
select lives_ok(
  $$ select public.create_classroom('X', private.today() + 30,
       '{historia-da-internet,seguranca-e-golpes}') $$,
  'real module ids are fine');
reset role;

select ok(private.are_valid_module_ids('{}'), 'empty list is valid');
select ok(not private.are_valid_module_ids(null), 'no list is not valid');
select ok(
  not private.are_valid_module_ids(
    array(select 'modulo-' || n from generate_series(1, 21) n)),
  'at most 20 modules');

select * from finish();
rollback;
