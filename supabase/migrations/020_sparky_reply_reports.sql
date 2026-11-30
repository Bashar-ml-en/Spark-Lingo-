-- Learner reports of Sparky (AI) replies.
--
-- Purpose: Google Play's AI-generated content policy expects an in-app way to
-- flag offensive AI output. The Sparky chat calls report_sparky_reply() with
-- the reply the learner saw and one allow-listed reason.
--
-- Privacy contract:
--   * Stores only Sparky's output (reply, plus any correction, new word and
--     suggestions shown with it), the reason, the course locale and the time.
--     Neither the learner's preceding message nor any free text is stored.
--   * RLS is on with zero policies and no client grants. Learners write only
--     through the RPC and cannot read the table; operators use service_role.
--   * Rows are deleted with the account (on delete cascade from auth.users).
--   * The content comes from the learner's device, so treat it as a claim to
--     check, not as proof of what the model wrote.

create table if not exists public.sparky_reply_reports (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references auth.users(id) on delete cascade,
    language_code text not null
        check (language_code ~ '^[a-z]{2,3}(-[A-Za-z]{2,4})?$'),
    reason text not null
        check (reason in ('offensive', 'sexual', 'harmful', 'incorrect', 'other')),
    content text not null
        check (char_length(content) between 1 and 4000),
    created_at timestamptz not null default now(),
    -- Set by an operator once the report has been handled.
    reviewed_at timestamptz
);

-- One report per learner and reply: a repeated tap never adds a row.
create unique index if not exists sparky_reply_reports_once_idx
    on public.sparky_reply_reports (user_id, md5(content));

create index if not exists sparky_reply_reports_user_time_idx
    on public.sparky_reply_reports (user_id, created_at desc);

create index if not exists sparky_reply_reports_open_idx
    on public.sparky_reply_reports (created_at)
    where reviewed_at is null;

alter table public.sparky_reply_reports enable row level security;
-- Deliberately no policies: RLS with zero policies denies all non-service
-- access, fail-closed, matching 012 and 016.
revoke all on table public.sparky_reply_reports from public, anon, authenticated;
grant select, update, delete on table public.sparky_reply_reports to service_role;

-- Record one report. Returns exactly one row:
--   recorded          the report was saved
--   already_reported  this learner already reported the same reply
--   rate_limited      20 reports in the last 24 hours; retry_after_seconds is set
create or replace function public.report_sparky_reply(
    p_language_code text,
    p_reason text,
    p_content text
)
returns table (
    status text,
    retry_after_seconds integer
)
language plpgsql
security definer
set search_path = public
as $$
declare
    c_daily_limit constant integer := 20;
    v_user_id uuid := auth.uid();
    v_language_code text := btrim(coalesce(p_language_code, ''));
    v_reason text := lower(btrim(coalesce(p_reason, '')));
    v_content text := btrim(coalesce(p_content, ''));
    v_recent integer;
    v_oldest timestamptz;
begin
    if v_user_id is null
       or coalesce((auth.jwt() ->> 'is_anonymous')::boolean, false) then
        raise exception 'Authenticated user required' using errcode = '42501';
    end if;
    if v_language_code !~ '^[a-z]{2,3}(-[A-Za-z]{2,4})?$' then
        raise exception 'Unsupported language code' using errcode = '22023';
    end if;
    if v_reason not in ('offensive', 'sexual', 'harmful', 'incorrect', 'other') then
        raise exception 'Unsupported report reason' using errcode = '22023';
    end if;
    if char_length(v_content) < 1 or char_length(v_content) > 4000 then
        raise exception 'A reply of 1-4000 characters is required' using errcode = '22023';
    end if;

    -- Serialize one learner's reports so parallel calls cannot pass the limit.
    perform pg_advisory_xact_lock(
        hashtextextended(v_user_id::text || ':sparky_reply_report', 0)
    );

    if exists (
        select 1
        from public.sparky_reply_reports as reports
        where reports.user_id = v_user_id
          and md5(reports.content) = md5(v_content)
    ) then
        return query select 'already_reported'::text, null::integer;
        return;
    end if;

    select count(*)::integer, min(reports.created_at)
    into v_recent, v_oldest
    from public.sparky_reply_reports as reports
    where reports.user_id = v_user_id
      and reports.created_at > now() - interval '24 hours';

    if v_recent >= c_daily_limit then
        return query select
            'rate_limited'::text,
            greatest(1, ceil(extract(epoch from (v_oldest + interval '24 hours' - now()))))::integer;
        return;
    end if;

    insert into public.sparky_reply_reports (user_id, language_code, reason, content)
    values (v_user_id, v_language_code, v_reason, v_content);

    return query select 'recorded'::text, null::integer;
end;
$$;

revoke all on function public.report_sparky_reply(text, text, text)
    from public, anon, service_role;
grant execute on function public.report_sparky_reply(text, text, text) to authenticated;
