---
name: Spark Lingo
description: Learn a language from real sentences, with honest progress.
colors:
  accent-default: "#2f55c4"
  accent-es: "#B54708"
  accent-fr: "#2F55C4"
  accent-de: "#8A5A00"
  accent-it: "#0E7490"
  accent-pt: "#9A5B00"
  accent-ar: "#0F766E"
  accent-ja: "#C2410C"
  accent-zh: "#A3122F"
  accent-ko: "#1D4ED8"
  accent-ru: "#3F4FA0"
  accent-hi: "#B45309"
  accent-th: "#8A6100"
  accent-ms: "#1F5FA8"
  accent-tl: "#2549B8"
  accent-en: "#334155"
  paper: "#f3f5f8"
  paper-deep: "#e9edf3"
  surface: "#ffffff"
  surface-soft: "#f8f9fb"
  hairline: "#dce1e9"
  hairline-strong: "#c4cbd7"
  ink: "#171b2e"
  ink-muted: "#4b5168"
  ink-faint: "#5e6479"
  good: "#1e7b4f"
  good-soft: "#e5f4ec"
  bad: "#c2362b"
  bad-soft: "#fbeae8"
  flame: "#d9661f"
  night-paper: "#0f1220"
  night-surface: "#181c2c"
  night-ink: "#eef1f8"
typography:
  display:
    fontFamily: "Bricolage Grotesque, Plus Jakarta Sans, system-ui, sans-serif"
    fontSize: "clamp(1.75rem, 6vw, 2.25rem)"
    fontWeight: 700
    lineHeight: 1.15
    letterSpacing: "-0.025em"
  headline:
    fontFamily: "Bricolage Grotesque, Plus Jakarta Sans, system-ui, sans-serif"
    fontSize: "1.375rem"
    fontWeight: 700
    letterSpacing: "-0.02em"
  title:
    fontFamily: "Bricolage Grotesque, Plus Jakarta Sans, system-ui, sans-serif"
    fontSize: "1.125rem"
    fontWeight: 700
    letterSpacing: "-0.01em"
  body:
    fontFamily: "Plus Jakarta Sans, system-ui, -apple-system, Segoe UI, Roboto, sans-serif"
    fontSize: "1rem"
    lineHeight: 1.55
  label:
    fontFamily: "Plus Jakarta Sans, system-ui, sans-serif"
    fontSize: "0.8125rem"
    fontWeight: 600
rounded:
  xs: "6px"
  sm: "8px"
  base: "12px"
  md: "14px"
  lg: "20px"
  xl: "28px"
  pill: "999px"
spacing:
  "1": "4px"
  "2": "8px"
  "3": "12px"
  "4": "16px"
  "5": "20px"
  "6": "24px"
components:
  button-primary:
    backgroundColor: "{colors.accent-default}"
    textColor: "{colors.surface}"
    rounded: "{rounded.md}"
    height: "56px"
  button-ghost:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink}"
    rounded: "{rounded.md}"
  card:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.lg}"
    padding: "20px"
  chip-pick:
    backgroundColor: "{colors.surface}"
    textColor: "{colors.ink-muted}"
    rounded: "{rounded.pill}"
    height: "44px"
  topic-chip:
    backgroundColor: "{colors.surface}"
    rounded: "{rounded.pill}"
    size: "56px"
---

<!-- BASELINE: recorded from the code on 2026-12-03, before the planned redesign. It describes what ships today, not a chosen direction. The redesign will replace this file after a direction is picked. -->

# Design System: Spark Lingo

## Overview

**Creative North Star: "Script-first"**

This is the name the incumbent system gives itself in `app/styles.css`. Calm, cool ink-and-paper neutrals carry the interface, and the language being learned is the hero: its own name in its own script sits large behind the Learn header. Each course brings one culturally grounded accent colour, so the app changes colour with the language while the structure stays the same.

Density is moderate and phone-first: one column, cards on a pale paper ground, a bottom tab bar on phones that becomes a side rail on wide screens. Personality comes from the climber mark (a spark-shaped figure on stairs), the course accent and short celebrations, not from decoration.

**Key Characteristics:**
- Cool neutral paper and white cards; one accent per course.
- Bricolage Grotesque for display, Plus Jakarta Sans for everything else.
- Soft, rounded shapes and low shadows.
- Stairs as the progress metaphor on Learn.
- Light and dark themes, full right-to-left support.

## Colors

