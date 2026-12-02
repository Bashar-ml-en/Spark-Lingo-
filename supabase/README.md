# Supabase release runbook

The database schema is defined by ordered migrations. It holds only what
Sparky needs (accounts, consent, limits, chat history, learning notes and
reports) plus the billing tables Sparky's limits check. Course content,
progress, XP and streaks live in the app and on the learner's device;
migration 022 removed the old server copies (see
`docs/release/DATABASE_CLEANUP.md`). There is no seed.

## Local setup

1. Copy `.env.example` to a local, ignored `.env` file and fill in only local
   development secrets.
2. Run `supabase db reset` to apply the migrations.

## Required production setup

Do these from the account owner’s Supabase/OpenAI dashboards; no source change
can safely perform them.

1. Revoke and replace every secret that was previously present in local source
   or bundled app assets. In particular, rotate the OpenAI key and the
   Supabase Management API token before deploying.
2. Set Edge Function secrets:

   ```text
   OPENAI_API_KEY=<new server-only key>
   OPENAI_CHAT_MODEL=<approved pinned chat model>
   OPENAI_TRANSCRIPTION_MODEL=<approved transcription model>
   # https://localhost is the fixed origin of the Android (Capacitor) app.
   ALLOWED_ORIGINS=https://your-production-web-domain.example,https://localhost
   # Optional emergency override; false disables AI without a client release.
   AI_ENABLED=false
   ```

   The hosted runtime supplies `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and
   `SUPABASE_SERVICE_ROLE_KEY`. The service-role key must never be sent to an
   app or web browser.
3. Deploy the database migrations and all reviewed functions (`sparky-ai`,
   `delete-account`, and `revenuecat-webhook`) to staging first. The AI and
   deletion functions require an authenticated user JWT at the gateway and
   validate it again in code. The RevenueCat webhook is the narrowly scoped
   exception: it has gateway JWT verification disabled because RevenueCat is a
   third-party server caller, but rejects every request unless its configured
   authorization value and raw-body HMAC both validate.
4. Configure the same approved web origins, native OAuth callback
   `io.supabase.sparklingo://login-callback`, site URL, email confirmation,
   SMTP, and a production CAPTCHA provider in the hosted Supabase dashboard.
   `config.toml` is a local-development template; it does not alter an
   existing hosted project by itself.
5. Configure backups, point-in-time recovery (where available), database
   network restrictions, spend alerts, and monitoring before public release.

## AI quota and entitlements

`reserve_ai_quota_for_user` records no prompt, response, or audio. It applies
a server-side free-user cap per verified user: 30 chats, 12 scores, and 6
transcriptions per hour. It intentionally does **not** trust
`profiles.is_premium` or any client flag.

Migration `011_server_only_ai_quota_lifecycle.sql` revokes every legacy quota
RPC from `anon`, `authenticated`, and `service_role`; those functions are
retained only for forward-only migration compatibility. Its replacement
lifecycle RPCs are executable only by `service_role` and verify that role in
the function body. The Edge Function independently verifies the learner JWT,
then passes the verified user ID through its hosted service-role client. Never
call these RPCs from Flutter, a browser, or the Data API with a learner token.

The Edge Function creates a short-lived `reserved` row, writes `submitted`
immediately before its only provider fetch helper, and finalizes a valid reply
as `completed`. It can delete only an unmarked `reserved` row after a proven
pre-send failure. A timeout, transport fault, upstream error, malformed reply,
or lost marker result remains counted until hourly expiry or documented
reconciliation. Do not enable AI until this state transition has passed the
staging tests in [`../docs/AI_OPERATIONS.md`](../docs/AI_OPERATIONS.md).

Schedule the service-role-only `purge_ai_usage_events()` function (daily is a
reasonable starting cadence)
with a privacy-approved retention cutoff. At 1M+ MAU, move this ledger to a
partitioned/aggregated design before relying on it for high-volume reporting.

