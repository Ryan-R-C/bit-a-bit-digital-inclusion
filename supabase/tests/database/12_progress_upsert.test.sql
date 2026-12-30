-- The app syncs progress with a PostgREST upsert. PostgREST turns it into
-- INSERT ... ON CONFLICT ... DO UPDATE SET over every column of the
-- payload, the key columns included, so a student needs UPDATE on those
-- too (RN-34). The merge trigger keeps the stored keys, so no row can be
-- moved to another lesson or student.
begin;
select plan(8);
select tests.seed();

-- The statement PostgREST sends for one row (Prefer:
-- resolution=merge-duplicates, on_conflict=student_id,module_id,lesson_id).
create function tests.postgrest_upsert(
  student uuid, lesson text, done boolean, correct int, total int,
  most int, narrated boolean
) returns void
language sql
as $$
  insert into public.lesson_progress
    (student_id, module_id, lesson_id, completed, best_correct, best_total,
     max_correct, narration_completed)
  values (student, 'historia-da-computacao', lesson, done, correct, total,
    most, narrated)
  on conflict (student_id, module_id, lesson_id) do update set
    student_id = excluded.student_id,
    module_id = excluded.module_id,
    lesson_id = excluded.lesson_id,
    completed = excluded.completed,
    best_correct = excluded.best_correct,
    best_total = excluded.best_total,
    max_correct = excluded.max_correct,
    narration_completed = excluded.narration_completed
$$;

select tests.authenticate_as(tests.id('1'));

select lives_ok(
  $$ select tests.postgrest_upsert(tests.id('d1'), 'eniac', true, 3, 4, 3,
       false) $$,
  'a student upserts a new lesson the way PostgREST does');
select lives_ok(
  $$ select tests.postgrest_upsert(tests.id('d1'), 'abaco', false, 2, 5, 2,
       true) $$,
  'a student upserts a lesson they already have');
select is(
  (select concat_ws('|', completed::text, best_correct || '/' || best_total,
     max_correct, narration_completed::text)
   from public.lesson_progress
   where student_id = tests.id('d1') and lesson_id = 'abaco'),
  'true|4/5|4|true',
  'the upsert keeps the greatest progress (RN-35)');

-- Updating the keys directly changes nothing: the row stays where it was.
update public.lesson_progress set lesson_id = 'babbage'
where student_id = tests.id('d1') and lesson_id = 'eniac';
select is(
  (select count(*)::int from public.lesson_progress
   where student_id = tests.id('d1') and lesson_id = 'eniac'),
  1, 'a row cannot be moved to another lesson');
update public.lesson_progress set module_id = 'seguranca-e-golpes'
where student_id = tests.id('d1') and lesson_id = 'eniac';
select is(
  (select module_id from public.lesson_progress
   where student_id = tests.id('d1') and lesson_id = 'eniac'),
  'historia-da-computacao', 'a row cannot be moved to another module');
update public.lesson_progress set student_id = tests.id('d2')
where student_id = tests.id('d1') and lesson_id = 'eniac';
reset role;
select is(
  (select count(*)::int from public.lesson_progress
   where student_id = tests.id('d2') and lesson_id = 'eniac'),
  0, 'a row cannot be given to a classmate');

-- Row level security still decides whose rows these are.
select tests.authenticate_as(tests.id('1'));
select throws_ok(
  $$ select tests.postgrest_upsert(tests.id('d2'), 'eniac', true, 4, 4, 4,
       true) $$,
  '42501', null, 'a student cannot upsert a classmate''s new lesson');
reset role;
select is(
  (select concat_ws('|', completed::text, best_correct || '/' || best_total)
   from public.lesson_progress
   where student_id = tests.id('d2') and lesson_id = 'abaco'),
  'false|2/5', 'the classmate''s row is untouched');

select * from finish();
rollback;
