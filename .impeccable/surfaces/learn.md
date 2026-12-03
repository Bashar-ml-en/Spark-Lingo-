---
version: 1
slug: "learn"
primary_target: "app/main.js"
related_targets: ["app/styles.css","app/stairs.js","app/ui.js"]
---

# Learn (learnView, quickCard and pathView in app/main.js; app/stairs.js)

Scope: the Learn tab: the course hero, the quick buttons (vocabulary, letters or sounds, review), the topic row, the stairs with landings, and the source note. Also the app-wide paper colours, because Learn is the first screen that meets them outside a lesson, and the toast position. Visitor mode: Operate. Practice, Explore, Profile, onboarding and Sparky follow in their own passes.

Audience and job: an adult self-learner on a mid-range Android phone who opens the app once or twice a day and wants one thing: the next lesson, or to carry on the one they left. Everything else on the screen is secondary.

Constraints: vanilla JS; 15 scripts including Arabic right to left; text in rem, 13 px floor; AA contrast light and dark; Reduce motion turns movement into fades; no third-party hosts; every new string in all 15 interface languages.

Baseline findings this pass closes (docs/DESIGN_BASELINE_2026-12-03.md): F1 (current lesson under the tab bar, measured at 360 x 740 and at 200 % text), F3 (main action fifth block down, hero not tappable), F5 (11 icon-only topic chips), F6 (the chevron flips to "<" on alternate flights), the detector's one-sided stripe on the due quick button, and from the lesson pass: the "place saved" toast covering the lesson button, and no "Start over" for a saved place.

## Direction contract

THESIS: Learn is the envelope your next letter comes in: one addressed, stamped envelope holds the course and the one action that matters; the screen refuses the dashboard stack of hero, stat tiles and icon chips before the work.
OWN-WORLD: the Airmail paper becomes the whole app's ground (envelope #F4EFE4, letter #FBF8F1, ink #22252E; dark #15171D, #1F222B, #EFEADF); the envelope hero carries the airmail chevron edge and the course stamp; quick buttons and topics are flat paper with hairlines, no shadows; the course accent is ink for the one main action and the current step.
STORY: open Learn, see the course in its own script on an envelope addressed to you, and one button: Start lesson N, or Carry on lesson N with Start over beside it when a place is saved. Below it, the other things to learn, the topics by name, and the stairs where the climber stands.
FIRST VIEWPORT: top bar; the envelope hero (course name, its script, the stamp, "Next: topic, lesson i of n", the main button) fully inside 360 x 740; the quick buttons start below it.
FORM: Airmail, continued from the lesson pass (seed:e68c71a5ebf8843f). Signature move: the envelope hero, the same chevron and stamp as a new sentence's letter, so Learn and the lesson read as one object.
FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review and the verdict; the DESIGN.md rewrite follows after Learn as planned.

Kept strengths: the script written large behind the course name; the stairs, climber and landings; the topic progress rings; honest copy.

Unresolved: the body face (Plus Jakarta Sans) stays until the whole-app type pass; Practice, Explore and Profile get the paper colours now but keep their card shapes until their own passes; top bar numbers without labels (F4) belong to the shell pass.
