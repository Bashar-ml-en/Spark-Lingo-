-- Sparky tutor: daily allowances for the converse / speak / assess actions.
--
-- Forward-only. Existing actions (chat, score, transcribe) keep their hourly
-- per-user limits byte-for-byte; only the three new Sparky actions use a
-- daily (UTC day) window:
--
--   action     free/day   premium/day
--   converse       15          200
--   speak          30          400
--   assess         10          100
--
-- "Premium" is the same predicate as has_active_billing_entitlement(
-- 'spark_premium') from migration 009. That function derives identity from
-- auth.uid(), which is NULL inside the service-role quota RPCs, so this
-- migration adds a service-role-only twin that takes the verified user ID the
-- Edge Function already bound from the learner's JWT.
--
-- Operators can override any of the six numbers through new nullable columns
-- on the singleton ai_runtime_controls row (NULL = built-in default above).
-- The hourly global ceiling (ai_global_request_limits) also applies to the new
-- actions and is seeded at 0 ("initial-disabled"), matching migration 010:
-- an operator must set it explicitly before any provider traffic flows.

-- ---------------------------------------------------------------------------
-- 1. Allow the new action names in the usage ledger and global ceilings.
-- ---------------------------------------------------------------------------
alter table public.ai_usage_events
    drop constraint if exists ai_usage_events_action_check;
alter table public.ai_usage_events
    drop constraint if exists ai_usage_events_action_valid;
alter table public.ai_usage_events
    add constraint ai_usage_events_action_valid
    check (action in ('chat', 'score', 'transcribe', 'converse', 'speak', 'assess'));

alter table public.ai_global_request_limits
    drop constraint if exists ai_global_request_limits_action_check;
alter table public.ai_global_request_limits
    drop constraint if exists ai_global_request_limits_action_valid;
alter table public.ai_global_request_limits
    add constraint ai_global_request_limits_action_valid
    check (action in ('chat', 'score', 'transcribe', 'converse', 'speak', 'assess'));

alter table public.ai_global_request_limit_audit
    drop constraint if exists ai_global_request_limit_audit_action_check;
alter table public.ai_global_request_limit_audit
    drop constraint if exists ai_global_request_limit_audit_action_valid;
alter table public.ai_global_request_limit_audit
    add constraint ai_global_request_limit_audit_action_valid
    check (action in ('chat', 'score', 'transcribe', 'converse', 'speak', 'assess'));

insert into public.ai_global_request_limits (action, max_requests_per_hour, change_reference)
values
    ('converse', 0, 'initial-disabled'),
    ('speak', 0, 'initial-disabled'),
    ('assess', 0, 'initial-disabled')
on conflict (action) do nothing;

insert into public.ai_global_request_limit_audit (action, max_requests_per_hour, change_reference)
select limits.action, limits.max_requests_per_hour, limits.change_reference
from public.ai_global_request_limits as limits
where limits.action in ('converse', 'speak', 'assess')
  and not exists (
      select 1
      from public.ai_global_request_limit_audit as audit
      where audit.action = limits.action
  );

