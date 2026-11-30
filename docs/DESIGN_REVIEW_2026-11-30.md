# Spark Lingo design review: frontend-design, Emil Kowalski, Impeccable

Date: 2026-11-30. Build reviewed: `refactor/honest-web-app` working tree, which is commit `d4aac89` plus the uncommitted Sparky UI.
Method: playwright-cli, following `.claude/skills/spark-lingo-qa`.
- Every screen was captured at 390×844 and 1280×800, in light and dark.
- Contrast, text size, tap targets and overflow were measured in the page, not judged by eye.
- Every animation the app started was logged.
- The stress lesson was run with motion on and with reduced motion.

Screenshots are in `.playwright-cli/review/` (gitignored, local only). A rule only counts as passed if it was observed in the running app.

## Sources (read 2026-11-30)

| Skill | Files read | Licence |
|---|---|---|
| frontend-design (Anthropic) | `anthropics/skills/skills/frontend-design/SKILL.md` | Apache-2.0 |
| Emil Kowalski | `emilkowalski/skills`: `emil-design-eng/SKILL.md`, `review-animations/STANDARDS.md` | MIT |
| Impeccable (Paul Bakaus) | `pbakaus/impeccable` `plugin/skills/impeccable/`: `SKILL.md`, `audit.md`, `critique.md`, `craft-floor.md` | Apache-2.0 |
| playwright-cli | `.claude/skills/playwright-cli`, `.claude/skills/spark-lingo-qa` | in repo |

**Not run: Impeccable's own detector (`npx impeccable detect`).** This session's permission check blocked installing the package, so Impeccable's rules were applied by hand.

## Scores

**Impeccable audit: 13 / 20**

| Area | Score | Why |
|---|---|---|
| Accessibility | 3 | AA contrast almost everywhere. Focus ring is visible (2px accent outline). One dark-mode label is 4.30:1. Layout breaks at 200% text. |
| Performance | 3 | WAAPI with safety timeouts. But the streak island animates `max-width` (a layout property), the XP ring animates `stroke-dasharray` for 600ms, and the completion `countUp` runs on rAF. |
| Theming | 2 | Colour tokens are clean, and each course accent is checked for AA. But there's no spacing scale, 41 `border-radius` values are hard-coded instead of 2 tokens, the flame is a hard-coded `#d9661f`, and selection, caret and scrollbars aren't themed. |
| Responsive | 2 | Profile overflows sideways on every phone. Review overflows at 320px. Learn, Profile and the tab bar break at 200% text. |
| Implementation integrity | 3 | Same card kit on every screen. The brand-guidelines and UX-audit docs describe the old Flutter app. |

**spark-lingo-qa scores** (1–10, as a beginner on a mid-range Android phone would see it):

| Usability | Flare | Personality | Visual design | Originality | Impressiveness | Wow |
|---|---|---|---|---|---|---|
| 7 | 6 | 7 | 7 | 6 | 6 | 5 |

The native-script hero and the onboarding script strip are the memorable parts. Everything below the hero falls back to a generic stack of white cards.

## Findings

### P1: broken for some users

1. **Profile overflows sideways on phones.**
   - Evidence: page is 412px wide in a 390px viewport (412 in a 320px viewport). Stat tiles, the goal and theme controls, and the vibration switch are cut off (`me-390-light.png`).
   - Cause: the four-button `.seg` control can't shrink or wrap inside `.setting` (`app/styles.css:364-369`).
   - Fix: let `.setting` wrap so the control drops under its label on narrow screens, and let `.seg` fill the row with buttons that flex and wrap.
2. **Review overflows at 320px.**
   - Evidence: 340px wide in a 320px viewport. The 4-column `.legend` (`styles.css:243`) can't fit.
   - Fix: `repeat(auto-fit, minmax(64px, 1fr))`.
3. **200% text breaks Learn, Profile and the tab bar** (`zoom200-learn.png`).
   - Evidence: page is 425 and 623px wide in a 390px viewport. Stat tiles are cut off, and the tab labels run into each other.
   - Fix: let `.stats` wrap (`auto-fit`). Let tab labels wrap or shrink, and switch to icons only when there isn't room.
4. **Dark-mode Explore region labels fail contrast.** "Spain (Madrid)" and "Mexico City" are 4.30:1, below 4.5:1 (`explore-390-dark.png`).
   - Fix: use the dark accent variant from `theme.js`, which is checked to reach 4.5:1 on surface.

### P2: rule violations a user would notice

5. **Small labels above headings.** Impeccable bans these outright; frontend-design says "no unnecessary labels above content".
   - `span.kind` sits above every exercise title: "Meaning", "Listening", "Build it", "Try again" (`main.js:725,765,860,889`).
   - `span.eyebrow` "Your next sentence" sits above the hero sentence (`main.js:210`).
   - The Explore region labels sit above each example.
   - Fix:
     - Move the exercise type into the session header beside the progress bar.
     - Keep "Try again" as a small chip there, because it carries real information.
     - Drop the hero eyebrow; the sentence's own styling already says what it is.
     - Show the region as a caption after each Explore example.
