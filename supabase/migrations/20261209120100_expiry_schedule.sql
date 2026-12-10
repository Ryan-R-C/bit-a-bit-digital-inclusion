-- Runs the expiry job every day at 00:05 in Brasília (03:05 UTC), so a
-- class is deleted on its end date (RN-41, RN-42).
-- pg_cron exists on Supabase. The plain PostgreSQL of tool/db/test.sh does
-- not have it; there the job is skipped and the tests call
-- private.delete_expired_data() directly.
do $$
begin
  if exists (select 1 from pg_available_extensions where name = 'pg_cron') then
    create extension if not exists pg_cron;
    perform cron.schedule(
      'delete-expired-data',
      '5 3 * * *',
      'select private.delete_expired_data()'
    );
  else
    raise notice 'pg_cron is not available: expiry job not scheduled';
  end if;
end;
$$;
