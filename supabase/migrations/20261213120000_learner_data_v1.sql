-- Spark Lingo learner data, schema version 1 (docs/SPEC.md sections 6 and 7).
--
-- One table per synced entity. Every row belongs to one learner and is
-- deleted with their account (on delete cascade). Row-level security lets a
-- learner read and write only their own rows. Records merge by union, so
-- they are append-only: learners may insert and read, never update or
-- delete. Settings use last-write-wins: an update with an older updated_at
-- is refused. Cards and practice days are derived on the device and never
-- stored here.

create table public.review_logs (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 100),
  course_id text not null check (length(course_id) between 1 and 40 and position('/' in course_id) = 0),
  item_id text not null check (length(item_id) between 1 and 100),
  answered_at timestamptz not null,
  utc_offset_minutes smallint not null check (utc_offset_minutes between -840 and 840),
  format text not null check (format in ('multipleChoice', 'tiles', 'typing', 'speaking')),
  first_try_correct boolean not null,
  retried boolean not null,
  hint_used boolean not null,
  revealed boolean not null,
  skipped boolean not null,
  grade text check (grade in ('again', 'hard', 'good')),
  response_time_ms integer not null check (response_time_ms >= 0),
  created_at timestamptz not null default now(),
  -- Pull cursor: assigned by the server, never by a client, strictly increasing.
  sync_seq bigint generated always as identity,
  primary key (user_id, id),
  check (not (first_try_correct and retried)),
  -- Multiple choice and skipped speaking have no grade; every other answer has one.
  check ((format = 'multipleChoice' or skipped) = (grade is null)),
  check (not skipped or (format = 'speaking' and not first_try_correct and not retried and not hint_used and not revealed)),
  check (format <> 'multipleChoice' or not (retried or hint_used or revealed))
);

create table public.enrolments (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 100),
  course_id text not null check (length(course_id) between 1 and 40 and position('/' in course_id) = 0),
  started_at timestamptz not null,
  created_at timestamptz not null default now(),
  -- Pull cursor: assigned by the server, never by a client, strictly increasing.
  sync_seq bigint generated always as identity,
  primary key (user_id, id)
);

create table public.can_do_results (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 100),
  course_id text not null check (length(course_id) between 1 and 40 and position('/' in course_id) = 0),
  unit_id text not null check (length(unit_id) between 1 and 100),
  self_rating text not null check (self_rating in ('yes', 'notYet')),
  task_correct smallint not null,
  task_total smallint not null check (task_total between 3 and 5),
  answered_at timestamptz not null,
  utc_offset_minutes smallint not null check (utc_offset_minutes between -840 and 840),
  created_at timestamptz not null default now(),
  -- Pull cursor: assigned by the server, never by a client, strictly increasing.
  sync_seq bigint generated always as identity,
  primary key (user_id, id),
  check (task_correct between 0 and task_total)
);

create table public.drill_results (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 100),
  course_id text not null check (length(course_id) between 1 and 40 and position('/' in course_id) = 0),
  contrast text not null check (length(contrast) between 1 and 100),
  item_played text not null check (length(item_played) between 1 and 100),
  item_chosen text not null check (length(item_chosen) between 1 and 100),
  answered_at timestamptz not null,
  utc_offset_minutes smallint not null check (utc_offset_minutes between -840 and 840),
  created_at timestamptz not null default now(),
  -- Pull cursor: assigned by the server, never by a client, strictly increasing.
  sync_seq bigint generated always as identity,
  primary key (user_id, id)
);

create table public.target_changes (
  user_id uuid not null references auth.users (id) on delete cascade,
  id text not null check (length(id) between 1 and 100),
  weekly_target smallint not null check (weekly_target between 3 and 7),
  changed_at timestamptz not null,
  utc_offset_minutes smallint not null check (utc_offset_minutes between -840 and 840),
  created_at timestamptz not null default now(),
  -- Pull cursor: assigned by the server, never by a client, strictly increasing.
  sync_seq bigint generated always as identity,
  primary key (user_id, id)
);

