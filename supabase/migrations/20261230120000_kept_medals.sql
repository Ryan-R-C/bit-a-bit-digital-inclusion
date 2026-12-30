-- Kept medals (RN-30). Medals are never lost (keptMedals in
-- packages/domain): a module update that adds lessons would make "module
-- completed" false again, and the lesson rows alone cannot prove the medal
-- on a new phone (RN-51).
-- Tests: supabase/tests/database/13_kept_medals.test.sql.

-- One row per medal, mirroring Medal in packages/domain: one for each
-- completed module, and one each for 100% in a lesson and for the
-- narration of a whole lesson, which belong to no module (module_id is
-- empty, so the primary key makes them unique too).
create table public.kept_medals (
  student_id uuid not null references public.students (id) on delete cascade,
  kind text not null
    check (kind in ('module_completed', 'perfect_lesson', 'full_narration')),
  module_id text not null default '',
  created_at timestamptz not null default now(),
  primary key (student_id, kind, module_id),
  constraint kept_medals_module check (
    case kind
      when 'module_completed' then module_id ~ '^[a-z0-9]+(-[a-z0-9]+)*$'
      else module_id = ''
    end
  )
);

-- No update or delete for anyone through the API: a medal goes away only
-- with its student, when the teacher removes them or the class is deleted
-- (RN-42).
revoke all on public.kept_medals from anon, authenticated;
grant select, insert on public.kept_medals to authenticated;

alter table public.kept_medals enable row level security;

create policy "students read their medals" on public.kept_medals
  for select to authenticated
  using (student_id = (select private.my_student_id()));

create policy "students add their medals" on public.kept_medals
  for insert to authenticated
  with check (student_id = (select private.my_student_id()));
