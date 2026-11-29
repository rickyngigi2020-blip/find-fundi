-- The every-minute tick (migration 0019) writes a row to pg_cron's log on every
-- run, about 1,440 a day, and pg_cron never clears that log on its own. On
-- 26 Nov 2026 it held 40,154 rows in a 25 MB database. Left alone it would
-- grow by roughly 15-20 MB a month toward the free plan's 500 MB.
--
-- This keeps one week of the log, which is enough to see why a tick failed.
-- Run after 0019. Safe to run again: cron.schedule replaces a job of the same
-- name instead of adding a second one. 0028 is kept for the 1.8 panic button.

-- Clear what is already older than a week.
delete from cron.job_run_details
where start_time < now() - interval '7 days';

-- Then once a day at midnight UTC (3 am in Nairobi).
select cron.schedule(
  'find-fundi-prune-tick-log',
  '0 0 * * *',
  $$ delete from cron.job_run_details where start_time < now() - interval '7 days' $$
);
