-- Runs against the disposable CI database only. Calls the consent functions as
-- a signed-in learner, which linting and applying migrations never do.
-- Everything is rolled back.
\set ON_ERROR_STOP on
begin;

insert into auth.users (id, email) values ('00000000-0000-4000-8000-000000000021', 'consent-smoke@example.com');
update public.legal_document_versions set is_active = false, retired_at = now() where is_active;
insert into public.legal_document_versions (document_key, version, public_url, is_active, activated_at, change_reference)
values ('ai_processing', 'smoke-1', 'https://example.com/ai', true, now(), 'CI smoke');

select set_config('request.jwt.claims', '{"sub":"00000000-0000-4000-8000-000000000021","role":"authenticated"}', true);
set local role authenticated;

do $$
declare r record;
begin
    select * into r from public.has_active_user_consent('ai_processing');
    if r.has_consent is distinct from false or r.document_version is distinct from 'smoke-1' then
        raise exception 'before accepting: %', r;
    end if;
    perform public.record_user_consent('ai_processing', 'smoke-1');
    select * into r from public.has_active_user_consent('ai_processing');
    if r.has_consent is distinct from true or r.accepted_at is null then
        raise exception 'after accepting: %', r;
    end if;
    perform public.withdraw_user_consent('ai_processing', 'smoke-1');
    select * into r from public.has_active_user_consent('ai_processing');
    if r.has_consent is distinct from false then
        raise exception 'after withdrawing: %', r;
    end if;
    select * into r from public.has_active_user_consent('voice_processing');
    if r.has_consent is distinct from false or r.document_version is not null then
        raise exception 'no active notice: %', r;
    end if;
end
$$;

rollback;
