-- Teachers, classes, students and lesson progress, with access by class
-- enforced in the database (RN-01 to RN-04, RN-37 to RN-42, RN-50).
-- Etapa 13. Tests: supabase/tests/database (tool/db/test.sh).
--
-- Who is who:
--   * teacher: an invited email account with a row in public.teachers
--     (added by the project owner; open sign-up stays off). The teacher's
--     email lives only in auth.users and is the only personal data kept.
--   * student: an anonymous session linked to one row in public.students
--     through public.join_classroom (RN-02). No personal data (RN-01).
--
-- Helpers used by the policies live in the private schema, which the API
-- does not expose.

create schema private;
grant usage on schema private to authenticated;

-- "Today" for the school calendar, in Brazil.
create function private.today() returns date
language sql stable
set search_path = ''
as $$
  select (now() at time zone 'America/Sao_Paulo')::date
$$;

-- RN-50: 2 to 20 characters, Latin letters (accents included), digits and
-- spaces, no space at the ends. Same rule as Nickname in packages/domain.
create function private.is_valid_nickname(value text) returns boolean
language sql immutable
set search_path = ''
as $$
  select value is not null
    and char_length(value) between 2 and 20
    and value = btrim(value, ' ')
    and value ~ '^[A-Za-z0-9À-ÖØ-öø-ÿ ]+$'
$$;

-- Content ids, as in content/ (lowercase words joined by hyphens).
create function private.are_valid_module_ids(ids text[]) returns boolean
language sql immutable
set search_path = ''
as $$
  select ids is not null
    and cardinality(ids) <= 20
    and coalesce(
      (select bool_and(id ~ '^[a-z0-9]+(-[a-z0-9]+)*$') from unnest(ids) id),
      true
    )
$$;

-- A new class code: 6 characters without look-alikes (same alphabet as
-- ClassCode in packages/domain). Random bytes come from gen_random_uuid,
-- skipping its fixed version and variant bytes; rejection sampling keeps
-- every character equally likely.
create function private.new_class_code() returns text
language plpgsql volatile
set search_path = ''
as $$
declare
  alphabet constant text := '23456789ABCDEFGHJKMNPQRSTUVWXYZ';
  code text := '';
  bytes bytea;
  value int;
begin
  while char_length(code) < 6 loop
    bytes := uuid_send(gen_random_uuid());
    for idx in 0..15 loop
      continue when idx in (6, 8);
      value := get_byte(bytes, idx);
      if value < 248 then
        code := code || substr(alphabet, value % 31 + 1, 1);
        exit when char_length(code) = 6;
      end if;
    end loop;
  end loop;
  return code;
end;
$$;

-- Tables ----------------------------------------------------------------

create table public.teachers (
  id uuid primary key references auth.users (id) on delete cascade,
  created_at timestamptz not null default now()
);

create table public.classrooms (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.teachers (id) on delete cascade,
  -- A label for the teacher, like "1º A". Not a person's name.
  name text not null check (char_length(btrim(name)) between 1 and 40),
  code text not null unique
    check (code ~ '^[23456789ABCDEFGHJKMNPQRSTUVWXYZ]{6}$'),
  module_ids text[] not null default '{}'
    check (private.are_valid_module_ids(module_ids)),
  created_on date not null default private.today(),
  -- RN-41: deleted when this date arrives; at most 13 months after the
  -- class is created (approved on 09/12/2026).
  ends_on date not null,
  constraint classrooms_ends_after_creation check (ends_on > created_on),
  constraint classrooms_ends_within_13_months
    check (ends_on <= (created_on + interval '13 months')::date)
);

create index classrooms_teacher_id_idx on public.classrooms (teacher_id);

create table public.students (
  id uuid primary key default gen_random_uuid(),
  classroom_id uuid not null
    references public.classrooms (id) on delete cascade,
  nickname text not null check (private.is_valid_nickname(nickname)),
  -- The anonymous session. Null if Supabase deleted it; the teacher can
  -- link a new one (RN-04).
  user_id uuid unique references auth.users (id) on delete set null,
  -- RN-04: until when a new session may take this student over.
  relink_until timestamptz,
  created_at timestamptz not null default now()
);

create unique index students_nickname_unique_idx
  on public.students (classroom_id, lower(nickname));

-- One row per lesson, mirroring LessonProgress in packages/domain. The
-- merge that keeps the greatest progress (RN-35) is etapa 14.
create table public.lesson_progress (
  student_id uuid not null references public.students (id) on delete cascade,
  module_id text not null check (module_id ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  lesson_id text not null check (lesson_id ~ '^[a-z0-9]+(-[a-z0-9]+)*$'),
  completed boolean not null default false,
  best_correct integer,
  best_total integer,
  max_correct integer not null default 0,
  narration_completed boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (student_id, module_id, lesson_id),
  constraint lesson_progress_best_score check (
    (best_correct is null and best_total is null)
    or (best_total > 0 and best_correct between 0 and best_total)
  ),
  constraint lesson_progress_max_correct
    check (max_correct >= coalesce(best_correct, 0))
);

-- Wrong class codes per session, to limit guessing.
create table private.join_attempts (
  user_id uuid not null references auth.users (id) on delete cascade,
  attempted_at timestamptz not null default now()
);

create index join_attempts_user_id_idx
  on private.join_attempts (user_id, attempted_at);

-- Helpers for the policies (security definer, so policies do not recurse).

create function private.my_student_id() returns uuid
language sql stable security definer
set search_path = ''
as $$
  select id from public.students where user_id = auth.uid()
$$;

create function private.my_classroom_id() returns uuid
language sql stable security definer
set search_path = ''
as $$
  select classroom_id from public.students where user_id = auth.uid()
$$;

create function private.teaches_classroom(classroom uuid) returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.classrooms
    where id = classroom and teacher_id = auth.uid()
  )