6. **The same stat-tile block appears 4 times.**
   - Places: Learn (`0 day streak / 0 sentences learned / 0% today's goal`), Profile, the completion screen, and the Review memory grid.
   - Impeccable bans this hero-metric template. On Learn, a brand-new learner's first screen opens with three zeros.
   - Fix:
     - Learn: replace the tiles with one quiet line in the hero, e.g. "Today: 0 of 50 XP · no streak yet". Show the full stats only once they're non-zero.
     - Completion: keep the tiles, since the numbers are earned there.
7. **Cards inside cards, and one card style everywhere.** Impeccable says nested cards are always wrong; frontend-design rejects the "SaaS card kit".
   - Where: the next-sentence box inside the hero card, the memory tiles inside the Review card, and the Explore examples inside a card.
   - Fix: turn inner boxes into tinted rows with no border or shadow, so only the outer surface is a card.
8. **The completion screen overstates progress.** It says "You learned 8 new sentences" at 16–22% accuracy (`complete-390-light.png`, `main.js:961`). That's a factual claim the app can't back up.
   - Fix: "You met 8 new sentences." Add "Spark will bring them back…" as written. Add a nudge when accuracy is low: "The ones you missed come back sooner."
9. **A wrong answer turns the whole bottom of the screen red.** The panel, the "Not quite" title and the Continue button are all red (`ex-1-feedback.png`). The repo's own redesign brief asks for supportive failure, "not shaming red".
   - Fix: neutral panel, red only on the mark and the wrong option, Continue in the course accent.
10. **Motion that breaks Emil's rules.** See the motion table below.
11. **Theming drift.**
    - 41 hard-coded `border-radius` values exist alongside the `--r` / `--r-lg` tokens.
    - Padding and gaps are raw px values with no scale.
    - `.pill .flame` is hard-coded `#d9661f`.
    - Selection, caret and scrollbars aren't themed.
    - Fix: add `--space-1…6` and `--r-sm/--r/--r-lg/--r-pill` tokens, replace the literal values, add `::selection` and `caret-color` from the accent, and give the flame a token.

### P3: polish

12. `EASE_IN_OUT` is `(0.645,0.045,0.355,1)`. Emil's stronger on-screen curve is `(0.77,0,0.175,1)`.
13. Two typefaces: Bricolage for display, Jakarta for body. frontend-design discourages a separate display face just for headings.
    - Recommendation: **keep it**. Bricolage also carries the numbers and the brand, and the two are clearly different faces. Just don't add a third.
14. The "play slowly" button uses a **clock** icon (`ex-0-New_sentence.png`), which doesn't read as "slow".
    - Fix: a speaker icon with a "0.6×" badge, plus a tooltip or label.
15. Segmented control buttons are 38px tall. Impeccable prefers 44px; this is above the 24px minimum.
16. Middle dots used as separators (`sparky.js:254,448`, `main.js:129,206`) are on frontend-design's list of template tells. They're low-impact: keep "Spanish · for English speakers", but use a line break in the Sparky "New: word · gloss" tag.
17. `docs/brand-guidelines.md` and `docs/UX_AUDIT_REPORT.md` describe the retired Flutter app.
    - Fix: rewrite the guidelines for the current tokens, and mark the audit as historical.

### Motion (Emil format)

| Before | After | Why |
|---|---|---|
| Completion deck cards: 420ms, from `translateY(48px) rotateX(-14deg)` (`main.js:975`) | 280ms, from `translateY(16px)` and opacity 0, keep the 60ms stagger | UI motion stays under 300ms. A 3D tilt is decoration on a screen seen after every lesson. |
| `flyToReview` chip: 520ms (`sparky.js:300`) | 300ms ease-in-out | Movement on screen uses ease-in-out and stays under 300ms. |
| `countUp`: 700ms on requestAnimationFrame (`motion.js:74`) | Remove it and show the final number, with the fade carrying the moment | rAF animations drop frames while the page loads. A ticking number on every lesson end is seen too often. |
| XP ring: `stroke-dasharray` 600ms (`styles.css:128`) | 300ms | Over budget for a status change. |
| Streak island animates `max-width` (`styles.css:131`) | Reveal the note with `clip-path` or transform + opacity on the inner note | Animate only transform and opacity (clip-path is an allowed exception). Never width. |
| `EASE_IN_OUT (0.645,0.045,0.355,1)` | `(0.77,0,0.175,1)` | Emil's stronger curve for movement on screen. |
| Sparky avatar breathing loop, 3.2s infinite | Keep, but pause after 2 cycles while idle | Constant motion on a screen you read is distracting. Rare, purposeful motion is the rule. |

