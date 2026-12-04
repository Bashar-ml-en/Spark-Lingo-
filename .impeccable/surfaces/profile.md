---
version: 1
slug: "profile"
primary_target: "lib/features/profile/"
related_targets: ["lib/design/"]
---

# Profile (design notes for the Flutter build)

These notes come from the paused web Profile pass (design/airmail-profile, never committed). The JS code was dropped when the owner chose Flutter on 2026-12-04; these decisions carry over.

Audience and job: an adult self-learner checking how they are doing and, now and then, changing a setting or moving their progress. Profile is for progress; settings and data get their own pages.

## Structure
- **Profile page** (tab: Profile)
  - A hero letter sheet titled "Your learning", with a records list (`dl`-style rows): day streak, days practised, total XP. Every figure is computed from the learner's own activity; nothing is shown that was not earned.
  - A sender line: "Lessons need no account: your progress is stored only on this device. Export a backup to move it. Only Sparky, the optional AI partner, uses an account."
  - The week card: weekly target with rest days. Copy: "Rest days keep your week on target. The day streak still counts only days in a row." When met: "Target reached this week. Anything more is a bonus."
  - Skill card, wardrobe card, courses.
  - A ruled menu with two rows, each with a title, a short note and a chevron (mirrored in right-to-left):
    - Settings: "Goal, appearance, sound and speech"
    - Your data: "Backup, restore, erase, sources and legal"
- **Settings page** (the Profile tab stays lit; a "Back to Profile" link at the top)
  - Switches, each with a label and an optional note: Vibration, Read Sparky's replies aloud, Reduce motion (the phone's own setting is always followed too), Sound effects, Speaking practice (disabled with a note where speech input is unsupported).
  - Then the daily goal, the theme and the Sparky settings.
- **Your data page** (the Profile tab stays lit; "Back to Profile")
  - The same sender line; Export backup, Restore from file.
  - A danger zone set apart after a ruled line: "Erase everything" as a quiet danger button, always confirmed.
  - About and sources (Tatoeba volunteers, licences, privacy, terms).

## Airmail form
- Flat letter sheets on the envelope ground, 1px hairlines, square corners, no shadows.
- The course accent only on the main action; the danger colour only on Erase.
- No uppercase-tracked labels; text at least 13 px equivalent; AA contrast in light and dark.
- Menu rows: the whole row is the tap target (at least 48 dp tall), with a visible focus state.
