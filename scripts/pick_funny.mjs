#!/usr/bin/env node
// Suggests course sentences that may be funny, for a person to approve. It
// never edits a sentence and never ships anything by itself: only ids a person
// copies into content/funny.json are tagged in the app.
// Rules look at the English meaning: animals or things acting like people,
// exaggeration and deadpan complaints. Sensitive topics are never suggested.
// Usage: node scripts/pick_funny.mjs [per-language limit]  -> reports/funny-candidates.md

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const CODES = ['es', 'fr', 'de', 'it', 'pt', 'ar', 'ja', 'zh', 'ko', 'ru', 'hi', 'th', 'ms', 'tl'];

const ANIMAL = /\b(cat|cats|dog|dogs|monkey|monkeys|parrot|cow|cows|pig|pigs|duck|ducks|horse|bear|penguin|elephant|chicken|goat|frog|rabbit|hamster|turtle|fish)\b/i;
const HUMAN_ACT = /\b(speaks?|talks?|reads?|writes?|sings?|dances?|thinks?|believes?|wants?|drives?|cooks?|works?|studies|plays? (the )?(piano|guitar|chess)|wears?|laughs?|complains?|says?)\b/i;
const EXAGGERATE = /\b(three-headed|million|thousand times|never ever|always|everyone|the whole|forever|enormous|giant|tiny|again\?|seriously)\b/i;
const DEADPAN = /\b(none of your business|mind your own business|i can't believe|of course not|whatever|i don't care|nobody asked|not again|too expensive|lazy|i forgot|oops)\b/i;
// Off-limits in every language.
const BLOCK = /\b(die|died|dead|death|kill|killed|murder|suicide|war|gun|guns|shoot|bomb|blood|god|allah|jesus|church|mosque|temple|pray|religion|sex|sexy|naked|kiss|drunk|beer|wine|drug|drugs|smoke|cigarette|race|black|white people|politic|president|government|police|prison|sick|cancer|hospital|fat|ugly|stupid|idiot|fool|hate|crazy|insane|poor|rich|money|marry|divorce|wife|husband|girlfriend|boyfriend)\b/i;

export function score(g) {
  if (!g || BLOCK.test(g)) return 0;
  let n = 0;
  if (ANIMAL.test(g) && HUMAN_ACT.test(g)) n += 3;
  if (EXAGGERATE.test(g)) n += 1;
  if (DEADPAN.test(g)) n += 2;
  if (/!$/.test(g.trim()) && n) n += 1;
  return n;
}

function main() {
  const limit = Number(process.argv[2] ?? 20);
  const out = ['# Funny sentence candidates', '', 'Picked by keyword rules from each course. Nothing here ships until a person approves it.', 'To approve, copy the ids you like into `content/funny.json` as `{ "<code>": ["id", ...] }`.', ''];
  for (const code of CODES) {
    const course = JSON.parse(readFileSync(path.join(ROOT, 'content', `${code}.json`), 'utf8'));
    const picks = course.units.flatMap((u) => u.lessons.flatMap((l) => l.cards))
      .map((c) => ({ ...c, n: score(c.g) }))
      .filter((c) => c.n >= 2)
      .sort((a, b) => b.n - a.n || a.g.localeCompare(b.g))
      .slice(0, limit);
    out.push(`## ${course.name} (${code}): ${picks.length}`, '', '| id | sentence | meaning |', '|---|---|---|');
    for (const c of picks) out.push(`| \`${c.id}\` | ${c.t.replaceAll('|', '\\|')} | ${c.g.replaceAll('|', '\\|')} |`);
    out.push('');
  }
  mkdirSync(path.join(ROOT, 'reports'), { recursive: true });
  writeFileSync(path.join(ROOT, 'reports', 'funny-candidates.md'), out.join('\n'));
  console.log('wrote reports/funny-candidates.md');
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
