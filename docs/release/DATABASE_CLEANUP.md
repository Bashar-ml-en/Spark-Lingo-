# Database clean-up (migration 022)

Migration `supabase/migrations/022_remove_legacy_flutter_schema.sql` removes
the server schema left over from the retired Flutter app. The current web and
Android app keeps courses, progress, XP and streaks on the device, so nothing
calls these tables or functions.

## What is removed, and what stays

| Removed | Rows on Spark Lingo Staging (2 Dec 2026) |
|---|---|
| `languages`, `units`, `lessons`, `flashcards`, `card_reviews` | 0 |
| `exam_definitions`, `exam_level_mappings`, `mock_exams`, `mock_exam_sections`, `user_mock_exam_attempts`, `user_exam_readiness` | 0 |
| `xp_events`, `user_retention_stats`, `lesson_progress` | 11, 8, 1 (test accounts) |
| Functions `award_xp`, `complete_lesson`, `set_daily_goal`, `xp_today` | |
| Old quota functions `reserve_ai_quota` (2), `complete_ai_quota`, `release_ai_quota` (replaced in 011) | |

Kept on purpose:

- `profiles` and the sign-up trigger: every account has a row, and
  `scripts/staging_security_smoke.ts` uses it to prove accounts cannot read
  each other's data.
- The five `billing_*` tables: `sparky_daily_allowance_for_user` checks them
  for premium users.
- Everything Sparky uses: consent, limits and kill switch, usage events, chat
  history, learning notes, reply reports.

Sparky no longer reads `user_exam_readiness` (it was always empty, so the level
was always unknown). The removed course seed (`scripts/seed.sql` and its
generators) wrote into the removed tables.

## Applying it to a hosted project

Only with the owner's approval, and staging first.

1. **Export what will be deleted.** Free projects have no backups. Run this in
   the SQL editor and save the single result cell as a file outside Supabase:

   ```sql
   select jsonb_build_object(
     'exported_at', now(),
     'xp_events', (select coalesce(jsonb_agg(t), '[]') from public.xp_events t),
     'user_retention_stats', (select coalesce(jsonb_agg(t), '[]') from public.user_retention_stats t),
     'lesson_progress', (select coalesce(jsonb_agg(t), '[]') from public.lesson_progress t),
     'counts', (select jsonb_object_agg(r, n) from (values
       ('languages', (select count(*) from public.languages)),
       ('units', (select count(*) from public.units)),
       ('lessons', (select count(*) from public.lessons)),
       ('flashcards', (select count(*) from public.flashcards)),
       ('card_reviews', (select count(*) from public.card_reviews)),
       ('user_exam_readiness', (select count(*) from public.user_exam_readiness)),
       ('user_mock_exam_attempts', (select count(*) from public.user_mock_exam_attempts))
     ) as c(r, n))
   ) as export;
   ```

   If any count is above zero, stop and review: those rows were not expected.
2. **Deploy the `sparky-ai` function** from this change first, so nothing reads
   `user_exam_readiness` when it disappears.
3. **Run the migration** in the SQL editor. It stops with an error, removing
   nothing, if anything unexpected depends on these objects or if something
   Sparky needs is missing.
4. **Record it** so later tooling does not try again:

   ```sql
   insert into supabase_migrations.schema_migrations (version, name)
   values ('022', 'remove_legacy_flutter_schema')
   on conflict (version) do nothing;
   ```

   Migration 021 (consent fix) was also applied by hand and is not recorded
   yet; record it the same way once PR 35 is merged.
5. **Check Sparky**: sign in, send one message, open history.

Undo: the tables can be recreated from migrations 001, 002, 005, 014, 015 and
017, and the exported rows inserted back.