$$;

create function private.teaches_student(student uuid) returns boolean
language sql stable security definer
set search_path = ''
as $$
  select exists (
    select 1 from public.students s
    join public.classrooms c on c.id = s.classroom_id
    where s.id = student and c.teacher_id = auth.uid()
  )
$$;

-- Privileges --------------------------------------------------------------
-- Supabase grants everything on public to anon and authenticated by
-- default; start from nothing and grant only what is needed.

revoke all on public.teachers, public.classrooms, public.students,
  public.lesson_progress from anon, authenticated;
revoke all on private.join_attempts from anon, authenticated;

grant select on public.teachers to authenticated;
grant select, delete on public.classrooms to authenticated;
grant update (name, module_ids, ends_on) on public.classrooms to authenticated;
grant select, delete on public.students to authenticated;
grant select, insert on public.lesson_progress to authenticated;
grant update (completed, best_correct, best_total, max_correct,
  narration_completed, updated_at) on public.lesson_progress to authenticated;

revoke execute on all functions in schema private from public, anon;
-- Check constraints run the validation functions as the writing role.
grant execute on function private.today(), private.my_student_id(),
  private.is_valid_nickname(text), private.are_valid_module_ids(text[]),
  private.my_classroom_id(), private.teaches_classroom(uuid),
  private.teaches_student(uuid) to authenticated;

-- Row level security --------------------------------------------------------

alter table public.teachers enable row level security;
alter table public.classrooms enable row level security;
alter table public.students enable row level security;
alter table public.lesson_progress enable row level security;
alter table private.join_attempts enable row level security;

create policy "teachers read their own row" on public.teachers
  for select to authenticated
  using (id = (select auth.uid()));

create policy "teachers read their classes" on public.classrooms
  for select to authenticated
  using (teacher_id = (select auth.uid()));

create policy "students read their class" on public.classrooms
  for select to authenticated
  using (id = (select private.my_classroom_id()));

create policy "teachers update their classes" on public.classrooms
  for update to authenticated
  using (teacher_id = (select auth.uid()))
  with check (teacher_id = (select auth.uid()));

create policy "teachers delete their classes" on public.classrooms
  for delete to authenticated
  using (teacher_id = (select auth.uid()));

create policy "teachers read their students" on public.students
  for select to authenticated
  using (private.teaches_classroom(classroom_id));

create policy "students read themselves" on public.students
  for select to authenticated
  using (user_id = (select auth.uid()));

create policy "teachers remove their students" on public.students
  for delete to authenticated
  using (private.teaches_classroom(classroom_id));

create policy "teachers read their students progress"
  on public.lesson_progress
  for select to authenticated
  using (private.teaches_student(student_id));

create policy "students read their progress" on public.lesson_progress
  for select to authenticated
  using (student_id = (select private.my_student_id()));

create policy "students add their progress" on public.lesson_progress
  for insert to authenticated
  with check (student_id = (select private.my_student_id()));

create policy "students update their progress" on public.lesson_progress
  for update to authenticated
  using (student_id = (select private.my_student_id()))
  with check (student_id = (select private.my_student_id()));

-- Deleting a student deletes their anonymous session too (RN-42), however
-- the student is deleted: by the teacher, with the class, or on expiry.

create function private.delete_student_session() returns trigger
language plpgsql security definer
set search_path = ''
as $$
begin
  if old.user_id is not null then
    delete from auth.users where id = old.user_id and is_anonymous;
  end if;
  return old;
end;
$$;

create trigger students_delete_session
  after delete on public.students
  for each row execute function private.delete_student_session();

-- API functions ---------------------------------------------------------------

-- The teacher creates a class and gets its code (RN-37).
create function public.create_classroom(
  classroom_name text,
  end_date date,
  modules text[]
) returns public.classrooms
language plpgsql security definer
set search_path = ''
as $$
declare
  created public.classrooms;
begin
  if not exists (select 1 from public.teachers where id = auth.uid()) then
    raise exception 'only teachers create classes' using errcode = '42501';
  end if;
  loop
    begin
      insert into public.classrooms (teacher_id, name, code, module_ids, ends_on)
      values (auth.uid(), btrim(classroom_name), private.new_class_code(),
              modules, end_date)
      returning * into created;
      return created;
    exception when unique_violation then
      -- The code was taken: try another.
    end;
  end loop;
end;
$$;

