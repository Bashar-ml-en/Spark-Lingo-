# Spark Lingo external configuration matrix

This document records configuration by environment without storing secret
values. The accountable owner attaches a dashboard screenshot, change record,
or audit evidence for each completed cell.

| Service | Development | Staging | Production | Owner | Required evidence |
| --- | --- | --- | --- | --- | --- |
| Supabase | Separate local project/container | Separate hosted project | Separate hosted project | Platform | Project IDs, access roles, migration/function history, RLS test report |
| OpenAI | Non-production project/key | Separate project/key/budget | Separate project/key/budget | AI/platform | Project identity, approved models, budget notifications, data controls, alert route |
| Firebase | Development project | Staging project | Production project | Mobile/platform | App registration, API restrictions, consent setting, Crashlytics/analytics evidence |
| RevenueCat | Sandbox products | Sandbox/staging webhook | Production products/webhook | Billing | Entitlement ID, webhook auth, lifecycle test report |
| Apple | Development signing/TestFlight | TestFlight build | App Store release | Mobile release | Signing access review, privacy labels, review notes, build evidence |
| Google Play | Internal test track | Closed test track | Production track | Mobile release | Signing access review, Data Safety, external deletion URL, staged rollout settings |
| Web/DNS | Local only | Staging HTTPS host | Production HTTPS host | Web/platform | Domain ownership, TLS, CSP/security headers, allowed origins |
| WAF/CAPTCHA | Optional local bypass | Enabled/tested | Enabled/enforced | Security/platform | Rules, rate limits, bot test, alert route |
| Support/status | Test inbox | Staging test route | Public support/status route | Support owner | Contact URL, escalation SLA, incident template |

## Non-negotiable separation rules

1. A staging service must not use production credentials, customer data, store
   products, or unrestricted spend budgets.
2. Each environment has its own approved origin list, callback URLs, API keys,
   Firebase app IDs, RevenueCat webhook configuration, and AI project/key.
3. Production access uses least privilege and named human/service identities.
4. Secret values remain in the approved secret manager or protected CI; this
   repository records only secret names and configuration evidence.
5. Production changes require the release-manager approval recorded in
   `RELEASE_TRACKER.md`.

## Required production secret names

| Scope | Secret/configuration name | Notes |
| --- | --- | --- |
| Edge AI | `AI_PROVIDER` | Optional. Unset/`openai` (default), `dashscope`, or `openai_compatible`. Unknown values fail closed |
| Edge AI | `OPENAI_API_KEY` | Server-only; rotate immediately if exposure is suspected. Used when `AI_PROVIDER` is unset/`openai` |
| Edge AI | `OPENAI_CHAT_MODEL` | Approved pinned model name |
| Edge AI | `OPENAI_TRANSCRIPTION_MODEL` | Approved pinned transcription model name |
| Edge AI | `DASHSCOPE_API_KEY` / `DASHSCOPE_CHAT_MODEL` / `DASHSCOPE_TRANSCRIPTION_MODEL` | Server-only key + approved pinned models for Qwen via DashScope OpenAI-compatible mode (`AI_PROVIDER=dashscope`) |
| Edge AI | `AI_PROVIDER_BASE_URL` | Optional override of the provider API root (e.g. DashScope China region, or the required root for `openai_compatible`). HTTPS only except loopback http |
| Edge AI | `AI_PROVIDER_API_KEY` / `AI_PROVIDER_CHAT_MODEL` / `AI_PROVIDER_TRANSCRIPTION_MODEL` | Server-only key + pinned models for a self-hosted OpenAI-compatible server (vLLM/Ollama/Speaches) when `AI_PROVIDER=openai_compatible` |
| Edge AI | `AI_STT_PROVIDER` | Optional. `openai_compatible` routes only transcription to a dedicated self-hosted STT server (e.g. faster-whisper/Speaches); chat stays on the primary provider. Unknown values fail closed |
| Edge AI | `AI_STT_BASE_URL` / `AI_STT_MODEL` / `AI_STT_API_KEY` | Required base URL + pinned faster-whisper model name for the STT override; key optional for unauthenticated local servers |
| Edge/Web | `ALLOWED_ORIGINS` | Exact deployed HTTPS origins, plus `https://localhost` for the Android (Capacitor) app |
| Edge AI | `AI_ENABLED` | Emergency environment override; use `false` to block AI |
| Edge AI | `ALLOW_ANONYMOUS_AI` | Keep false unless a security-reviewed CAPTCHA/WAF exception exists |
| Deletion | Platform-provided `SUPABASE_SERVICE_ROLE_KEY` | Hosted Edge runtime only; do not manually configure, copy, or bundle it |
| Billing webhook | `BILLING_WEBHOOK_ENABLED` | Keep false until reviewed staging lifecycle tests pass |
| Billing webhook | `REVENUECAT_WEBHOOK_AUTHORIZATION` / `REVENUECAT_WEBHOOK_SIGNING_SECRET` | Server-only raw-body authorization/HMAC verification |
| Billing webhook | `REVENUECAT_ALLOWED_APP_IDS` / `REVENUECAT_ALLOWED_ENTITLEMENT_IDS` / `REVENUECAT_ALLOWED_ENVIRONMENTS` | Exact allow-lists, never wildcard values |
| Mobile build | RevenueCat public SDK key | Build-time public SDK value, not a RevenueCat secret API key |
| Mobile legal | Terms/Privacy/support/deletion URLs | Public HTTPS values, reviewed by legal/support |
| Mobile legal | `ANALYTICS_NOTICE_*` / `AI_AND_VOICE_NOTICE_*` | Approved public notice URLs and immutable versions; must match the server registry |

## Required production runtime controls

- AI enabled/disabled control and audit record.
- Per-user and global AI quota/budget limits.
- CAPTCHA and WAF rate/bot controls.
- Alert routes for security, spend, availability, payment, and deletion failures.
- Backup/PITR and tested restore procedure.
- Explicit rollout pause/rollback authority.
