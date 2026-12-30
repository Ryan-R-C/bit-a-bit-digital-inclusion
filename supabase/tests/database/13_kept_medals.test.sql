-- Kept medals (RN-30): a student adds and reads only their own, nobody
-- changes or deletes them through the API, and they go away only with the
-- student or the class (RN-42), so a change of phone keeps them (RN-51).
begin;
select plan(24);
select tests.seed();

select ok(
  (select relrowsecurity from pg_class
   where oid = 'public.kept_medals'::regclass),
  'kept medals have row level security');

-- The statement PostgREST sends for an upsert with ignoreDuplicates
-- (Prefer: resolution=ignore-duplicates,
-- on_conflict=student_id,kind,module_id).
create function tests.keep_medal(student uuid, medal text, module text)
returns void
language sql
as $$
  insert into public.kept_medals (student_id, kind, module_id)
  values (student, medal, module)
  on conflict (student_id, kind, module_id) do nothing
$$;

-- A classmate's medal and one from another class, for Ana not to see.
insert into public.kept_medals (student_id, kind, module_id) values
  (tests.id('d2'), 'module_completed', 'historia-da-computacao'),
  (tests.id('d3'), 'perfect_lesson', '');

-- Student Ana (session 1, class ca).
select tests.authenticate_as(tests.id('1'));
select lives_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'module_completed',
       'historia-da-computacao') $$,
  'a student keeps the medal of a completed module');
select lives_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'perfect_lesson', '') $$,
  'a student keeps the medal of 100% in a lesson');
select lives_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'full_narration', '') $$,
  'a student keeps the narration medal');
select lives_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'perfect_lesson', '') $$,
  'sending a medal again is not an error');
select results_eq(
  $$ select student_id, kind, module_id from public.kept_medals
     order by kind $$,
  $$ values
       (tests.id('d1'), 'full_narration', ''),
       (tests.id('d1'), 'module_completed', 'historia-da-computacao'),
       (tests.id('d1'), 'perfect_lesson', '') $$,
  'a student reads their own medals, once each, and nobody else''s');

select throws_ok(
  $$ select tests.keep_medal(tests.id('d2'), 'perfect_lesson', '') $$,
  '42501', null, 'a student cannot add a classmate''s medal');
select throws_ok(
  $$ select tests.keep_medal(tests.id('d3'), 'full_narration', '') $$,
  '42501', null, 'a student cannot add a medal in another class');
select throws_ok(
  $$ update public.kept_medals set kind = 'full_narration'
     where student_id = tests.id('d1') $$,
  '42501', null, 'a student cannot change a medal');
select throws_ok(
  $$ delete from public.kept_medals where student_id = tests.id('d1') $$,
  '42501', null, 'a student cannot delete a medal');
reset role;

-- A teacher has no use for them yet, so there is no policy for teachers.
select tests.authenticate_as(tests.id('a1'));
select throws_ok(
  $$ delete from public.kept_medals where student_id = tests.id('d1') $$,
  '42501', null, 'a teacher cannot delete a medal');
select is_empty(
  $$ select * from public.kept_medals $$,
  'medals are read only by their own student');
reset role;

select tests.as_anon();
select throws_ok(
  $$ select * from public.kept_medals $$,
  '42501', null, 'no session: cannot read medals');
select throws_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'perfect_lesson', '') $$,
  '42501', null, 'no session: cannot add medals');
reset role;

-- The row keeps the shape of Medal in packages/domain, whoever writes it.
select throws_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'first_place', '') $$,
  '23514', null, 'there are only the three kinds of medal');
select throws_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'module_completed', '') $$,
  '23514', null, 'the module medal needs its module');
select throws_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'module_completed',
       'Historia da Internet') $$,
  '23514', null, 'module ids follow the content id format');
select throws_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'perfect_lesson',
       'historia-da-computacao') $$,
  '23514', null, 'the 100% medal is not tied to a module');
select throws_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'full_narration',
       'historia-da-computacao') $$,
  '23514', null, 'the narration medal is not tied to a module');
select throws_ok(
  $$ select tests.keep_medal(tests.id('d1'), 'module_completed', null) $$,
  '23502', null, 'the module id is never null');

-- Removal and class deletion take the medals with them (RN-42).
select tests.authenticate_as(tests.id('a1'));
delete from public.students where id = tests.id('d1');
reset role;
select is(
  (select count(*)::int from public.kept_medals
   where student_id = tests.id('d1')),
  0, 'removing a student removes their medals');
select is(
  (select count(*)::int from public.kept_medals
   where student_id = tests.id('d2')),
  1, 'the classmate keeps theirs');
select tests.authenticate_as(tests.id('a1'));
delete from public.classrooms where id = tests.id('ca');
reset role;
select is(
  (select count(*)::int from public.kept_medals
   where student_id = tests.id('d2')),
  0, 'deleting a class removes its students'' medals');
select is(
  (select count(*)::int from public.kept_medals
   where student_id = tests.id('d3')),
  1, 'another class keeps its medals');

select * from finish();
rollback;
