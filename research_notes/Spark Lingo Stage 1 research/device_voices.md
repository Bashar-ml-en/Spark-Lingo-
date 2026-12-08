# On-device TTS voices and speech recognition per language (Android, iOS, web)

All sources retrieved 2026-12-07 unless noted. "Not verified" means no primary source was found; do not treat it as yes or no. "(snippet only)" marks a source seen only as a search-result summary, not read in full.

Legend: **Y** = yes per vendor source, **N** = not listed in the vendor source, **P** = partial (only a regional variant, beta, or sources conflict), **?** = not verified.

## Per-language matrix

### Takeaway
All 28 languages have a system TTS voice on at least one platform, but the gaps differ by platform:
- **Android:** Google's official TTS list has Filipino, Swahili and Urdu but not Hebrew or Persian. Readium's device data still shows Google Hebrew voices, with offline (`-local`) variants.
- **iOS:** Hebrew and Persian (Farsi) are covered. Filipino/Tagalog, Swahili and Urdu have no voice at all.
- **Both:** Bengali has a voice on both platforms.

On iOS, every language that has a voice also has an "enhanced" variant. Only 11 languages have a "premium" voice: ar, de, en, fr, hi, it, ja, ko, pl, sv, zh.

For speech recognition:
- **iOS on-device dictation** leaves out Hindi, Polish, Ukrainian, Greek and Indonesian; those work only online.
- **iOS has no recognition at all** for Tagalog, Bengali, Swahili, Persian and Urdu.
- **Android:** no vendor publishes a per-language on-device list, so it must be checked at runtime.

### Matrix