create table public.settings (
  user_id uuid primary key references auth.users (id) on delete cascade,
  -- The learner's id is their auth.users id; the interface language is a setting
  -- so it follows them to every device (docs/SPEC.md section 7).
  interface_language text not null check (interface_language in ('en', 'es', 'pt', 'fr', 'it', 'de', 'id', 'nl', 'tr', 'sv', 'ru')),
  daily_new_limit smallint not null check (daily_new_limit between 5 and 20),
  reminder_on boolean not null,
  reminder_minute_of_day smallint check (reminder_minute_of_day between 0 and 1439),
  weekly_target smallint not null check (weekly_target between 3 and 7),
  sound_on boolean not null,
  reduce_motion boolean not null,
  analytics_consent boolean not null,
  crash_report_consent boolean not null,
  updated_at timestamptz not null
);

-- Pulling changes reads by learner and sync_seq (keyset paging). Pull with
-- an overlap (sync_seq > last seen minus a margin): a sequence value taken by
-- a transaction that commits late can be lower than one already seen, and
-- re-reading rows is harmless because records merge by union.
create index review_logs_user_seq_idx on public.review_logs (user_id, sync_seq);
create index enrolments_user_seq_idx on public.enrolments (user_id, sync_seq);
create index can_do_results_user_seq_idx on public.can_do_results (user_id, sync_seq);
create index drill_results_user_seq_idx on public.drill_results (user_id, sync_seq);
create index target_changes_user_seq_idx on public.target_changes (user_id, sync_seq);

-- Last write wins for settings: refuse an update that is not newer, and a
-- time more than a day ahead of the server (one device with a wrong clock
-- must not lock everyone else's later changes out).
create function public.settings_last_write_wins() returns trigger
language plpgsql
set search_path = ''
as $$
begin
  if new.updated_at > now() + interval '1 day' then
    raise exception 'settings.updated_at is in the future' using errcode = '22007';
  end if;
  if tg_op = 'UPDATE' and new.updated_at <= old.updated_at then
    return null; -- keep the newer row; the stale write is dropped
  end if;
  return new;
end;
$$;

create trigger settings_last_write_wins
before insert or update on public.settings
for each row execute function public.settings_last_write_wins();

-- Only the trigger runs it.
revoke execute on function public.settings_last_write_wins() from public, anon, authenticated;

-- Row-level security: a learner reaches only their own rows, and only with a
-- real account. Anonymous sign-ins also get the authenticated role, so their
-- JWT flag is checked: they keep their data on the device (owner, 2026-12-13).
alter table public.review_logs enable row level security;
alter table public.enrolments enable row level security;
alter table public.can_do_results enable row level security;
alter table public.drill_results enable row level security;
alter table public.target_changes enable row level security;
alter table public.settings enable row level security;

create policy review_logs_select_own on public.review_logs
  for select to authenticated using (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );
create policy review_logs_insert_own on public.review_logs
  for insert to authenticated with check (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );

create policy enrolments_select_own on public.enrolments
  for select to authenticated using (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );
create policy enrolments_insert_own on public.enrolments
  for insert to authenticated with check (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );

create policy can_do_results_select_own on public.can_do_results
  for select to authenticated using (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );
create policy can_do_results_insert_own on public.can_do_results
  for insert to authenticated with check (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );

create policy drill_results_select_own on public.drill_results
  for select to authenticated using (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );
create policy drill_results_insert_own on public.drill_results
  for insert to authenticated with check (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );

create policy target_changes_select_own on public.target_changes
  for select to authenticated using (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );
create policy target_changes_insert_own on public.target_changes
  for insert to authenticated with check (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );

create policy settings_select_own on public.settings
  for select to authenticated using (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );
create policy settings_insert_own on public.settings
  for insert to authenticated with check (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );
create policy settings_update_own on public.settings
  for update to authenticated using (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  ) with check (
    (select auth.uid()) = user_id
    and not coalesce((select (auth.jwt() ->> 'is_anonymous')::boolean), false)
  );

-- Only the policies above; the anon role gets nothing.
revoke all on public.review_logs, public.enrolments, public.can_do_results, public.drill_results,
  public.target_changes, public.settings from anon;
revoke update, delete, truncate on public.review_logs, public.enrolments, public.can_do_results,
  public.drill_results, public.target_changes from authenticated;
revoke delete, truncate on public.settings from authenticated;
revoke references, trigger on public.review_logs, public.enrolments, public.can_do_results, public.drill_results,
  public.target_changes, public.settings from authenticated;
