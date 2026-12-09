-- The expiry job runs daily where pg_cron exists (Supabase). The plain
-- PostgreSQL of tool/db/test.sh has no pg_cron, so there it is skipped.
begin;
select plan(1);

create function pg_temp.expiry_job_scheduled() returns boolean
language plpgsql
as $$
declare
  scheduled boolean;
begin
  execute $sql$
    select exists (
      select 1 from cron.job
      where jobname = 'delete-expired-data'
        and schedule = '5 3 * * *'
        and command = 'select private.delete_expired_data()'
    )
  $sql$ into scheduled;
  return scheduled;
end;
$$;

select case
  when to_regclass('cron.job') is null
    then skip('pg_cron is not available here', 1)
  else ok(pg_temp.expiry_job_scheduled(),
          'the expiry job runs every day at 00:05 in Brasília')
end;

select * from finish();
rollback;
