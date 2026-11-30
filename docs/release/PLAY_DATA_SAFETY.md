# Google Play: Data safety and app content answers (Capacitor app, `mobile/android`)

Updated 2026-11-30. There are two sets of answers. Use the one that matches the build you submit, and re-check it whenever the app gains network features, accounts, payments, analytics or AI. Update `scripts/build_legal.py` in the same change.

Google counts data as collected when it leaves the device, and says data processed only ephemerally still has to be included in the form response ([Play Console Help](https://support.google.com/googleplay/android-developer/answer/10787469)).

## Data safety: builds with Sparky configured

Does the app collect any of the required user data types? **Yes.**

| Data type | When | Purpose | Required? | Notes |
|---|---|---|---|---|
| Email address | Sparky sign-in | Account management | Optional | Supabase |
| User IDs | Sparky sign-in | Account management | Optional | Supabase user ID |
| Other in-app messages | Sparky conversation | App functionality | Optional | Supabase and the AI provider (Groq). Includes up to 40 learned sentences per turn. If the user reports a reply, Supabase also stores that reply and the chosen reason |
| Voice or sound recordings | Holding the microphone | App functionality | Optional | Not stored by us. Sent to the speech-to-text provider or Azure Speech |
| App interactions | Each Sparky turn | Fraud prevention, app functionality | Optional | Usage counters for the daily allowance |

- **Shared with third parties?** Groq (replies and speech-to-text) and Microsoft act for us. Check that each one meets Google's service-provider definition before answering No.
- **Encrypted in transit?** Yes. `scripts/build_web.sh` accepts only https origins, apart from localhost for QA.
- **Deletion:** in-app (Profile → Sparky account → Delete Sparky account) and `/legal/account-deletion.html`.

## Data safety: builds without Sparky configured

Does the app collect any of the required user data types? **No.** The CSP is `connect-src 'self'`, every file is bundled, and progress stays in app storage. Practice → Speaking records with the microphone but keeps the audio in memory on the device, so it is not collected. `android:allowBackup` is `false`, so Android does not copy it to a cloud backup.

## Verify before submitting

1. Capture a network log on a real device. Without Sparky: 0 requests. With Sparky: only the configured Supabase origin.
2. Inspect the merged manifest. Expected permissions: `INTERNET`, `RECORD_AUDIO`, `MODIFY_AUDIO_SETTINGS`.
3. On a device, allow and then deny the microphone prompt. **Not tested yet.**
4. Name the transcription provider (`LEGAL_STT_PROVIDER=... npm run legal`) before activating the `voice_processing` notice.
5. Align the notice version in `legal_document_versions` (migration 019 registers `2.0.0`, inactive) with the version printed on the pages (3.3).
6. Deploy migration `020_sparky_reply_reports.sql`, then send a report from a real build and find it in `sparky_reply_reports`. **Not deployed yet**; tested only against the local stub.
7. Text-to-speech in lessons uses Android's engine. If the user picked an online engine, its provider's terms apply.

## App content

| Item | Answer |
|---|---|
| Target audience | 13+ (general audience). The app is not designed for children: no child-directed characters or styling, and no age field. |
| Ads | No ads |
| Content rating | Education; no content shared between users and no purchases. With Sparky: declare the AI chat feature. Each Sparky reply has an in-app **Report** control with a reason picker (Play's AI-generated content policy expects one). Reports go to `sparky_reply_reports` (migration 020). It does not work until that migration is deployed, and someone must read the reports (see `supabase/README.md`) |
| Government / financial / health features | None |
| Account deletion URL | `https://<production-domain>/legal/account-deletion.html`. Required, because Sparky creates accounts. |
| Privacy policy URL | `https://<production-domain>/legal/privacy.html` |

## Technical requirements

| Requirement | Status |
|---|---|
| Target API level 36 (required for new apps and updates since 31 Aug 2026) | `mobile/android/variables.gradle`: `targetSdkVersion = 36` ✓ |
| Signed Android App Bundle | **Not done.** Needs an upload key in GitHub secrets and a release workflow for `mobile/android` (`./gradlew bundleRelease`). |
| Device testing | **Not done.** Plan target: 0 crashes across 50 scripted sessions on 3 physical devices, and cold start under 2 s on a mid-range phone. |