| Code | Android Google TTS (official list) | Android offline voice (Readium `-local` IDs) | iOS system voice | iOS enhanced voice (Readium "normal") | iOS premium voice (Readium "high") | Android on-device ASR (ML Kit proxy) | iOS dictation / SFSpeech (server) | iOS on-device dictation | Chrome desktop Google voice (online only) |
|---|---|---|---|---|---|---|---|---|---|
| ar | Y | Y | P (Readium: Majed, Laila, Tarik, Mariam; Apple's VoiceOver/Live Speech list omits Arabic) | Y | Y (Majed) | P (Advanced only, beta) | Y (SA, AE) | Y | N |
| de | Y | Y | Y | Y | Y (Anna, Petra) | P (Basic beta) | Y | Y | Y |
| en | Y | Y | Y | Y | Y (Ava, Zoe, Serena, Jamie, Karen, Isha, etc.) | Y (Basic en-US) | Y | Y | Y |
| es | Y (ES, US) | Y | Y | Y | N | P (Basic beta) | Y | Y | Y |
| fr | Y | Y | Y | Y | Y (Audrey, Amélie fr-CA) | P (Basic beta) | Y | Y | Y |
| hi | Y | Y | Y | Y | Y (Kiyara) | P (Basic beta) | Y | **N** | Y |
| it | Y | Y | Y | Y | Y (Federica, Emma) | P (Basic beta) | Y | Y | Y |
| ja | Y | Y | Y | Y | Y (Hattori) | P (Basic beta) | Y | Y | Y |
| ko | Y | Y | Y | Y | Y (Yuna, Jian) | P (Basic beta) | Y | Y | Y |
| ms | Y | Y | Y (Amira) | Y | N | ? | Y | Y | N |
| pt | Y (BR, PT) | Y | Y | Y | N | P (Basic pt-BR beta) | Y | P (pt-BR only) | P (pt-BR) |
| ru | Y | Y | Y | Y | N | P (Basic beta) | Y | Y | Y |
| th | Y | Y | Y (Kanya, Narisa) | Y | N | P (Advanced only) | Y | Y | N |
| tl / fil | Y (Filipino) | ? (no Readium file) | **N** | N | N | ? | **N** | N | N |
| zh (cmn) | Y (CN, TW) | Y | Y | Y | Y (Lilian, Lili, Yue, Han, Meijia) | P (Basic beta) | Y | P (CN mainland only) | Y |
| tr | Y | Y | Y (Yelda, Cem) | Y | N | P (Basic beta) | Y | Y | N |
| id | Y | Y | Y (Damayanti) | Y | N | P (Advanced beta) | Y | **N** (only English (Indonesia)) | Y |
| nl | Y (BE, NL) | Y | Y | Y | N | P (Advanced beta) | Y | Y | Y |
| vi | Y | Y | Y (Linh) | Y | N | P (Basic beta) | Y | Y | N |
| pl | Y | Y | Y | Y | Y (Ewa) | P (Basic beta) | Y | **N** | Y |
| uk | Y | Y | Y (Lesya) | Y | N | ? | Y | **N** | N |
| bn | Y (BD, IN) | Y | Y (Piya, bn-IN only) | Y | N | ? | **N** | N | N |
| sw | Y (Kenya) | ? (no Readium file) | **N** | N | N | ? | **N** | N | N |
| sv | Y | Y | Y | Y | Y (Alva) | P (Advanced beta) | Y | Y | N |
| el | Y | Y | Y (Melina, Nikos) | Y | N | ? | Y | **N** | N |
| he | **N** | **P** (Readium lists Google he-IL voices with `-local` IDs; conflicts with Google's list) | Y (Carmit) | Y | N | ? | Y | Y | N |
| fa | **N** | N (no Android voice in Readium) | Y (Dariush; "Farsi") | Y | N | ? | **N** | N | N |
| ur | Y (Pakistan) | ? (no Readium file) | **N** | N | N | ? | **N** | N | N |

**Safari (iOS/macOS):** Safari's Web Speech uses the OS voices, so the iOS columns are the ceiling. WebKit has shipped bugs where `getVoices()` hides installed voices, so the web build can expose fewer voices than native (see findings). **Chrome on Android:** uses Google TTS, but returns an unfiltered list and silently falls back to English when a voice pack is not installed.

Column sources:
- **Android TTS:** Google's TalkBack TTS list.
- **Android offline:** Readium `nativeID` fields.
- **iOS voice, enhanced and premium:** Readium JSON with `os: iOS`, where Readium defines low = compact, normal = enhanced and high = premium. Cross-checked against Apple's VoiceOver/Live Speech list.
- **iOS dictation and on-device:** Apple's feature-availability page, read from the raw HTML.
- **Android ASR:** ML Kit GenAI Speech Recognition locales, a proxy only (see below).
- **Chrome desktop:** Readium voices tagged `ChromeDesktop`.

### Cited Findings
- Google's Android list ("The Google Text-to-speech languages that TalkBack currently supports") includes:
  - Arabic, Bangla (Bangladesh and India), Chinese (China and Taiwan), Dutch (BE and NL), English, French (CA and FR), German
  - Filipino (Philippines), Greek, Hindi, Indonesian, Italian, Japanese, Korean, Malay (Malaysia)
  - Polish, Portuguese (BR and PT), Russian, Spanish (Spain and US), Swahili (Kenya), Swedish
  - Thai, Turkish, Ukrainian, Urdu (Pakistan), Vietnamese

  **Hebrew and Persian/Farsi are absent.** This was confirmed by grepping the raw HTML: Hebrew, Persian and Farsi were not found; Filipino, Swahili, Urdu and Bangla were. The page says "Some devices may not support all languages in all regions." It says nothing about offline use. — [Google Accessibility Help, Languages supported by TalkBack](https://support.google.com/accessibility/android/answer/11101402?hl=en)
- Speech Services by Google lets users "Install voice data" per language from Settings. The visible text says nothing about offline use. — [Google Accessibility Help, Text-to-speech output](https://support.google.com/accessibility/android/answer/6006983?hl=en)
- Readium's JSON gives every Android Google voice paired IDs, for example `tr-tr-x-cfs-network` and `tr-tr-x-cfs-local`. This holds for all 25 Readium files checked, including he (`he-il-x-heb-local`, `-hec-`, `-hed-`, `-hee-`). Persian (fa) has no Android voice. — [readium/speech json](https://github.com/readium/speech/tree/main/json)
- Readium's notes on Android:
  - "Most Android voices offer offline and online variants".
  - Only the system language and some popular languages are preloaded; other voices must be downloaded in system settings.
  - Chrome on Android "doesn't return the list of voices available to the users", so languages that need a voice pack still show up.

  — [Readium WebSpeech.md](https://github.com/readium/speech/blob/main/docs/WebSpeech.md)
- Readium's notes on Chrome desktop:
  - Chrome desktop ships 19 high-quality voices across 15 languages, and "All of these voices require online access".
  - These voices have a bug with utterances longer than 14 seconds.

  — [Readium WebSpeech.md](https://github.com/readium/speech/blob/main/docs/WebSpeech.md)
- Readium quality mapping for Apple voices: `compact`/`super-compact` = "low", `enhanced` = "normal", `premium` = "high". — [Readium VoiceManagement.md](https://github.com/readium/speech/blob/main/docs/VoiceManagement.md)
- Readium iOS voices include:
  - ar: Majed (low/normal/high, preloaded), Laila, Tarik, Mariam
  - bn: Piya (bn-IN, low/normal)
  - fa: Dariush (low/normal)
  - he: Carmit
  - id: Damayanti
  - ms: Amira
  - uk: Lesya
  - vi: Linh
  - tr: Yelda and Cem
  - el: Melina and Nikos
  - th: Kanya and Narisa

  Readium has **no JSON file for ur, sw or tl**. — [readium/speech json](https://github.com/readium/speech/tree/main/json)
- Readium Chrome-desktop Google voices exist for cmn, de, en, es, fr, hi, id, it, ja, ko, nl, pl, pt-BR and ru. There are none for ar, bn, el, fa, he, ms, sv, th, tr, uk or vi. — [readium/speech json](https://github.com/readium/speech/tree/main/json)
- Apple's "VoiceOver, Live Speech, Read & Speak" list, from the raw HTML:
  - It includes Bengali (India), Farsi, Greek, Hebrew (Israel), Hindi, Indonesian, Malay, Thai, Turkish, Ukrainian, Vietnamese, Polish, Swedish, Dutch, Japanese, Korean, Mandarin (CN and TW), Russian, Portuguese (BR and PT), Spanish, French, German, Italian and English.
  - **It has no Filipino/Tagalog, Swahili or Urdu, and also no Arabic.**

  — [Apple iOS Feature Availability](https://www.apple.com/ios/feature-availability/)
- Apple "Dictation" (QuickType), from the raw HTML:
  - It includes Arabic (Saudi Arabia, UAE), Greek, Hebrew, Hindi, Indonesian, Malay, Polish, Thai, Turkish, Ukrainian and Vietnamese.
  - **It has no Filipino, Bengali, Swahili, Urdu or Persian.** Only English (Philippines) appears.

  — [Apple iOS Feature Availability](https://www.apple.com/ios/feature-availability/)
- Apple "On-Device and Modeless Dictation", from the raw HTML:
  - It includes Arabic, Dutch, English, French, German, Hebrew, Italian, Japanese, Korean, Malay, Mandarin (China mainland), Portuguese (Brazil), Russian, Spanish, Swedish, Thai, Turkish and Vietnamese.
  - **Greek, Hindi, Polish, Ukrainian and Indonesian are absent.** Only English (Indonesia) appears.

  — [Apple iOS Feature Availability](https://www.apple.com/ios/feature-availability/)
- Apple's Siri Neural Text-to-Speech Voice is listed by country (e.g. Malaysia, Thailand, Vietnam, Russia). None of the Arabic-speaking countries, Israel, Philippines, Kenya, Pakistan or Iran appear. — [Apple iOS Feature Availability](https://www.apple.com/ios/feature-availability/)
- flutter_tts GitHub issue #630 (open, 2026-04-25): "iOS language support issue: bn-BD not available, fallback behavior confusion". This is consistent with iOS having only a bn-IN voice. — [flutter_tts issue 630](https://github.com/dlutton/flutter_tts/issues/630) (title via GitHub API)
- ML Kit GenAI Speech Recognition is "offered in alpha, and is not subject to any SLA or deprecation policy". Its locales:
  - **Basic** (on-device model, API 31+): en-US, plus cmn-Hans-CN, cmn-Hant-TW, de-DE, es-ES, fr-FR, hi-IN, it-IT, ja-JP, ko-KR, pl-PL, pt-BR, ru-RU, tr-TR and vi-VN, all beta.
  - **Advanced** (Pixel 10/11 and devices with Gemini Nano): adds ar-SA, da-DK, id-ID, nl-NL, sv-SE, th-TH and pt-PT, some of them beta.

  — [ML Kit GenAI Speech Recognition](https://developers.google.com/ml-kit/genai/speech-recognition/android)
- Android's `createOnDeviceSpeechRecognizer` reports supported, installed and pending languages through `RecognitionSupport`. Downloads go through `triggerModelDownload`, and unsupported languages raise `ERROR_LANGUAGE_NOT_SUPPORTED`. — [Android RecognitionSupport](https://developer.android.com/reference/android/speech/RecognitionSupport); [Android SpeechRecognizer](https://developer.android.com/reference/android/speech/SpeechRecognizer) (snippet only)
- Apple SFSpeechRecognizer:
  - It "supports the same locales that are supported by the keyboard's dictation feature".
  - Some locales need an Internet connection.
  - `supportsOnDeviceRecognition` is a per-recognizer flag.

  — [Apple SFSpeechRecognizer](https://developer.apple.com/documentation/speech/sfspeechrecognizer) (snippet only; the direct fetch timed out)
- Safari/WebKit has had bugs where `getVoices()` hides installed voices: Kyoko ja-JP has been missing since iOS 16.0.2, and Web Speech voices went missing in Safari since iOS 18. — [WebKit Bugzilla 250665](https://bugs.webkit.org/show_bug.cgi?id=250665); [Apple Developer Forums 764438](https://developer.apple.com/forums/thread/764438) (both snippet only)

### Inferences
- **Platform-asymmetric languages:**

  | Language | Android | iOS |
  |---|---|---|
  | Tagalog/Filipino | voice | nothing |
  | Swahili | voice | nothing |
  | Urdu | voice | nothing |
  | Persian | no Google voice | voice |
  | Hebrew | officially absent from Google's list, but Readium device data shows Google he-IL voices with offline IDs | voice |

  For Hebrew on Android, treat it as "likely available, verify on device".
- **Offline speaking exercises (ASR):**
  - **Realistic on both platforms:** ar, de, en, es, fr, it, ja, ko, pt-BR, ru, zh, tr, vi, nl, sv, th, plus ms and he on iOS. Android still needs a runtime check for all of these.
  - **Network needed on iOS:** hi, pl, uk, el and id.
  - **No recognition on iOS at all:** tl, bn, sw, fa and ur.
- **iOS voices are local once installed.** Readium's "preloaded" flag suggests a compact voice ships by default. Not verified from an Apple primary source.

### Gaps
- **Android offline TTS:** Google publishes no per-language local/offline list. The Readium `-local` IDs are a cross-check, not a vendor statement. Device testing is needed: `getVoices` returns `network_required` per voice.
- **Android on-device ASR:** there is no official per-language list for the platform `SpeechRecognizer` or Google speech services. ML Kit is a different API, used here only as a proxy. No official list of Gboard offline voice-typing languages was found.
- **Arabic on iOS:** Apple's VoiceOver/Live Speech list omits Arabic, yet Readium lists iOS Arabic voices and Apple lists Arabic for Siri and on-device dictation. Unresolved.
- **Apple's own per-language enhanced/premium list:** not published. There appears to be no API to list downloadable-but-not-downloaded voices ([Apple forum 758460](https://developer.apple.com/forums/thread/758460), snippet only).
- **Other engines:** Samsung TTS and other OEM engines were not researched.

## Voice quality notes

### Takeaway
On Android, Google ships "Natural" (neural) voices for most listed languages, each with offline and online variants. On iOS, enhanced voices exist for every covered language, while premium voices exist for only 11 languages: ar, de, en, fr, hi, it, ja, ko, pl, sv, zh. Spanish and Portuguese, both high-demand, have no premium iOS voice in Readium.

### Cited Findings
- Google upgraded all 421 Android TTS voices in 67 languages in 2022 (64-bit devices). — [Android Developers Blog, Sept 2022](https://android-developers.googleblog.com/2022/09/listen-to-our-major-text-to-speech-upgrades-for-64-bit-devices.html) (via languages_to_add.md, fetched 2026-12-06)
- Readium says Android voices are "on par quality-wise with what Apple offers in terms of downloadable voices". Some have first-utterance latency of "up to a minute". — [Readium WebSpeech.md](https://github.com/readium/speech/blob/main/docs/WebSpeech.md)
- Readium iOS premium ("high") voices:
  - ar: Majed
  - de: Anna, Petra
  - en: Ava, Zoe, Serena, Jamie, Matilda, Karen, Lee, Isha, Aman, Tara, Alex
  - fr: Audrey, Amélie
  - hi: Kiyara
  - it: Federica, Emma
  - ja: Hattori
  - ko: Yuna, Jian
  - pl: Ewa
  - sv: Alva
  - zh: Lilian, Lili, Yue, Han, Panpan, Meijia

  — [readium/speech json](https://github.com/readium/speech/tree/main/json)

### Inferences
- Enhanced and premium iOS voices have to be downloaded by the user in Settings. The app cannot trigger that download, so onboarding should point users to it.

### Gaps
- No listening tests or MOS scores per language were found on either platform.

## flutter_tts / speech_to_text known issues

### Takeaway
- **flutter_tts:** `isLanguageInstalled` and `areLanguagesInstalled` are Android-only. On iOS the app must inspect `getVoices` (quality, identifier) instead.
- **Android 11+:** both plugins need `<queries>` entries.
- **speech_to_text:** has an `onDevice` option, but it is undocumented. Open issues report it failing offline on iOS and Android.

### Cited Findings
- flutter_tts 4.2.5 (published about 11 months ago):
  - Platforms: Android, iOS, macOS, Web and Windows.
  - Android 11 targets need the `android.intent.action.TTS_SERVICE` intent in `<queries>`.
  - `isLanguageInstalled`, `areLanguagesInstalled`, `getEngines` and `getDefaultVoice` are Android-only.
  - `isLanguageAvailable` works on Android, iOS, Web and macOS.
  - `getVoices` returns `quality`, `gender` and `identifier` on iOS/macOS, and `quality`, `latency`, `network_required` and `features` on Android.
  - On iOS a voice can be set by `identifier`.

  — [pub.dev flutter_tts](https://pub.dev/packages/flutter_tts)
- Open flutter_tts issues (titles via GitHub search API):
  - [#491](https://github.com/dlutton/flutter_tts/issues/491) "[iOS] New language added to device is not available to flutter_tts getLanguages" (2024-04-27)
  - [#630](https://github.com/dlutton/flutter_tts/issues/630) "iOS language support issue: bn-BD not available" (2026-04-25)
  - [#649](https://github.com/dlutton/flutter_tts/issues/649) "Don't trap on an unknown AVSpeechSynthesisVoiceGender" (2026-08-12)
  - [#598](https://github.com/dlutton/flutter_tts/issues/598) null `Voice.getName()` crash on Android (2025-07-16)
  - [#368](https://github.com/dlutton/flutter_tts/issues/368) "Text to speech not working on iOS in the background" (2023)
  - [#171](https://github.com/dlutton/flutter_tts/issues/171) "Check if language package is installed on Android" (closed 2020; origin of `isLanguageInstalled`)
- `AVSpeechSynthesisVoice.speechVoices()` can list voices that are unavailable after an iOS upgrade. — [Apple forum 735893](https://developer.apple.com/forums/thread/735893) (snippet only)
- speech_to_text 7.5.0 (published about 2 months ago; prerelease 7.6.0-beta.4):
  - SDK 30+ targets need a `<queries>` intent for `android.speech.RecognitionService`.
  - Android has "a very short timeout when the speaker pauses", which cannot be changed.
  - Android beeps on start and stop.
  - Continuous recognition is not supported.
  - The last word can be lost on Android.
  - iOS needs `NSSpeechRecognitionUsageDescription` and `NSMicrophoneUsageDescription`, and has a one-minute audio limit.
  - Some Android devices need the Google app enabled with microphone permission.
  - Web: no support in Brave or in Firefox on Linux.

  — [pub.dev speech_to_text](https://pub.dev/packages/speech_to_text)
- `SpeechListenOptions` has `onDevice` (default false), `partialResults` (default true) and `autoPunctuation` (default false). `onDevice` has no prose documentation. — [SpeechListenOptions](https://pub.dev/documentation/speech_to_text/latest/speech_to_text/SpeechListenOptions-class.html)
- Open speech_to_text issues on on-device use (titles via GitHub search API):
  - [#643](https://github.com/csdcorp/speech_to_text/issues/643) "Unable to get speech recognition to work offline on iOS" (2025-11-04)
  - [#654](https://github.com/csdcorp/speech_to_text/issues/654) "On device=true leads to … 'Not enough available inputs.' on very first listen" (2026-02-20)
  - [#688](https://github.com/csdcorp/speech_to_text/issues/688) "Android: on-device recognizer ends a stopped session with an empty final" (2026-11-23)
  - [#349](https://github.com/csdcorp/speech_to_text/issues/349) "Offline mode doesn't seems to work on Android" (2022)
  - [#656](https://github.com/csdcorp/speech_to_text/issues/656) Android listens only about 12 seconds (2026-02-27)

### Inferences
- Build the language list for speaking exercises at runtime:
  - speech_to_text: `locales()`, plus a test listen with `onDevice: true`.
  - flutter_tts on Android: `getVoices` with `network_required`.
  - flutter_tts on iOS: `getVoices` with `quality`.
- Do not rely on a static table. The open issues mean offline speech recognition needs device testing before the app promises it.

### Gaps
- Only issue titles were read, not the issue bodies or comments; the WebFetch of GitHub issue pages timed out. Whether `onDevice` maps to iOS `requiresOnDeviceRecognition` was not checked in source.

## Fallback open neural TTS (licences)

### Takeaway
Piper's current `voices.json` (190 voices) covers far more than the old VOICES.md, including he, bn, th, ja, ko, ur and id. Permissive voices exist for the key iOS gaps:
- **Urdu:** `ur_PK-fasih` and `ur_PK-aegis_female`, both MIT.
- **Swahili:** `sw_CD-lanfrica`, dataset licence "See URL", unverified.

Coverage holes and licence problems:
- **Tagalog and Malay:** no open voice was found in Piper or sherpa-onnx.
- **Non-commercial only:** Thai (tsync2), Japanese (hi_fi_captain), Korean (kss), Hindi (pratham, priyamvada) and Turkish (dfki) are CC BY-NC(-SA). MMS-TTS is CC BY-NC 4.0. All of these are unusable in a paid app.

### Cited Findings
- **Piper voice coverage:**
  - The old VOICES.md lacks ja, ko, ms, th, tl, id, bn, he and ur. — [rhasspy/piper VOICES.md](https://raw.githubusercontent.com/rhasspy/piper/master/VOICES.md)
  - The current `voices.json` lists ar_JO-clartts, bn_BD-google, he_IL-saspeech, hi_IN-rohan, id_ID-news_tts, ja_JP-hi_fi_captain, ko_KR-kss, sv_SE-alma, th_TH-tsync2, ur_PK-aegis_female and ur_PK-fasih, plus the older voices. It has **no ms, tl or fil voice**. — [rhasspy/piper-voices voices.json](https://huggingface.co/rhasspy/piper-voices/resolve/main/voices.json)
- **Per-voice MODEL_CARD licences** (paths under [rhasspy/piper-voices](https://huggingface.co/rhasspy/piper-voices)):
  - **CC0:**
    - de_DE thorsten; es_ES davefx; it_IT paola
    - pt_BR faber; pt_PT tugão; nl_NL pim
    - pl_PL gosia, darkman; ru_RU dmitri; sv_SE nst; uk_UA ukrainian_tts
    - el_GR rapunzelina; fa_IR amir, ganji
  - **CC BY 4.0:** vi_VN vais1000; fr_FR siwis; ar_JO clartts (Classical Arabic audiobook style, full case endings); sv_SE alma
  - **CC BY-SA 4.0:** bn_BD google (OpenSLR 37)
  - **MIT:** ur_PK fasih, ur_PK aegis_female
  - **Apache-2.0:** es_MX claude
  - **Non-commercial:** tr_TR dfki (CC BY-NC-SA 4.0); hi_IN pratham and priyamvada (CC BY-NC-SA 4.0); th_TH tsync2 (CC BY-NC-SA 3.0, "non-commercial"); ja_JP hi_fi_captain (CC BY-NC-SA 4.0); ko_KR kss (CC BY-NC-SA 4.0)
  - **Other:** fr_FR tom (AGPLv3)
  - **Unknown:** zh_CN huayan, ru_RU irina, vi_VN 25hours_single
  - **"See URL" / unverified:** ar_JO kareem; sw_CD lanfrica; fa_IR gyro; he_IL saspeech (OpenSLR 134); id_ID news_tts (card points to a Malayalam Kaggle notebook, so the provenance is unclear); hi_IN rohan (IIT Madras licence PDF); en_US amy
  - **Not retrieved:** tr_TR fahrettin, sv_SE lisa (empty response)
- sherpa-onnx's `tts-models` release (655 assets) repackages Piper voices, including id_ID news_tts, ur_PK fasih, sw_CD lanfrica and ar_JO SA_miro. It also has:
  - `vits-mms-*` (tha, ukr, rus, deu and others)
  - `vits-mimic3-ko_KO-kss_low`
  - `vits-coqui-bn-custom_female`
  - `kokoro-multi-lang-v1_0/1_1`

  No Malay, Hebrew or Tagalog asset was found. — [sherpa-onnx tts-models release](https://github.com/k2-fsa/sherpa-onnx/releases/tag/tts-models); [sherpa-onnx TTS models](https://k2-fsa.github.io/sherpa/onnx/tts/all/index.html)
- MMS-TTS: "CC-BY-NC 4.0 license", 1107 languages. — [facebook/mms-tts](https://huggingface.co/facebook/mms-tts)
- Kokoro-82M is Apache-2.0, with 8 languages and 54 voices: American and British English, Japanese, Mandarin, Spanish, French, Hindi, Italian and Brazilian Portuguese. Its VOICES.md has a "CC BY" column for the Japanese and French voices. — [hexgrad/Kokoro-82M](https://huggingface.co/hexgrad/Kokoro-82M); [VOICES.md](https://huggingface.co/hexgrad/Kokoro-82M/raw/main/VOICES.md)

### Inferences
- **Fallback candidates per gap:**

  | Gap | Commercially usable fallback |
  |---|---|
  | Urdu on iOS | Piper ur_PK fasih or aegis_female (MIT) |
  | Swahili on iOS | Piper lanfrica, licence to confirm |
  | Persian on Android | Piper amir or ganji (CC0) |
  | Hebrew on Android | Piper saspeech, licence to confirm |
  | Tagalog | none found (MMS is non-commercial only) |

- The sherpa-onnx `vits-mms-*` models inherit CC BY-NC.
- Piper and many sherpa-onnx VITS models phonemise with espeak-ng, which is GPL-licensed. Confirm that licence before bundling. Not verified here.

### Gaps
- Licences not checked: sherpa-onnx ar_JO SA_miro, mimic3/coqui ko and bn, Kokoro per-voice terms, and the lanfrica, saspeech and kareem dataset pages. The lanfrica page fetch returned no licence text.
- Model size and RAM cost were not measured; no models were downloaded, per the task constraint.
