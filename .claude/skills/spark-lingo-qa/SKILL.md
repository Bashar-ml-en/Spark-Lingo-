---
name: spark-lingo-qa
description: Visual and behavioural QA for the Spark Lingo web app using playwright-cli. Use after any change to app/, content/, index.html or styles, before committing, or when asked to check how the app looks or behaves (phone and desktop sizes, light/dark, RTL, reduced motion, keyboard, double taps, offline, third-party requests).
allowed-tools: Bash(npx --no-install playwright-cli:*) Bash(npm run build) Bash(npm test)
---

# Spark Lingo QA with playwright-cli

This builds on the general `playwright-cli` skill in `.claude/skills/playwright-cli/` (read it for the command reference). The steps below are the Spark Lingo checks that the honesty and design tests cannot catch on their own.

## 0. Prepare
```bash
npm test && npm run build          # unit, content, honesty and design gates first
python3 -m http.server 4173 --directory build/web   # or the "spark-lingo-web" launch config
P() { npx --no-install playwright-cli -s=spark "$@"; }
P open http://localhost:4173/
```
Seed a learner without clicking through onboarding (change `lang` per run):
```bash
P eval "localStorage.setItem('sparklingo:v2', JSON.stringify({v:2,lang:'es',onboarded:true,settings:{goal:50,theme:'light',rate:0.9,speaking:false,sfx:false},courses:{es:{cards:{},lessonsDone:[],started:Date.now()}},activity:{}}))"
P reload
```

## 1. Screens to capture (screenshot and look at every one)
Sizes: `P resize 390 844` (phone) and `P resize 1280 800` (desktop). Themes: set `settings.theme` to `light` and `dark` in the seed.
- Onboarding (clear storage first): script strip, language grid, goal.
- Learn for **es**, **ar** (RTL: the hero script must sit on the right and not cover the title), **ja**, **th**.
- One of each exercise: New sentence, Meaning, Listening, Build it (tiles), Write it, the feedback panel (right and wrong), and the completion deck.
- Explore, Review, Profile, the language sheet (dialog).

Save screenshots under `.playwright-cli/` (gitignored), e.g. `P screenshot --filename=.playwright-cli/learn-ar-390-light.png`.

## 2. Slop and honesty review (from the frontend-design and inhabited-design review loop)
Reject the change if any screen shows:
- A number that does not come from the learner's own answers. The honesty test covers the code; this step covers what is actually rendered.
- Tracked ALL-CAPS labels, cream + serif + terracotta styling, hover-only affordances, or emoji used as icons.
- Text under 13 px, or contrast that looks weak in dark mode.
- An accent colour that is not the course's accent from `app/theme.js`.

Score the change 1–10 on Usability, Flare, Personality, Visual design, Originality, Visual impressiveness and Wow, as a beginner on a mid-range Android phone would see it. Report the scores honestly.

## 3. Motion checks
```bash
P set-reduced-motion reduce   # then run the stress lesson below: movingAnims must be 0
P clear-reduced-motion        # run it again: lesson must still complete
```
**Stress lesson:** run the double-tap loop from `docs/QA_PLAYWRIGHT.md`. It must finish the lesson (`lessonsDone` +1) in both modes. This guards against the double-tap race that once froze sessions.

**Keyboard:** pressing Enter to advance must switch screens instantly (`document.querySelector('.session-body').getAnimations().length === 0` right after the keydown), and focus must stay visible.

## 4. Network and offline
- `P network`: every request must be same-origin, with 0 third-party requests.
- `P console`: there must be no CSP violations or errors.
- Offline: stop the server and `P reload`. Learn must still render the active course from the service worker.

## 5. Clean up
`P close`. Never commit `.playwright-cli/`.
