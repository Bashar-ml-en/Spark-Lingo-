---
version: 1
slug: "practice"
primary_target: "app/main.js"
related_targets: ["app/styles.css"]
---

# Practice (reviewView, practiceCard and duelCard in app/main.js)

Scope: the Practice tab: the review or practise-now sheet at the top, the four skills, missed sentences, session length, the duel card, the memory counts, the 7-day review chart and the note on how reviews are timed. Visitor mode: Operate. Explore, Profile, onboarding and Sparky follow in their own passes.

Audience and job: an adult self-learner who opens Practice to keep what they learned, often with only a few minutes. They want to know at a glance whether anything is waiting and to start it with one tap; choosing a skill is the second choice, not the first.

Constraints: vanilla JS; 15 scripts including Arabic right to left; text in rem, 13 px floor; AA contrast light and dark; Reduce motion turns movement into fades; no third-party hosts; every new string in all 15 interface languages; numbers come only from the learner's own answers.

Baseline findings this pass closes (docs/DESIGN_BASELINE_2026-12-03.md): F8 ("No reviews are due today" next to a chart showing 7 for today: the chart counts the whole day, the line counted only now), F9 (no main action when nothing is due; 13 activity names in the skill buttons), F7 on this screen (Young and Mature; FSRS named in the note).

## Direction contract

THESIS: Practice is today's post: one sheet says plainly what is waiting and holds the one button for it; the screen refuses a menu of activity names before the learner has a reason to choose.
OWN-WORLD: the Airmail paper (envelope ground, flat letter sheets with hairlines, no shadows, square corners for sheets); the course accent only on the one main button and today's bar; counts set as records with tabular figures, as on the lesson finish screen.
STORY: open Practice: if sentences are due, "6 sentences are ready" and Start review; if not, "Nothing is due right now. Later today: 7" (or the next day with reviews) and Practise now, which starts the skill practised least. Below: the four skills by name, missed sentences, session length, a duel, then the memory counts and the week of reviews.
FIRST VIEWPORT: top bar; the sheet with its heading, its one status line and the main button; the skills start below it.
FORM: Airmail, continued from the lesson and Learn passes (seed:e68c71a5ebf8843f). Signature move here: the records ledger for memory, the same ruled list as the finish screen, so the numbers read as one system.
FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review and the verdict.

Kept strengths: honest numbers only from this device; review dates never changed by practice; the duel's promise that it never changes progress; the 7-day chart.

Unresolved: the body face stays until the type pass; Explore and Profile keep their rounded cards until their passes.
