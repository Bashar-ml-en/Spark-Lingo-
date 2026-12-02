-- Remove the schema left over from the retired Flutter app.
--
-- The web and Android app keep courses, progress, XP and streaks on the
-- device (app/store.js), so these server tables and functions have no caller:
--   * course content: languages, units, lessons, flashcards, card_reviews
--   * exams: exam_definitions, exam_level_mappings, mock_exams,
--     mock_exam_sections, user_mock_exam_attempts, user_exam_readiness
--   * synced progress: xp_events, user_retention_stats, lesson_progress, and
--     award_xp, complete_lesson, set_daily_goal, xp_today
--   * quota RPCs replaced by the *_for_user versions in migration 011
--
-- Kept on purpose:
--   * profiles and its sign-up trigger: every account has a row, and the
--     staging security smoke test uses it to prove accounts cannot read each
--     other's data.
--   * billing tables: sparky_daily_allowance_for_user (019) checks them for
--     premium users.
--
-- Plain DROP (RESTRICT): if anything not listed here still depends on these
-- objects, the migration stops instead of removing it too. Run the data
-- export in docs/release/DATABASE_CLEANUP.md before applying to a hosted
-- project.

drop function if exists public.award_xp(text, integer, text, date);
drop function if exists public.complete_lesson(text, text);
drop function if exists public.set_daily_goal(integer);
drop function if exists public.xp_today(date);
drop function if exists public.reserve_ai_quota(text);
drop function if exists public.reserve_ai_quota(text, uuid);
drop function if exists public.complete_ai_quota(uuid);
drop function if exists public.release_ai_quota(uuid);

-- Children before parents.
drop table if exists public.user_mock_exam_attempts;
drop table if exists public.mock_exam_sections;
drop table if exists public.mock_exams;
drop table if exists public.user_exam_readiness;
drop table if exists public.exam_level_mappings;
drop table if exists public.exam_definitions;
drop table if exists public.card_reviews;
drop table if exists public.flashcards;
drop table if exists public.lessons;
drop table if exists public.units;
drop table if exists public.languages;
drop table if exists public.lesson_progress;
drop table if exists public.xp_events;
drop table if exists public.user_retention_stats;

-- Nothing by these names may remain (for example an overload not listed).
do $$
declare
    leftover text;
begin
    select string_agg(p.proname || '(' || pg_get_function_identity_arguments(p.oid) || ')', ', ')
      into leftover
      from pg_proc p
      join pg_namespace n on n.oid = p.pronamespace
     where n.nspname = 'public'
       and p.proname in ('award_xp', 'complete_lesson', 'set_daily_goal', 'xp_today',
                         'reserve_ai_quota', 'complete_ai_quota', 'release_ai_quota');
    if leftover is not null then
        raise exception 'Legacy functions still present: %', leftover;
    end if;

    -- What Sparky needs must still be here.
    if to_regclass('public.profiles') is null
       or to_regclass('public.ai_usage_events') is null
       or to_regclass('public.billing_entitlements') is null
       or to_regprocedure('public.reserve_ai_quota_for_user(uuid, text, uuid)') is null then
        raise exception 'A table or function Sparky needs is missing';
    end if;
end;
$$;