## Already good (keep)

- **Hover:** hover styles only apply on devices with a real pointer, so phones never get stuck hover states. A design test enforces this.
- **Reduced motion** keeps fades and drops movement, rather than killing everything. It was measured: 0 moving animations versus 333 with motion on, and the lesson completes both ways.
- **Keyboard:** screen changes triggered from the keyboard are instant, and the focus ring is visible (a 2px accent outline).
- **Animation basics:** no `transition: all`, no uppercase labels, nothing animates from `scale(0)`. Presses scale to 0.94–0.98 with an ease-out curve, and dialog exits (150ms) are faster than entrances (240ms).
- **Native-script hero and onboarding script strip:** authored and specific to the product. This is the one memorable element frontend-design asks for.
- **Copy:** plain, sentence case, with no "→" chrome.
- **Accents:** each course has its own accent, checked for AA in both themes by `tests/design.test.mjs`.

## Status after fixes (2026-11-30, same day)

All P1 and P2 items were fixed. P3 items were left, except two that came with the P2 work: segmented buttons are now 44px, and the duplicate "New" tag is removed.

| # | Fix | Verified by |
|---|---|---|
| 1–3 | `.setting` wraps; `.seg` fills and wraps; `.stats` and `.legend` use `auto-fit` with em minimums; headings may break long words; the 7-day chart columns shrink; the body font is `1rem`, so the reader's text-size setting applies | Learn, Review, Sparky, Explore and Profile have no horizontal overflow at 390px, 320px or 200% text |
| 4 | Explore region label is a neutral caption (`--ink-3`) | about 7:1 contrast in dark mode |
| 5 | The exercise type moves into the session header (a chip for "Try again"). It switches in the same frame as the content, and is cleared on the completion screen. The hero eyebrow and the duplicate "New" tag are removed. | stress run: label never ahead of content; new test bans text-bearing `span.kind` and `span.eyebrow` |
| 6 | The Learn stat tiles are replaced by one "Today: X of Y XP…" line, hidden for a brand-new learner | screenshots |
| 7 | Next sentence, memory legend, Profile stats and Explore examples are no longer cards inside cards | screenshots |
| 8 | "You met N new sentences", with a line that depends on accuracy | new test bans `You learned ${` |
| 9 | After a wrong answer: neutral panel and ink title, red only on the mark and the wrong option, and Continue stays in the course accent | screenshot |
| 10 | Deck 280ms with no tilt; fly-to-review 300ms ease-in-out; `countUp` removed; ring 280ms; the island note moves with transform and opacity only; `EASE_IN_OUT` changed to Emil's curve; page duration 280ms; Sparky breathing stops after 2 cycles | animation log: longest UI animation is 280ms; new test fails on anything over 300ms or on `ease-in` |
| 11 | Radius and spacing tokens (`--r-xs…--r-pill`, `--space-1…6`) used for every radius and gap, a `--flame` token, and themed selection, caret and scrollbars | new test fails on any literal radius or gap |

Not changed:
- Padding values are still raw px; only gaps moved to the scale.
- `flyToReview` and the streak island weren't exercised in this pass. They need the Sparky stub and a finished lesson.
- Impeccable's detector wasn't run.

## Added after the review: the script-writing moment

This replaces the idea of animated flags. Flags stand for countries, not languages (Spanish, Arabic, English and Portuguese each span many countries), and a constant background animation breaks Emil's frequency rule.

| Moment | How | Rules |
|---|---|---|
| The course name writes itself in its own script when a course is chosen or switched | The hero watermark is SVG text. An outline traces the glyphs (stroke dashes), then the 0.12 fill settles. 750ms, once per change. (`writeScript` in `app/motion.js`, `heroInk` in `app/main.js`) | This is the one orchestrated moment. It's the only use of `DUR.moment`, which a test enforces. Under reduced motion it's a fade only. |
| Native names in the language sheet and onboarding grid fade in when they first come into view | `revealOnView`: opacity only, 180ms, 30ms stagger capped at 8 | Emil's stagger range; nothing moves |
| The card you pick fills with that course's accent before the sheet closes | `sweep`: clip-path wipe, 180ms | clip-path is Emil's allowed exception |

## Proposed fix order (as planned)

1. P1 items 1–4 (layout and contrast). These are small CSS changes with no design debate.
2. P2 items 5–9 (labels, stat tiles, nested cards, completion copy, wrong-answer panel). These change what screens look like, so they need your OK.
3. P2 items 10–11 (motion and tokens), plus new `tests/design.test.mjs` rules so they stay fixed:
   - no `.eyebrow`, `.kind` or other kicker label above headings
   - radius and spacing only from tokens
   - UI animation at or under 300ms, outside an allow-list
   - no `ease-in`
4. P3 polish and the docs refresh.
