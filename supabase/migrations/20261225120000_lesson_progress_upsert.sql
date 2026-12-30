-- The app syncs progress with a PostgREST upsert (RN-34). PostgREST sends
-- it as INSERT ... ON CONFLICT ... DO UPDATE SET over every column of the
-- payload, the key columns included, and PostgreSQL asks for UPDATE on
-- each column in that SET even when the row is new. The first migration
-- granted UPDATE on the other columns only, so every sync failed with
-- "permission denied".
--
-- With the grant, a student could try to move one of their rows to
-- another lesson or module (row level security already stops moving it
-- to another student). The merge trigger now keeps the stored keys, so an
-- update can only change progress, never where it belongs.
-- Tests: supabase/tests/database/12_progress_upsert.test.sql.

grant update (student_id, module_id, lesson_id)
  on public.lesson_progress to authenticated;

create or replace function private.keep_greatest_progress() returns trigger
language plpgsql security invoker
set search_path = ''
as $$
declare
  -- Right answers of the incoming attempt, even if its score is not kept:
  -- they still count for points (maxCorrectCount in LessonProgress).
  sent_correct integer := new.best_correct;
begin
  -- A row stays where it is: same student, module and lesson.
  new.student_id := old.student_id;
  new.module_id := old.module_id;
  new.lesson_id := old.lesson_id;

  new.completed := old.completed or new.completed;
  new.narration_completed :=
    old.narration_completed or new.narration_completed;

  -- The stored score stays unless the new one is better: higher ratio,
  -- or the same ratio with more right answers (RN-24). Half a score or an
  -- impossible one is left in place for the check constraint to refuse.
  if (new.best_correct is null and new.best_total is null)
    or (
      old.best_total is not null
      and new.best_total > 0
      and new.best_correct between 0 and new.best_total
      and (
        new.best_correct::bigint * old.best_total,
        new.best_correct
      ) <= (
        old.best_correct::bigint * new.best_total,
        old.best_correct
      )
    )
  then
    new.best_correct := old.best_correct;
    new.best_total := old.best_total;
  end if;

  -- greatest ignores nulls, so a missing score does not count.
  new.max_correct := greatest(
    old.max_correct, new.max_correct, new.best_correct, sent_correct);

  -- updated_at is the time of the last change the merge let through.
  new.updated_at := old.updated_at;
  if new is distinct from old then
    new.updated_at := now();
  end if;
  return new;
end;
$$;
