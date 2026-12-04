---
version: 1
slug: "explore"
primary_target: "app/main.js"
related_targets: ["app/styles.css", "app/fun.js"]
---

# Explore (exploreView and dailyCard in app/main.js)

Scope: the Explore tab: the heading sheet, the phrase of the day and its guess, the two ways to say it, the word family, the culture notes and who wrote the guides. Visitor mode: Browse. Profile, onboarding and Sparky follow in their own passes.

Audience and job: an adult self-learner with a few spare minutes who wants something interesting about the language beyond the lessons. They read more than they tap: one small guess a day, then short guides they can hear aloud.

Constraints: vanilla JS; 15 scripts including Arabic right to left; text in rem, 13 px floor; AA contrast light and dark; Reduce motion turns movement into fades; no third-party hosts; every new string in all 15 interface languages; the guides themselves are English for now and say so; sentences come only from Tatoeba volunteers; the guides' review status is shown honestly.

Baseline findings this pass closes (docs/DESIGN_BASELINE_2026-12-03.md): F30 (the phrase quiz could be solved by script alone: a Spanish guess offered Russian). For courses whose script no other language shares (Thai, Arabic, Hindi, Japanese, Korean, Russian), the guess becomes "Which one says this in Thai?" with four sentences in the course language. Also the shared Airmail findings on this screen: templated rounded cards with shadows (agreement 3) and the course accent spent on every speaker button.

## Direction contract

THESIS: Explore is the reading room of the Airmail world: the phrase of the day arrives as a postcard, and the guides read like notes a friend wrote from the country, each one signed by who wrote it.
OWN-WORLD: the Airmail paper (envelope ground, flat letter sheets with hairlines, square corners, no shadows); the airmail edge and stamp only on the postcard; ruled lists for the translations, the word family and the notes; the course accent only on the guess result and the stamp, never on every speaker.
STORY: open Explore: the heading and who wrote the guides; the postcard with today's sentence and "Which one is Spanish?" with four guesses in the same script; after the guess, every translation on ruled lines, each one playable. Below: two ways to say it, side by side on wide screens; the root and its words on ruled lines; numbered notes.
FIRST VIEWPORT: top bar; the heading sheet; the postcard's sentence and question; the guesses begin above the tab bar.
FORM: Airmail, continued from the lesson, Learn and Practice passes. Signature move here: the postcard (airmail edge, stamp, sender line) for the one daily ritual.
FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review and the verdict.

Kept strengths: the phrase of the day across many languages, every one a real volunteer translation; tap-to-hear on every example; the honest editorial status.

Unresolved: the body face stays until the type pass; the guides stay in English until translated and reviewed.
