-- RN-35: in a conflict between the device and the server, the greater
-- progress wins, lesson by lesson, and nothing goes back. This is the
-- merge that the comment on public.lesson_progress in the first migration
-- left to etapa 14: every update is merged with the stored row, as
-- LessonProgress.merge and LessonScore.isBetterThan in packages/domain,
-- whoever writes it (student or service role). Sending the same data
-- again changes nothing.
-- Tests: supabase/tests/database/11_progress_merge.test.sql.

create function private.keep_greatest_progress() returns trigger
language plpgsql security invoker
set search_path = ''
as $$
declare
  -- Right answers of the incoming attempt, even if its score is not kept:
  -- they still count for points (maxCorrectCount in LessonProgress).
  sent_correct integer := new.best_correct;
begin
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

revoke execute on function private.keep_greatest_progress()
  from public, anon, authenticated;

create trigger lesson_progress_keeps_greatest
  before update on public.lesson_progress
  for each row execute function private.keep_greatest_progress();
