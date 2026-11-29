# Google Play: Data safety and app content answers (Capacitor app, `mobile/android`)

These answers match the app as built on 2026-11-29. Re-check them whenever the app gains network features, accounts, payments, analytics or AI, and update `scripts/build_legal.py` at the same time.

## Data safety

| Question | Answer | Why |
|---|---|---|
| Does your app collect or share any of the required user data types? | **No** | All learner data (settings, progress, review schedule, flagged sentences) stays in the app's on-device storage. Google counts data as "collected" only when it is sent off the device, and the APK makes no network requests of its own. It bundles every file and font, and its Content-Security-Policy is `connect-src 'self'`. |
| Is all user data encrypted in transit? | Not applicable (no data is transmitted) | |
| Do you provide a way for users to request that their data is deleted? | Yes, in-app: Profile → Your data → Erase everything. Web page: `/legal/account-deletion.html` | There are no accounts; erasing clears on-device storage |

Things that do not count as collection by the app, and that the privacy policy discloses anyway:
- **Text-to-speech:** Android's TextToSpeech engine runs on the device. If the user has picked an online engine, its provider's terms apply.
- **"View on Tatoeba":** the link opens the browser, and the request goes from the browser to tatoeba.org.

**Verify before submitting:**
1. Capture a network log of a full session on a real device (lesson, review, Explore, Profile, export). It must show 0 requests.
2. Inspect the merged manifest for permissions. Expected: `INTERNET` only, which the Capacitor template adds. Speech recognition is not used inside the Android app.

## App content

| Item | Answer |
|---|---|
| Target audience | 13+ (general audience). The app is not designed for children: no child-directed characters or styling, and no age field. |
| Ads | No ads |
| Content rating | Education; no user-generated content shown to others, no chat, no purchases |
| Government / financial / health features | None |
| Account deletion URL | `https://<production-domain>/legal/account-deletion.html`. Required only if accounts exist; providing it anyway documents that there are none. |
| Privacy policy URL | `https://<production-domain>/legal/privacy.html` |

## Technical requirements

| Requirement | Status |
|---|---|
| Target API level 36 (required for new apps and updates since 31 Aug 2026) | `mobile/android/variables.gradle`: `targetSdkVersion = 36` ✓ |
| Signed Android App Bundle | **Not done.** Needs an upload key in GitHub secrets and a release workflow for `mobile/android` (`./gradlew bundleRelease`). |
| Device testing | **Not done.** Plan target: 0 crashes across 50 scripted sessions on 3 physical devices, and cold start under 2 s on a mid-range phone. |
