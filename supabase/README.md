# Supabase

The new app's backend (docs/SPEC.md, section 6): Apple, Google and email-link
sign-in, and tables with row-level security for synced progress. Its tables
are written in a later stage, from the spec.

The old app's functions (`sparky-ai`, `revenuecat-webhook`) and its 21
migrations were removed from the repo on 2026-12-09. That did not change the
live database; clearing or replacing its old tables is a separate step for the
owner.

- `config.toml`: local Supabase settings.
- `functions/delete-account/`: deletes the signed-in learner's account. The
  spec says to rewrite it for the new tables.
- `.env.example`: copy to an ignored `.env` for local function runs. Never
  commit a filled-in `.env`.
