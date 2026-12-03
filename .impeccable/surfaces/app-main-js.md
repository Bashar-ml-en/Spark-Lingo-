---
version: 1
slug: "app-main-js"
primary_target: "app/main.js"
related_targets: ["app/styles.css","app/session.js"]
---

# Lesson flow (session layer in app/main.js)

Scope: the full-screen session layer (lessons, reviews, practice, landings): every exercise, the answer panel, quitting and resuming, and the finish screen. Visitor mode: Operate. Learn, Practice, Explore, Profile, onboarding and Sparky follow in their own passes.

Audience and job: an adult self-learner on a mid-range Android phone, 5 to 15 minutes, answering one sentence at a time and expecting to leave and come back without losing work.

Constraints: vanilla JS; 15 scripts including Arabic right to left; text in rem, 13 px floor; AA contrast light and dark; Reduce motion turns movement into fades; no third-party hosts; every new string in all 15 interface languages.

## Direction contract

THESIS: every sentence arrives as a letter a real person wrote; the session refuses the quiz-app grey of white cards on grey with a coloured Continue.
OWN-WORLD: envelope paper ground (#F4EFE4 light, #15171D dark), letter sheets in a lighter paper with no shadows, ink #22252E, a red and blue airmail chevron on the edge of a new letter only, the course accent as a postage stamp carrying the course code, tabular figures for every number.
STORY: the learner meets a sentence as a letter with its sender line (a real person, Tatoeba), answers on flat paper choices, sees the right answer and the sentence again in the panel, can quit and resume where they were, and ends with the lesson postmarked.
FIRST VIEWPORT: top bar with close, a hairline progress line and the exercise name; one letter sheet holding the sentence on a drawn writing line, play and slow, the meaning, the stamp top right and the sender line; Continue fixed at the thumb.
FORM: Airmail, position 6 of 7 on the ordered list, seed:e68c71a5ebf8843f. Signature move: a postmark (course name, date, lesson) lands once on the finish screen.
FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance

Raises kept from declined challengers: tabular figures as records (datamatics); the sentence sits on a drawn line (Crouwel grid); no card shadows, paper fields group (Metro); one fixed dot-size ramp for memory strength where it appears (star atlas).

Unresolved: display face is the already self-hosted Bricolage Grotesque in place of the sketch's Familjen Grotesk (no new font download); the body face swap away from Plus Jakarta Sans is deferred to a whole-app type pass.