-- RN-04 and RN-51: the teacher lets the next entry with this student's nickname take
-- the student over, for 15 minutes. Returns when the window closes.
create function public.allow_device_change(student uuid) returns timestamptz
language plpgsql security definer
set search_path = ''
as $$
declare
  closes_at timestamptz := now() + interval '15 minutes';
begin
  if not private.teaches_student(student) then
    raise exception 'not your student' using errcode = '42501';
  end if;
  update public.students set relink_until = closes_at where id = student;
  return closes_at;
end;
$$;

-- RN-02: an anonymous session enters a class with its code and a nickname.
-- Returns {"status": ..., "student_id": ..., "classroom_id": ...}, where
-- status is one of: joined, relinked, already_joined, invalid_code,
-- invalid_nickname, nickname_taken, too_many_attempts, not_anonymous.
-- Wrong codes are counted, so they are returned and not raised.
create function public.join_classroom(class_code text, student_nickname text)
returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  caller uuid := auth.uid();
  normalized text := upper(translate(coalesce(class_code, ''), ' -', ''));
  classroom uuid;
  existing public.students;
  student uuid;
  old_session uuid;
begin
  if caller is null then
    raise exception 'no session' using errcode = '28000';
  end if;

  select s.id, s.classroom_id into student, classroom
  from public.students s where s.user_id = caller;
  if found then
    return jsonb_build_object('status', 'already_joined',
      'student_id', student, 'classroom_id', classroom);
  end if;

  if not exists (
    select 1 from auth.users where id = caller and is_anonymous
  ) then
    return jsonb_build_object('status', 'not_anonymous');
  end if;

  if (select count(*) from private.join_attempts
      where user_id = caller
        and attempted_at > now() - interval '1 hour') >= 10 then
    return jsonb_build_object('status', 'too_many_attempts');
  end if;

  -- The code only works while the class is active.
  select id into classroom from public.classrooms
  where code = normalized and private.today() < ends_on;
  if not found then
    insert into private.join_attempts (user_id) values (caller);
    return jsonb_build_object('status', 'invalid_code');
  end if;

  if not private.is_valid_nickname(student_nickname) then
    return jsonb_build_object('status', 'invalid_nickname');
  end if;

  select * into existing from public.students
  where classroom_id = classroom and lower(nickname) = lower(student_nickname)
  for update;
  if found then
    if existing.relink_until is null or existing.relink_until <= now() then
      return jsonb_build_object('status', 'nickname_taken');
    end if;
    old_session := existing.user_id;
    update public.students set user_id = caller, relink_until = null
    where id = existing.id;
    if old_session is not null then
      delete from auth.users where id = old_session and is_anonymous;
    end if;
    return jsonb_build_object('status', 'relinked',
      'student_id', existing.id, 'classroom_id', classroom);
  end if;

  begin
    insert into public.students (classroom_id, nickname, user_id)
    values (classroom, student_nickname, caller)
    returning id into student;
  exception when unique_violation then
    return jsonb_build_object('status', 'nickname_taken');
  end;
  return jsonb_build_object('status', 'joined',
    'student_id', student, 'classroom_id', classroom);
end;
$$;

revoke execute on function public.create_classroom(text, date, text[]),
  public.allow_device_change(uuid), public.join_classroom(text, text)
  from public, anon;
grant execute on function public.create_classroom(text, date, text[]),
  public.allow_device_change(uuid), public.join_classroom(text, text)
  to authenticated;

-- RN-41: the teacher is warned 7 days before the class is deleted.
create view public.classroom_expiry_warnings
with (security_invoker = true)
as
  select id, name, ends_on, ends_on - private.today() as days_left
  from public.classrooms
  where teacher_id = (select auth.uid())
    and ends_on - private.today() <= 7;

revoke all on public.classroom_expiry_warnings from anon, authenticated;
grant select on public.classroom_expiry_warnings to authenticated;

-- Expiry (RN-41, RN-42) ---------------------------------------------------------
-- Deletes classes whose end date arrived (with their students, sessions
-- and progress), anonymous sessions that never joined a class within a
-- day, and wrong-code attempts older than a day. Scheduled daily in the
-- next migration; never callable through the API.

create function private.delete_expired_data() returns jsonb
language plpgsql security definer
set search_path = ''
as $$
declare
  classrooms_deleted int;
  sessions_deleted int;
  attempts_deleted int;
begin
  delete from public.classrooms where ends_on <= private.today();
  get diagnostics classrooms_deleted = row_count;

  delete from auth.users u
  where u.is_anonymous
    and u.created_at < now() - interval '1 day'
    and not exists (select 1 from public.students s where s.user_id = u.id);
  get diagnostics sessions_deleted = row_count;

  delete from private.join_attempts
  where attempted_at < now() - interval '1 day';
  get diagnostics attempts_deleted = row_count;

  return jsonb_build_object(
    'classrooms', classrooms_deleted,
    'orphan_sessions', sessions_deleted,
    'join_attempts', attempts_deleted
  );
end;
$$;

revoke execute on function private.delete_expired_data(),
  private.delete_student_session() from public, anon, authenticated;
