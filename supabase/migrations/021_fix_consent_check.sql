-- Fix has_active_user_consent (migration 008).
--
-- Its output column document_version has the same name as a column of
-- user_consent_events, so every call failed with 42702 ("column reference
-- is ambiguous") as soon as a notice was active. Columns are now qualified;
-- nothing else changes. Existing grants are kept by "create or replace".

create or replace function public.has_active_user_consent(
    p_document_key text
)
returns table (
    has_consent boolean,
    document_version text,
    accepted_at timestamptz
)
language plpgsql
security definer
set search_path = public
as $$
declare
    v_user_id uuid := auth.uid();
    v_document_key text := lower(btrim(coalesce(p_document_key, '')));
    v_version text;
    v_event_type text;
    v_occurred_at timestamptz;
begin
    if v_user_id is null then
        raise exception 'Authenticated user required' using errcode = '42501';
    end if;
    if v_document_key not in ('analytics', 'ai_processing', 'voice_processing') then
        raise exception 'Unsupported consent document' using errcode = '22023';
    end if;

    select documents.version
    into v_version
    from public.legal_document_versions as documents
    where documents.document_key = v_document_key
      and documents.is_active = true;

    if v_version is null then
        return query select false, null::text, null::timestamptz;
        return;
    end if;

    select events.event_type, events.occurred_at
    into v_event_type, v_occurred_at
    from public.user_consent_events as events
    where events.user_id = v_user_id
      and events.document_key = v_document_key
      and events.document_version = v_version
    order by events.occurred_at desc, events.id desc
    limit 1;

    return query select
        coalesce(v_event_type = 'accepted', false),
        v_version,
        case when v_event_type = 'accepted' then v_occurred_at else null end;
end;
$$;
