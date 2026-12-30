# Supabase

The new app's backend (docs/SPEC.md, section 6): sign-in with Google, a
six-digit email code, and Apple on iPhone; and tables with row-level security
for synced progress. The app does not use it yet (docs/STATUS.md).

The old app's functions (`sparky-ai`, `revenuecat-webhook`) and its 21
migrations were removed from the repo on 2026-12-09. That did not change the
live database; clearing or replacing its old tables is a separate step for the
owner.

- `config.toml`: local Supabase settings.
- `migrations/20261213120000_learner_data_v1.sql`: the learner tables (schema
  version 1), one per synced entity, with row-level security: a learner with a real
  (not anonymous) account reads and inserts only their own rows; records are append-only; settings update by
  last write wins. Checked by `test/supabase_migration_test.dart`. Whether
  it is applied to a hosted project is not known from this repo: look in the
  Supabase dashboard (Database, Migrations) before relying on it. Applying it
  is a separate step with the owner's OK.
- `functions/delete-account/`: deletes the signed-in learner's rows in every
  learner table, then the account (the tables also cascade from
  `auth.users`). The app then clears its local database.
- `.env.example`: copy to an ignored `.env` for local function runs. Never
  commit a filled-in `.env`.