-- Same body as migration 010, with the action allow-list extended.
create or replace function public.set_ai_global_request_ceiling(
    p_action text,
    p_max_requests_per_hour integer,
    p_change_reference text
)
returns table (
    action text,
    max_requests_per_hour integer,
    changed_at timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
#variable_conflict use_column
declare
    v_action text := lower(btrim(coalesce(p_action, '')));
    v_reference text := btrim(coalesce(p_change_reference, ''));
    v_changed_at timestamptz := now();
begin
    if v_action not in ('chat', 'score', 'transcribe', 'converse', 'speak', 'assess') then
        raise exception 'Unsupported AI action' using errcode = '22023';
    end if;
    if p_max_requests_per_hour is null
       or p_max_requests_per_hour < 0
       or p_max_requests_per_hour > 1000000 then
        raise exception 'A request ceiling between 0 and 1000000 is required'
            using errcode = '22023';
    end if;
    if char_length(v_reference) < 3 or char_length(v_reference) > 160 then
        raise exception 'A 3-160 character non-secret change reference is required'
            using errcode = '22023';
    end if;

    insert into public.ai_global_request_limits (
        action,
        max_requests_per_hour,
        changed_at,
        change_reference
    )
    values (v_action, p_max_requests_per_hour, v_changed_at, v_reference)
    on conflict (action) do update
    set max_requests_per_hour = excluded.max_requests_per_hour,
        changed_at = excluded.changed_at,
        change_reference = excluded.change_reference;

    insert into public.ai_global_request_limit_audit (
        action,
        max_requests_per_hour,
        changed_at,
        change_reference
    )
    values (v_action, p_max_requests_per_hour, v_changed_at, v_reference);

    return query select v_action, p_max_requests_per_hour, v_changed_at;
end;
$$;

-- ---------------------------------------------------------------------------
-- 2. Operator overrides for the daily allowances (NULL = built-in default).
-- ---------------------------------------------------------------------------
alter table public.ai_runtime_controls
    add column if not exists converse_free_daily integer
        check (converse_free_daily is null or converse_free_daily between 0 and 100000),
    add column if not exists converse_premium_daily integer
        check (converse_premium_daily is null or converse_premium_daily between 0 and 100000),
    add column if not exists speak_free_daily integer
        check (speak_free_daily is null or speak_free_daily between 0 and 100000),
    add column if not exists speak_premium_daily integer
        check (speak_premium_daily is null or speak_premium_daily between 0 and 100000),
    add column if not exists assess_free_daily integer
        check (assess_free_daily is null or assess_free_daily between 0 and 100000),
    add column if not exists assess_premium_daily integer
        check (assess_premium_daily is null or assess_premium_daily between 0 and 100000);

-- ---------------------------------------------------------------------------
-- 3. Service-role-only helpers.
-- ---------------------------------------------------------------------------

-- Same predicate as has_active_billing_entitlement(text) in migration 009,
-- bound to an explicit, already-verified user ID instead of auth.uid().
create or replace function public.has_active_billing_entitlement_for_user(
    p_user_id uuid,
    p_entitlement_id text default 'spark_premium'
)
returns boolean
language plpgsql
stable
security definer
set search_path = public
as $$
begin
    if coalesce(auth.role(), '') <> 'service_role' then
        raise exception 'Service role required' using errcode = '42501';
    end if;
    if p_user_id is null
       or p_entitlement_id is null
       or char_length(p_entitlement_id) < 1
       or char_length(p_entitlement_id) > 128 then
        return false;
    end if;

    return exists (
        select 1
        from public.billing_runtime_controls as controls
        join public.billing_customer_accounts as customers
            on customers.user_id = p_user_id
        join public.billing_entitlements as entitlements
            on entitlements.user_id = customers.user_id
           and entitlements.entitlement_id = p_entitlement_id
        where controls.id = 1
          and controls.enabled
          and (
              entitlements.environment = 'PRODUCTION'
              or (controls.allow_sandbox and entitlements.environment = 'SANDBOX')
          )
          and entitlements.access_active
          and (
              entitlements.access_expires_at is null
              or entitlements.access_expires_at > now()
          )
    );
end;
$$;

-- Effective daily limit for one Sparky action and learner. Returns NULL for
-- actions that are not on the daily allowance (callers treat that as "not a
-- daily action").
create or replace function public.sparky_daily_limit_for_user(
    p_user_id uuid,
    p_action text
)
returns integer
language plpgsql
stable
security definer
set search_path = public
as $$
declare
    v_action text := lower(btrim(coalesce(p_action, '')));
    v_premium boolean;
    v_controls public.ai_runtime_controls%rowtype;
begin
    if coalesce(auth.role(), '') <> 'service_role' then
        raise exception 'Service role required' using errcode = '42501';
    end if;
    if v_action not in ('converse', 'speak', 'assess') then
        return null;
    end if;

    v_premium := public.has_active_billing_entitlement_for_user(p_user_id, 'spark_premium');
    select * into v_controls from public.ai_runtime_controls where id = 1;

    if v_action = 'converse' then
        return case when v_premium
            then coalesce(v_controls.converse_premium_daily, 200)
            else coalesce(v_controls.converse_free_daily, 15) end;
    elsif v_action = 'speak' then
        return case when v_premium
            then coalesce(v_controls.speak_premium_daily, 400)
            else coalesce(v_controls.speak_free_daily, 30) end;
    else
        return case when v_premium
            then coalesce(v_controls.assess_premium_daily, 100)
            else coalesce(v_controls.assess_free_daily, 10) end;
    end if;
end;
$$;

-- Read-only allowance snapshot for the response envelope:
-- {used, limit, resets_at}. Counts the same statuses as the reservation.
create or replace function public.sparky_daily_allowance_for_user(
    p_user_id uuid,
    p_action text
)
returns table (used integer, daily_limit integer, resets_at timestamptz)
language plpgsql
stable
security definer
set search_path = public
as $$
declare
    v_action text := lower(btrim(coalesce(p_action, '')));
    v_day_start timestamptz := date_trunc('day', now() at time zone 'utc') at time zone 'utc';
    v_limit integer;
    v_used integer;
begin
    if coalesce(auth.role(), '') <> 'service_role' then
        raise exception 'Service role required' using errcode = '42501';
    end if;
    if p_user_id is null then
        raise exception 'Verified user ID required' using errcode = '22023';
    end if;

    v_limit := public.sparky_daily_limit_for_user(p_user_id, v_action);
    if v_limit is null then
        raise exception 'Unsupported AI action' using errcode = '22023';
    end if;

    select count(*) into v_used
    from public.ai_usage_events
    where user_id = p_user_id
      and action = v_action
      and status in ('reserved', 'submitted', 'completed')
      and created_at >= v_day_start;

    return query select v_used, v_limit, v_day_start + interval '1 day';
end;
$$;

-- ---------------------------------------------------------------------------
-- 4. Reservation: hourly for the historical actions, daily for Sparky.
--    Same signature, return shape, locking order and idempotency as 011.
-- ---------------------------------------------------------------------------
create or replace function public.reserve_ai_quota_for_user(
    p_user_id uuid,
    p_action text,
    p_request_id uuid
)
returns table (allowed boolean, retry_after_seconds integer)
language plpgsql
security definer
set search_path = public
as $$
declare
    v_action text := lower(btrim(coalesce(p_action, '')));
    v_user_limit integer;
    v_global_limit integer;
    v_user_used integer;
    v_global_used integer;
    v_hour_start timestamptz := date_trunc('hour', now());
    v_hour_retry integer := greatest(
        1,
        ceil(extract(epoch from ((date_trunc('hour', now()) + interval '1 hour') - now())))::integer
    );
    v_day_start timestamptz := date_trunc('day', now() at time zone 'utc') at time zone 'utc';
    v_user_window_start timestamptz;
    v_user_retry integer;
begin
    if coalesce(auth.role(), '') <> 'service_role' then
        raise exception 'Service role required' using errcode = '42501';
    end if;
    if p_user_id is null then
        raise exception 'Verified user ID required' using errcode = '22023';
    end if;
    if p_request_id is null then
        raise exception 'Request ID required' using errcode = '22023';
    end if;

    case v_action
        when 'chat' then v_user_limit := 30;
        when 'score' then v_user_limit := 12;
        when 'transcribe' then v_user_limit := 6;
        when 'converse', 'speak', 'assess' then
            v_user_limit := public.sparky_daily_limit_for_user(p_user_id, v_action);
        else
            raise exception 'Unsupported AI action' using errcode = '22023';
    end case;

    if v_action in ('converse', 'speak', 'assess') then
        v_user_window_start := v_day_start;
        v_user_retry := greatest(
            1,
            ceil(extract(epoch from ((v_day_start + interval '1 day') - now())))::integer
        );
    else
        v_user_window_start := v_hour_start;
        v_user_retry := v_hour_retry;
    end if;

    if exists (
        select 1
        from public.ai_usage_events
        where user_id = p_user_id
          and request_id = p_request_id
    ) then
        return query select true, 0;
        return;
    end if;

    select limits.max_requests_per_hour into v_global_limit
    from public.ai_global_request_limits as limits
    where limits.action = v_action;

    if coalesce(v_global_limit, 0) <= 0 then
        return query select false, v_hour_retry;
        return;
    end if;

    if coalesce(v_user_limit, 0) <= 0 then
        return query select false, v_user_retry;
        return;
    end if;

    perform pg_advisory_xact_lock(
        hashtextextended('global:' || v_action || ':' || v_hour_start::text, 0)
    );
    perform pg_advisory_xact_lock(
        hashtextextended(p_user_id::text || ':' || v_action || ':' || v_user_window_start::text, 0)
    );

    if exists (
        select 1
        from public.ai_usage_events
        where user_id = p_user_id
          and request_id = p_request_id
    ) then
        return query select true, 0;
        return;
    end if;

    select count(*) into v_global_used
    from public.ai_usage_events
    where action = v_action
      and status in ('reserved', 'submitted', 'completed')
      and created_at >= v_hour_start;

    if v_global_used >= v_global_limit then
        return query select false, v_hour_retry;
        return;
    end if;

    select count(*) into v_user_used
    from public.ai_usage_events
    where user_id = p_user_id
      and action = v_action
      and status in ('reserved', 'submitted', 'completed')
      and created_at >= v_user_window_start;

    if v_user_used >= v_user_limit then
        return query select false, v_user_retry;
        return;
    end if;

    insert into public.ai_usage_events (user_id, action, request_id, status)
    values (p_user_id, v_action, p_request_id, 'reserved');

    return query select true, 0;
end;
$$;

revoke all on function public.has_active_billing_entitlement_for_user(uuid, text)
    from public, anon, authenticated;
revoke all on function public.sparky_daily_limit_for_user(uuid, text)
    from public, anon, authenticated;
revoke all on function public.sparky_daily_allowance_for_user(uuid, text)
    from public, anon, authenticated;
revoke all on function public.reserve_ai_quota_for_user(uuid, text, uuid)
    from public, anon, authenticated;

grant execute on function public.has_active_billing_entitlement_for_user(uuid, text)
    to service_role;
grant execute on function public.sparky_daily_limit_for_user(uuid, text)
    to service_role;
grant execute on function public.sparky_daily_allowance_for_user(uuid, text)
    to service_role;
grant execute on function public.reserve_ai_quota_for_user(uuid, text, uuid)
    to service_role;

-- ---------------------------------------------------------------------------
-- 5. Correction items may now come from the converse action.
-- ---------------------------------------------------------------------------
alter table public.learner_correction_items
    drop constraint if exists learner_correction_items_source_action_check;
alter table public.learner_correction_items
    drop constraint if exists learner_correction_items_source_action_valid;
alter table public.learner_correction_items
    add constraint learner_correction_items_source_action_valid
    check (source_action in ('score', 'converse'));

-- ---------------------------------------------------------------------------
-- 6. Legal notices for the Sparky tutor. Registered INACTIVE, like LEG-001:
--    the product owner activates them (retiring the previous active version)
--    after approving the text. Until then has_active_user_consent keeps
--    answering for whatever version is currently active.
-- ---------------------------------------------------------------------------
insert into public.legal_document_versions
    (document_key, version, public_url, is_active, change_reference)
values
    ('ai_processing', '2.0.0',
     'https://spark-lingo.vercel.app/legal/ai-notice.html',
     false, 'Sparky tutor (Claude) - awaiting product owner approval'),
    ('voice_processing', '2.0.0',
     'https://spark-lingo.vercel.app/legal/voice-notice.html',
     false, 'Sparky voice (Azure Speech) - awaiting product owner approval')
on conflict (document_key, version) do nothing;