Cool, quiet neutrals with a single strong accent that belongs to the current course.

### Primary
- **Course accent** (one per course, see `accent-*` tokens): primary buttons, the current step on the stairs, progress rings, focus and selected states. Every accent reaches 4.5:1 on white; the dark-theme version is lightened until it reaches 4.5:1 on the night surface (`app/theme.js`, enforced by `tests/design.test.mjs`).

### Tertiary
- **Streak flame** (#d9661f): the streak icon only.

### Neutral
- **Paper** and **Paper deep**: page background and recessed areas.
- **Surface** and **Surface soft**: cards, sheets and inputs.
- **Hairline** and **Hairline strong**: borders and dividers.
- **Ink**, **Ink muted**, **Ink faint**: text from primary to tertiary.
- **Good** and **Bad** with soft fills: answer feedback only.
- **Night paper**, **Night surface**, **Night ink**: the dark theme's base.

### Named Rules
**The One Accent Rule.** A screen uses only the current course's accent; other hues appear only as meaning (right, wrong, streak) or inside the brand burst.

## Typography

**Display Font:** Bricolage Grotesque (with Plus Jakarta Sans, system-ui)
**Body Font:** Plus Jakarta Sans (with system-ui, -apple-system, Segoe UI, Roboto)

**Character:** A slightly quirky grotesque for headings over a friendly, round geometric sans for reading. Target-language text uses the body font unless a script needs its own.

### Hierarchy
- **Display** (700, clamp(1.75rem, 6vw, 2.25rem), 1.15): screen heroes such as the course name on Learn.
- **Headline** (700, 1.375rem): section titles.
- **Title** (700, 1.125rem): card titles.
- **Body** (400, 1rem, 1.55): reading text; set in rem so the phone's text size applies.
- **Label** (600, 0.8125rem): captions, stat labels and tab labels. 13 px is the floor.

## Layout

One column on phones with 16 to 24 px page padding and spacing from a fixed 4 px scale (4, 8, 12, 16, 20, 24). A 68 px bottom tab bar on phones turns into a side rail on wide screens. Lessons open as a full-screen session layer with a top progress bar and a bottom action bar.

## Elevation & Depth

A lifted-card system. Cards sit on the paper ground with soft, low shadows; the dark theme uses deeper, darker shadows.

### Shadow Vocabulary
- **Rest** (`0 1px 2px rgba(23,27,46,.06), 0 1px 1px rgba(23,27,46,.03)`): small controls.
- **Card** (`0 1px 2px rgba(23,27,46,.05), 0 8px 24px -8px rgba(23,27,46,.14)`): cards.
- **Raised** (`0 2px 4px rgba(23,27,46,.06), 0 24px 48px -16px rgba(23,27,46,.24)`): sheets and floating layers.

## Shapes

Generously rounded everywhere: 12 to 20 px on cards and buttons, pills for chips and picks, circles for topic chips and the climber's badge. Every radius comes from the scale (6, 8, 12, 14, 20, 28, pill), enforced by the design test.

## Components

### Buttons
- **Shape:** gently rounded (14px on large buttons).
- **Primary:** course accent fill with white text; 56 px tall when it is the main action.
- **Ghost:** white with a hairline inset border.
- **Press:** scales to 0.97 in 100 ms; no hover effects on touch screens.

### Chips
- **Picks:** white pills with a hairline, 44 px tall, for segmented choices.
- **Topic chips:** 56 px circles with an icon and a progress ring in the course accent.

### Cards / Containers
- **Corner Style:** 20px.
- **Background:** surface white (night surface in dark).
- **Shadow Strategy:** the Card shadow.
- **Internal Padding:** 20px.

### Navigation
- **Phone:** a five-tab bottom bar (Learn, Practice, Sparky, Explore, Profile) with layered icons that pop on tap.
- **Wide screens:** the same tabs as a side rail.

### Stairs (signature)
Lessons drawn as steps climbing upward in flights of five, with the climber standing on the current step and a landing at the top of each flight.

## Do's and Don'ts

### Do:
- **Do** keep every number tied to the learner's own answers.
- **Do** take colours, radii and spacing only from the tokens above.
- **Do** keep chrome motion at 300 ms or less, ease-out, and respect Reduce motion.

### Don't:
- **Don't** use a second accent hue on a screen.
- **Don't** set text below 13 px.
- **Don't** add hover-only affordances; this is a touch-first app.
