-- A class's module list holds only content ids: no NULL entries. The
-- first version of private.are_valid_module_ids accepted '{NULL}' and
-- '{historia-da-internet,NULL}', because bool_and skips NULL inputs.
-- Same signature and grants; tests in
-- supabase/tests/database/10_module_ids.test.sql.

create or replace function private.are_valid_module_ids(ids text[])
returns boolean
language sql immutable
set search_path = ''
as $$
  select ids is not null
    and cardinality(ids) <= 20
    and coalesce(
      (select bool_and(id is not null)
              and bool_and(id ~ '^[a-z0-9]+(-[a-z0-9]+)*$')
       from unnest(ids) id),
      true
    )
$$;
