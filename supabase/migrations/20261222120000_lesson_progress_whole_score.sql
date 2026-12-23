-- A lesson's best score is both numbers or neither, as LessonScore in
-- packages/domain. The first version of lesson_progress_best_score let a
-- row through with only one of them (best_correct without best_total, or
-- the reverse), because a check constraint whose expression is NULL
-- passes. Tests: supabase/tests/database/09_progress_score.test.sql.

alter table public.lesson_progress
  drop constraint lesson_progress_best_score,
  add constraint lesson_progress_best_score check (
    (best_correct is null) = (best_total is null)
    and (
      best_total is null
      or (best_total > 0 and best_correct between 0 and best_total)
    )
  );
