# Design baseline, 2026-12-03 (before the redesign)

Build reviewed: `main` at `23cc7ff` (with the topic-chip fix from PR 45 assumed). The redesign is measured against these numbers and findings.

## How it was measured

| Check | Tool | Who ran it |
|---|---|---|
| Design review, Nielsen scores, findings | Impeccable 4.13.1 critique rubric (Assessment A) | Independent reviewer agent, no access to the other results |
| Second opinion, 1–10 scores, directions | Anthropic `frontend-design` skill | A second independent reviewer agent |
| Mechanical anti-pattern scan | `impeccable detect` (engine 0.1.35) on `app/`, `index.html` and the live app at 390×844 | Main session |

Evidence: 12 tour screenshots at 375×812 plus live captures at 375×812 and 1280×800 (Spanish, Thai, Arabic interface with Spanish, light and dark). Three of the most serious claims were checked in code: quitting loses answers (`app/main.js:1208`), the current step is not scrolled into view on first render (`app/stairs.js:88-92`), and the fonts ship Latin subsets only (`app/fonts/fonts.css`).

## Scores

**Impeccable design health: 25 / 40 (Acceptable).**

| # | Heuristic | Score |
|---|---|---|
| 1 | Visibility of status | 3 |
| 2 | Match with the real world | 2 |
| 3 | User control and freedom | 2 |
| 4 | Consistency and standards | 3 |
| 5 | Error prevention | 2 |
| 6 | Recognition over recall | 2 |
| 7 | Flexibility and efficiency | 3 |
| 8 | Aesthetic and minimalist design | 3 |
| 9 | Error recovery | 3 |
| 10 | Help and documentation | 2 |

**frontend-design review (1–10):** distinctiveness 4, typography 4, colour 5, layout 5, copy 6, overall craft 6.

**Detector:** 4 warnings (Plus Jakarta Sans flagged as an overused face 3 times; a one-sided stripe on the "due" quick button, `app/styles.css:290`) and 57 advisory notes (font sizes and colours not yet in DESIGN.md).

**Targets for the redesign:** design health 34+/40 with no heuristic below 3; every frontend-design score 8+; 0 detector warnings.

## What both reviewers agree on

1. **The product's difference is invisible where it matters.** Every sentence is human-written, yet lesson cards show no sign of it and look like any quiz app.
2. **"Script-first" is not delivered.** The language's own script is a faint watermark, not the hero. Fonts cover Latin only, and the script font stacks are Apple-first, so on Android most courses' sentences render in an uncontrolled face.
3. **Templated shell.** Rounded white cards on grey everywhere, a repeated big-number stat row, a SaaS feature list on onboarding, and a pinwheel mark that does not read as a climber.
4. **Learn buries the next step.** Hero, quick buttons and an 11-chip icon-only topic rail come before the stairs; on first open the current lesson can sit under the tab bar.
5. **Jargon:** FSRS on the welcome screen; "flight" and "landing" never explained; "Young / Mature"; activity names like "Echo" and "Fix it".
6. **Colour:** the 15 course accents collapse into about three families (orange-brown, blue, teal), and some sit close to the right/wrong colours.
7. **Flags for languages** are inconsistent (Arabic already uses a script badge) and frame languages as countries.

## Strengths to keep

- The 15-script welcome strip, the stairs and climber, the phrase of the day across 10 translations.
- The feedback panel (correct answer, translation, replay, "You wrote", more about the sentence) and full keyboard control.
- Honest, guilt-free copy (rest days, "duels never change your progress").
- Correct right-to-left mirroring, AA contrast enforced in tests, reduced motion, solid tokens.

## All findings (Impeccable reviewer)

| ID | Sev. | Where | Problem | Fix |
|---|---|---|---|---|
| F1 | P1 | Learn | Current lesson can sit under the tab bar on first open | Scroll the current step into view on every render, or a thumb-zone "Continue" |
| F2 | P1 | Lesson | Quitting or the app being killed loses every answer | Save per answer, keep the session, offer "Resume lesson" |
| F3 | P1 | Learn | Primary action is the fifth block down; the hero is not tappable | Make the hero the "Continue" action |
| F4 | P2 | Top bar | Streak and XP numbers have no visible label | Visible units, tappable explanation |
| F5 | P2 | Learn | 11 icon-only topic chips | Visible labels or a topic sheet |
| F6 | P2 | Stairs | Alternate flights flip the chevron to "<", which reads as "back" | Keep the chevron in reading direction |
| F7 | P2 | Several | Jargon: FSRS, Young/Mature, flight, landing | Plain words; FSRS to About |
| F8 | P2 | Practice | "No reviews due today" next to a forecast showing 7 today | One consistent statement |
| F9 | P2 | Practice | No primary action; 13 sub-mode names | One "Practise now" with skills secondary |
| F10 | P2 | Build it | Check enabled with a partial answer | Enable only for a plausible answer |
| F11 | P2 | Write it | Typos graded as a full miss, no letter diff | Highlight differences; "Almost!" for 1–2 letters |
| F12 | P2 | Lesson | Retries pile up at the end | Interleave earlier; end on a success |
| F13 | P2 | Lesson | 28–40 screens with no time cue | Show minutes; consider shorter lessons |
| F14 | P3 | Colour | Spanish accent close to the wrong-answer red and the flame | Neutral Continue on wrong answers; hue distance check |
| F15 | P3 | Desktop | Whole main column gets a focus frame after navigation | Focus the heading instead |
| F16 | P3 | Desktop | One narrow column with dead margins | A second column |
| F17 | P3 | Finish | Pale band behind the deck looks like an artifact | Remove or stage it |
| F18 | P2 | Lesson | "Play slowly" uses a clock icon | A clear slow-speed label |
| F19 | P3 | Profile | Change-log wording ("counted as before") | State the current rule |
| F20 | P2 | Profile | 32 controls on one 3,138 px scroll | Settings and data on their own screen |
| F21 | P3 | Duel | Team frame and winner frame mixed; no player names | One frame; names |
| F22 | P3 | Languages | Flags inconsistent and loaded | Script badges for all |
| F23 | P3 | Arabic | 13 px labels are small for Arabic script | Scale Arabic interface text up |
| F24 | P2 | Learn | No way to test out of known lessons | Allow an early landing as a placement test |
| F25 | P3 | All | No help for stairs, landings, header numbers | First-run coach mark and "How this works" |
| F26 | P3 | Stairs | Steps named "Lesson 6" with a cut-off sentence | Short theme names |
| F27 | P3 | Build it | Used tiles leave invisible holes | Visible ghost slots |
| F28 | P2 | Build it | Answer area is a single hairline | A slot row with a hint |
| F29 | P3 | Landing | Exercise does not say it is a landing or the pass rule | "Test · 1 of 6 · pass 5" |
| F30 | P3 | Explore | Phrase quiz solvable by script alone | Same-script distractors |
| F31 | P3 | A11y | Whole stage is a live region | Announce feedback only; focus the question |

## Directions proposed by the frontend-design reviewer

- **A. Specimen book:** each sentence set like a museum label, large, in its own script, with a "written by a Tatoeba volunteer" provenance line. One multi-script type family; warm paper and ink; the accent as an index tab.
- **B. The stairwell:** progress as a real building you climb; passing a landing raises the view a storey; the course accent paints the stairwell.
- **C. Ruled for each script:** each writing system's own page ruling (exercise-book lines, the Japanese manuscript grid, the Devanagari headline bar) becomes the layout; ink colours from writing tools instead of flags.

The direction is the owner's choice in Phase 2.
