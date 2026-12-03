# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

One design serves the browser (installable PWA) and the Android app, which wraps the same web app with Capacitor. Confirmed by the owner on 2026-12-03.

## Users

Adult and older-teen self-learners studying on their own, mostly on a mid-range Android phone, in short sessions of about 5 to 15 minutes a day. Many are beginners. They may speak any of the 15 languages, not only English, and some read right to left (Arabic). Confirmed on 2026-12-03.

## Product Purpose

Spark Lingo teaches a language from real sentences people actually wrote, and brings each sentence back just before it would be forgotten. Success is a learner who keeps coming back because they can feel themselves understanding more, not because a counter pressures them.

## Positioning

Real human sentences and honest progress. Every sentence is a human translation from the Tatoeba community; nothing is machine-written or edited by the app. Reviews are timed by FSRS. Every number on screen (XP, streak, accuracy, due counts) comes only from the learner's own answers. Confirmed on 2026-12-03 as the position every screen must support.

## Operating Context

- Learning is local-first: no account is needed and progress stays on the device. A backup file moves it between devices.
- It works offline once loaded (service worker).
- Daily flow: Learn (stairs of lessons in topics, with a landing test after each flight of five), Practice (reviews and skill practice), Explore (phrase of the day, notes), Profile (week, wardrobe, settings, data).
- Sparky is an optional AI conversation partner and the only part that needs an account and the internet.
- Duels are pass-and-play on one phone and never change progress.

## Capabilities and Constraints

- Vanilla JavaScript, no framework or build-time UI library; `build/web` is the shipped bundle and is committed.
- 15 course languages (es, fr, de, it, pt, ar, ja, zh, ko, ru, hi, th, ms, tl, en), 121 pair courses that teach from a native language other than English, and interface text in all 15 languages.
- No third-party hosts at runtime; fonts and flags are self-hosted.
- Every interface string must exist in all 15 interface languages.
- Each course has its own accent colour (`app/theme.js`).
- Motion: two tiers (quiet chrome at 300 ms or less, expressive celebrations), an in-app Reduce motion switch plus the phone setting, enforced by `tests/design.test.mjs`.
- Ads are planned (AdMob in the app, AdSense on the web) but not built. Rewarded ads may only unlock extras, never learning, streak repair or outfits.
- Nothing is paid for or random by odds; outfits are guaranteed rewards.

## Brand Commitments

- Name: Spark Lingo. Mark: the climber (a spark-shaped figure) on stairs.
- Voice: warm, plain and honest; no hype, no guilt.
- Human content only. "Funny" sentences are hand-approved, never generated.
- `docs/brand-guidelines.md` (indigo, Nunito) is out of date and is not binding.

## Evidence on Hand

- 14,416 course sentences from Tatoeba (CC BY 2.0 FR), in `content/`.
- 82 daily phrases with direct translations in 10+ languages (`content/daily.json`).
- 52 hand-approved funny sentences (`content/funny.json`).
- No testimonials, user numbers, ratings or press exist yet. Do not invent any.

## Product Principles

1. Truth over persuasion: show only real content and real numbers.
2. Respect short sessions: every screen should be usable in a minute on a small phone.
3. Reward effort, never pressure: rest days, no guilt, failure costs nothing.
4. Every language is first class, including right-to-left and non-Latin scripts.
5. Fun comes from the learning itself (guessing, building, landings), not from slot-machine mechanics.

## Accessibility & Inclusion

- Text at least 13 px and set in rem so the phone's text-size setting applies.
- WCAG AA contrast in light and dark themes.
- Full right-to-left layout for Arabic.
- Reduced motion honoured from both the phone setting and the in-app switch.
- Keyboard use and visible focus on the web.
