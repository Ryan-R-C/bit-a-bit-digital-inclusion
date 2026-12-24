-- Lesson progress never goes back on the server (RN-35): every update is
-- merged with the stored row, as LessonProgress.merge and
-- LessonScore.isBetterThan in packages/domain, whoever writes it.
begin;
select plan(24);
select tests.seed();

-- A lesson row as text: completed|best|max|narration.
create function tests.progress(student uuid, lesson text) returns text
language sql
as $$
  select concat_ws('|', completed::text,
    coalesce(best_correct || '/' || best_total, 'none'),
    max_correct, narration_completed::text)
  from public.lesson_progress
  where student_id = student and lesson_id = lesson
$$;

-- The app's upsert of one lesson row.
create function tests.send(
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
    completed = excluded.completed,
    best_correct = excluded.best_correct,
    best_total = excluded.best_total,
    max_correct = excluded.max_correct,
    narration_completed = excluded.narration_completed
$$;

-- Ana (session 1) starts with abaco: completed, 4/5, max 4, no narration.
select tests.authenticate_as(tests.id('1'));

update public.lesson_progress set completed = false
where student_id = tests.id('d1') and lesson_id = 'abaco';
select is(tests.progress(tests.id('d1'), 'abaco'), 'true|4/5|4|false',
  'a completed lesson stays completed');

update public.lesson_progress set best_correct = 2, best_total = 5
where student_id = tests.id('d1') and lesson_id = 'abaco';
select is(tests.progress(tests.id('d1'), 'abaco'), 'true|4/5|4|false',
  'a worse score does not replace a better one');

update public.lesson_progress set best_correct = null, best_total = null
where student_id = tests.id('d1') and lesson_id = 'abaco';
select is(tests.progress(tests.id('d1'), 'abaco'), 'true|4/5|4|false',
  'an update without a score keeps the stored one');

update public.lesson_progress set max_correct = 0
where student_id = tests.id('d1') and lesson_id = 'abaco';
select is(tests.progress(tests.id('d1'), 'abaco'), 'true|4/5|4|false',
  'the most right answers never drops');

select throws_ok(
  $$ update public.lesson_progress set best_total = null
     where student_id = tests.id('d1') and lesson_id = 'abaco' $$,
  '23514', null, 'half a score is still refused, not silently dropped');
select throws_ok(
  $$ update public.lesson_progress set best_correct = 0, best_total = 0
     where student_id = tests.id('d1') and lesson_id = 'abaco' $$,
  '23514', null, 'a score without questions is still refused');

update public.lesson_progress set best_correct = 3, best_total = 3,
  max_correct = 3
where student_id = tests.id('d1') and lesson_id = 'abaco';
select is(tests.progress(tests.id('d1'), 'abaco'), 'true|3/3|4|false',
  'a better ratio wins with fewer questions; max_correct stays');

update public.lesson_progress set best_correct = 5, best_total = 5
where student_id = tests.id('d1') and lesson_id = 'abaco';
select is(tests.progress(tests.id('d1'), 'abaco'), 'true|5/5|5|false',
  'a better score wins and raises max_correct');

-- Equal ratios: more right answers wins, in either order.
select tests.send(tests.id('d1'), 'babbage', true, 2, 2, 2, false);
select tests.send(tests.id('d1'), 'babbage', true, 4, 4, 4, false);
select is(tests.progress(tests.id('d1'), 'babbage'), 'true|4/4|4|false',
  'equal ratio: more right answers wins');
select tests.send(tests.id('d1'), 'babbage', true, 2, 2, 2, false);
select is(tests.progress(tests.id('d1'), 'babbage'), 'true|4/4|4|false',
  'equal ratio: fewer right answers does not');

-- A worse ratio with more right answers: the score stays, but the right
-- answers count for points (maxCorrectCount in LessonProgress, RN-28).
update public.lesson_progress set best_correct = 6, best_total = 10
where student_id = tests.id('d1') and lesson_id = 'babbage';
select is(tests.progress(tests.id('d1'), 'babbage'), 'true|4/4|6|false',
  'a discarded score still raises max_correct');

update public.lesson_progress set narration_completed = true
where student_id = tests.id('d1') and lesson_id = 'abaco';
update public.lesson_progress set narration_completed = false
where student_id = tests.id('d1') and lesson_id = 'abaco';
select is(tests.progress(tests.id('d1'), 'abaco'), 'true|5/5|5|true',
  'a listened narration stays listened');

-- The upsert path the app uses.
select tests.send(tests.id('d1'), 'abaco', false, 1, 5, 1, false);
select is(tests.progress(tests.id('d1'), 'abaco'), 'true|5/5|5|true',
  'upsert: older data does not take anything back');

select tests.send(tests.id('d1'), 'eniac', false, null, null, 0, true);
select is(tests.progress(tests.id('d1'), 'eniac'), 'false|none|0|true',
  'upsert: a new lesson is inserted as sent');
select tests.send(tests.id('d1'), 'eniac', true, 3, 4, 3, false);
select is(tests.progress(tests.id('d1'), 'eniac'), 'true|3/4|3|true',
  'upsert: the greatest of each field, and a first score is kept');
select tests.send(tests.id('d1'), 'eniac', true, 3, 4, 3, false);
select is(tests.progress(tests.id('d1'), 'eniac'), 'true|3/4|3|true',
  'upsert: sending the same row twice leaves it unchanged');
reset role;

-- updated_at is the time of the last real change. now() is fixed inside a
-- transaction, so start from an old date.
insert into public.lesson_progress
  (student_id, module_id, lesson_id, completed, updated_at)
values (tests.id('d1'), 'historia-da-computacao', 'pascalina', true,
  '2000-01-01Z');
select tests.authenticate_as(tests.id('1'));
select tests.send(tests.id('d1'), 'pascalina', false, null, null, 0, false);
select is(
  (select updated_at from public.lesson_progress
   where student_id = tests.id('d1') and lesson_id = 'pascalina'),
  '2000-01-01Z'::timestamptz,
  'a resend that changes nothing keeps updated_at');
update public.lesson_progress set updated_at = '1990-01-01Z'
where student_id = tests.id('d1') and lesson_id = 'pascalina';
select is(
  (select updated_at from public.lesson_progress
   where student_id = tests.id('d1') and lesson_id = 'pascalina'),
  '2000-01-01Z'::timestamptz,
  'updated_at cannot be written back');
select tests.send(tests.id('d1'), 'pascalina', false, null, null, 0, true);
select is(
  (select updated_at from public.lesson_progress
   where student_id = tests.id('d1') and lesson_id = 'pascalina'),
  now(), 'a real change sets updated_at');

-- Row level security still holds (Bia is d2, a classmate).
select is(
  tests.rows_changed(
    $$ update public.lesson_progress set completed = true
       where student_id = tests.id('d2') $$),
  0, 'a student cannot update a classmate''s row');
select throws_ok(
  $$ select tests.send(tests.id('d2'), 'abaco', true, 5, 5, 5, true) $$,
  '42501', null, 'a student cannot upsert a classmate''s row');
select throws_ok(
  $$ select private.keep_greatest_progress() $$,
  '42501', null, 'the merge trigger function is not callable');
reset role;
select is(tests.progress(tests.id('d2'), 'abaco'), 'false|2/5|2|false',
  'the classmate''s row is untouched');

-- The service role skips row level security, not the merge.
grant usage on schema tests to service_role;
set local role service_role;
update public.lesson_progress
set completed = false, best_correct = null, best_total = null, max_correct = 0
where student_id = tests.id('d3') and lesson_id = 'abaco';
select is(
  (select concat_ws('|', completed, best_correct, best_total, max_correct)
   from public.lesson_progress
   where student_id = tests.id('d3') and lesson_id = 'abaco'),
  't|5|5|5', 'the service role cannot take progress back either');
reset role;
select * from finish();
rollback;