Migration `009_server_billing_entitlements.sql` and the `revenuecat-webhook`
function provide a local, fail-closed entitlement scaffold. They are not
deployment or billing proof. Billing remains disabled until a separate staging
RevenueCat webhook has HMAC/authorization secrets, a narrow environment/app
allow-list, lifecycle tests, account-recovery tests, and explicit approval.
The historical actions (chat, score, transcribe) do **not** grant premium
limits from this ledger. Only the Sparky tutor actions below read the verified
`spark_premium` entitlement (migration 019); do not advertise premium benefits
for any other action.

## Sparky tutor (converse, speak, assess)

Three `sparky-ai` actions back the Sparky tutor. All are `POST
/functions/v1/sparky-ai?action=<name>` and reuse the same sign-in (anonymous
users denied), runtime switch, consent gate, quota reserve/mark/complete/release
lifecycle, CORS allow-list and error envelope
(`{error, code, request_id}`) as the older actions. Provider configuration is
resolved before quota is reserved, so missing secrets fail closed with
`503 configuration_error` and consume nothing.

| Action | Consent document | Provider | Request | Response |
|---|---|---|---|---|
| `converse` | `ai_processing` | Claude (Anthropic SDK, `anthropic.ts`) | JSON `{targetLanguage, messages:[{role,content}] (1-20, last is user), mode: free_chat\|roleplay\|pronunciation, scenario?: cafe\|directions\|meeting\|free, register: formal\|casual, dialect?, knownSentences: string[] (<=40, <=200 chars)}` | JSON `{reply, register, correction: null\|{said, natural, why, error_class}, new_word: null\|{word, gloss}, suggestions: string[] (<=3), allowance: {used, limit, resets_at}\|null}` |
| `speak` | `voice_processing` | Azure Speech neural TTS | JSON `{targetLanguage, text (<=600), register?}` | `audio/mpeg` (24 kHz mono MP3). Allowance in `X-Sparky-Allowance-Used`, `-Limit`, `-Resets-At` headers (exposed to allowed browser origins). |
| `assess` | `voice_processing` | Azure pronunciation assessment (short-audio REST) | multipart `{file: WAV PCM 16 kHz mono 16-bit <=30 s, referenceText (<=600), targetLanguage}` | JSON `{supported:true, source:"azure-pronunciation-assessment", recognized, accuracy, fluency, completeness, prosody\|null, words:[{word, accuracy, error_type}], allowance}`; Filipino returns `{supported:false}` without calling Azure or using allowance. |

Notes:

- `error_class` is always one of `ERROR_CLASSES` in `error_patterns.ts`.
  Corrections feed `record_learner_error_pattern` (rubric `chat`) and
  `record_learner_correction_item` (`source_action = 'converse'`), so they
  appear in the existing `report` action. The learner's own wrong words are
  not stored, only Claude's natural form.
- Claude requests use structured outputs (JSON schema), a cached
  language-agnostic system prompt, `effort: "low"`, and server-side refusal
  fallback (`server-side-fallback-2026-07-01`, `fallbacks: "default"`). A
  refusal after the fallback chain returns `422 tutor_declined` with a friendly
  message; a truncated reply returns `502 invalid_ai_response`.
- Voices (checked against Microsoft's language-support list on 2026-11-29):
  es-ES Elvira, fr-FR Denise, de-DE Katja, it-IT Elsa, pt-BR Francisca,
  ar-SA Zariyah, ja-JP Nanami, zh-CN Xiaoxiao, ko-KR SunHi, ru-RU Svetlana,
  hi-IN Swara, th-TH Premwadee, ms-MY Yasmin, fil-PH Blessica, en-US Jenny
  (all `*Neural`). Pronunciation assessment covers 14 of the 15 locales (no
  fil-PH). Prosody is scored only for en-US, the only locale Microsoft
  documents for it; other locales return `prosody: null`.
- Other errors: `400 unsupported_language`, `400 invalid_audio`,
  `422 no_speech_recognized`, `429 quota_exceeded` (with `Retry-After` to the
  next UTC midnight).

Secrets (hosted Edge Function secrets, never in a client build):

| Secret | Used by | Notes |
|---|---|---|
| `ANTHROPIC_API_KEY` | converse | Required. |
| `ANTHROPIC_CHAT_MODEL` | converse | Required, no default. Recommended: `claude-opus-5-5`. |
| `AZURE_SPEECH_KEY` | speak, assess | Required. |
| `AZURE_SPEECH_REGION` | speak, assess | Plain region token, e.g. `westeurope`. |

`AI_PROVIDER=anthropic` is rejected on purpose: Claude is only used by
`converse`, never through the OpenAI-compatible chat/score/transcribe path,
whose STT routing (`AI_STT_PROVIDER`) is unchanged.

Daily allowance (migration `019_sparky_daily_allowance.sql`, UTC day):

| Action | Free | Premium (`spark_premium`) | Override columns on `ai_runtime_controls` |
|---|---|---|---|
| converse | 15 | 200 | `converse_free_daily`, `converse_premium_daily` |
| speak | 30 | 400 | `speak_free_daily`, `speak_premium_daily` |
| assess | 10 | 100 | `assess_free_daily`, `assess_premium_daily` |

NULL override = default. Premium uses `has_active_billing_entitlement_for_user`,
a service-role-only twin of `has_active_billing_entitlement` that takes the
verified user ID (the original reads `auth.uid()`, which is empty inside the
service-role quota RPCs). The hourly global ceiling still applies and is
seeded at 0 for the three new actions, so traffic stays off until an operator
runs, for example:

```sql
select * from public.set_ai_global_request_ceiling('converse', 500, 'CHG-123');
select * from public.set_ai_global_request_ceiling('speak', 1000, 'CHG-123');
select * from public.set_ai_global_request_ceiling('assess', 300, 'CHG-123');
```

Migration 019 also registers `ai_processing` and `voice_processing` version
`2.0.0` (`/legal/ai-notice.html`, `/legal/voice-notice.html` on the hosted
site) as **inactive** rows. Activating them (and retiring the current active
version) is a product-owner step after the notice text is approved; until
then the consent gate keeps using the active version.

The function's `deno.json` sets `nodeModulesDir: "none"` so the pinned
`npm:@anthropic-ai/sdk` import resolves from the Deno cache even though the
repository root has a `package.json`; run local checks with
`deno check --node-modules-dir=none` from the repo root.

## Reports of Sparky replies

Migration `020_sparky_reply_reports.sql` backs the in-app **Report** control.
The client calls `POST /rest/v1/rpc/report_sparky_reply` with
`{p_language_code, p_reason, p_content}` as a signed-in, non-anonymous user and
gets one row: `{status: recorded|already_reported|rate_limited,
retry_after_seconds}`. The limit is 20 reports per learner in 24 hours, and the
same reply is stored once per learner. Learners cannot read or change the table;
account deletion cascades to it. Deploy the migration before a client build that
shows the control, otherwise reports fail with a plain error.

Nothing notifies an operator yet, so check the queue regularly (SQL editor):

```sql
select id, created_at, language_code, reason, content
from public.sparky_reply_reports
where reviewed_at is null order by created_at;

update public.sparky_reply_reports set reviewed_at = now() where id = '<report id>';
```

`content` comes from the learner's device; compare it with `ai_chat_messages`
before acting on it.

## AI runtime control and operational telemetry

Migration `007_ai_runtime_controls.sql` starts AI disabled and provides a
service-role-only, audited database kill switch. Apply it before deploying the
current `sparky-ai` function. The function also accepts an optional
`AI_ENABLED=false` Edge Function environment override. Both controls stop work
before quota reservation or an OpenAI call. See
[`../docs/AI_OPERATIONS.md`](../docs/AI_OPERATIONS.md) for the approved
toggle procedure, JSON log allow-list, verification cases, and the external
monitoring/abuse-control evidence required before enabling AI.

## Account deletion

`delete-account` requires `POST` with an authenticated bearer token and the
exact JSON confirmation `{ "confirmation": "DELETE" }`. It derives the user
only from the verified token and permanently deletes that Supabase Auth user;
the schema’s foreign keys cascade to the app’s user-owned tables.

The app includes a deliberate typed-confirmation UI. Deletion from Supabase
does not automatically erase records in external providers such as RevenueCat,
Firebase, email/support systems, analytics, backups, or legal-retention stores.
Add and test those provider-specific deletion workflows before representing
full deletion to users.

