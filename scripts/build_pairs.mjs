#!/usr/bin/env node
// Courses for every other pair of languages: content/pairs/<native>-<target>.json,
// and the catalog of all pairs.
//
//   English from X:  the human pairs behind "X from English", turned around.
//   No English side: direct Tatoeba translations only (never a chain through
//                    English). Their English translations are used only to
//                    drop unsafe sentences and to choose a theme.
//
// Usage: node scripts/build_pairs.mjs <folder from fetch_tatoeba.mjs>

import { execFileSync } from 'node:child_process';
import { existsSync, mkdirSync, readFileSync, readdirSync, rmSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { LANGS, LESSON_SIZE, curate, courseFile, fitsLength, rawCards, readPack } from './build_content.mjs';
import { linkFile, sentenceFile, PAIRS } from './fetch_tatoeba.mjs';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const CONTENT = path.join(ROOT, 'content');
const OUT = path.join(CONTENT, 'pairs');

/** Fewer lessons than this is not a course: the pair offers words only. */
export const MIN_LESSONS = 10;
const THEME_CAP = 5 * LESSON_SIZE;
const REST_CAP = 10 * LESSON_SIZE;

/** An even spread from easy to hard among the most widely translated sentences. */
export function spread(theme, items) {
  const cap = theme === 'conversation' ? REST_CAP : THEME_CAP;
  if (items.length <= cap) return items;
  const best = new Set([...items].sort((a, b) => b.n - a.n || (a.target < b.target ? -1 : 1)).slice(0, cap * 3));
  const pool = items.filter((i) => best.has(i));
  return Array.from({ length: cap }, (_, k) => pool[Math.floor((k * pool.length) / cap)]);
}

export const lessonCount = (units) => units.reduce((n, u) => n + u.lessons.length, 0);

const unzip = (file) => execFileSync('bunzip2', ['-c', file], { maxBuffer: 2 ** 30, encoding: 'utf8' });
function* lines(text) {
  for (let i = 0; i < text.length;) {
    const j = text.indexOf('\n', i);
    const end = j < 0 ? text.length : j;
    if (end > i) yield text.slice(i, end);
    i = end + 1;
  }
}

function readSentences(dir, code) {
  const out = new Map();
  for (const line of lines(unzip(path.join(dir, sentenceFile(code))))) {
    const [id, , text] = line.split('\t');
    // No word list needed to see that these are far too long for a beginner.
    if (text && (code === 'en' || text.length <= 90)) out.set(Number(id), text.normalize('NFC').replace(/\s+/g, ' ').trim());
  }
  return out;
}

function readLinks(dir, a, b) {
  const file = path.join(dir, linkFile(a, b));
  if (!existsSync(file)) return [];
  return [...lines(unzip(file))].map((l) => l.split('\t').map(Number)).sort((x, y) => x[0] - y[0] || x[1] - y[1]);
}

function main() {
  const dir = process.argv[2];
  if (!dir) throw new Error('Give the folder made by fetch_tatoeba.mjs.');
  rmSync(OUT, { recursive: true, force: true });
  mkdirSync(OUT, { recursive: true });
  const pack = readPack();
  const codes = Object.keys(LANGS);
  const others = codes.filter((c) => c !== 'en');
  const courses = {};
  const note = (native, target, units) => {
    courses[`${native}-${target}`] = { units: units.length, lessons: lessonCount(units), cards: lessonCount(units) * LESSON_SIZE };
  };
  const write = (native, target, units) => {
    if (lessonCount(units) < MIN_LESSONS) return false;
    writeFileSync(path.join(OUT, `${native}-${target}.json`), JSON.stringify(courseFile(target, native, units)));
    note(native, target, units);
    return true;
  };

  // Already built by build_content.mjs.
  for (const c of codes) note(LANGS[c].native, c, JSON.parse(readFileSync(path.join(CONTENT, `${c}.json`))).units);

  // English from every other language (Malay already exists).
  for (const c of others) {
    if (c === LANGS.en.native) continue;
    const { units } = curate('en', rawCards(pack, c).map((x) => ({ front: x.back, back: x.front })), c);
    write(c, 'en', units);
  }

  // Pairs without English.
  const text = Object.fromEntries(codes.map((c) => [c, readSentences(dir, c)]));
  const fit = new Map();
  const fits = (c, id) => {
    const k = `${c}${id}`;
    if (!fit.has(k)) fit.set(k, fitsLength(c, text[c].get(id)));
    return fit.get(k);
  };
  const english = {};
  for (const c of others) {
    english[c] = new Map();
    for (const [id, en] of readLinks(dir, c, 'en')) {
      if (!text[c].has(id) || !text.en.has(en)) continue;
      if (!english[c].has(id)) english[c].set(id, []);
      english[c].get(id).push(text.en.get(en));
    }
  }
  text.en = null;
  for (const [a, b] of PAIRS) {
    if (b === 'en') continue;
    const cards = [];
    for (const [ia, ib] of readLinks(dir, a, b)) {
      if (!text[a].has(ia) || !text[b].has(ib) || !fits(a, ia) || !fits(b, ib)) continue;
      const meanings = [...new Set([...(english[a].get(ia) ?? []), ...(english[b].get(ib) ?? [])])];
      cards.push({ a: text[a].get(ia), b: text[b].get(ib), meanings, n: meanings.length });
    }
    // The most translated pair first, so it wins when wordings compete.
    cards.sort((x, y) => y.n - x.n || (x.a < y.a ? -1 : x.a > y.a ? 1 : x.b < y.b ? -1 : 1));
    const made = [[a, b, (c) => ({ front: c.b, back: c.a, meanings: c.meanings, n: c.n })], [b, a, (c) => ({ front: c.a, back: c.b, meanings: c.meanings, n: c.n })]]
      .map(([native, target, side]) => {
        const { units } = curate(target, cards.map(side), native, spread);
        return `${native}-${target} ${lessonCount(units)}${write(native, target, units) ? '' : ' words only'}`;
      });
    console.log(`${cards.length} links:`, made.join(', '));
  }

  // The catalog is neutral: languages, and which pairs have sentence lessons.
  const languages = codes.map((code) => {
    const { name, nativeName, locale, dir: d, flag, script } = LANGS[code];
    return { code, name, nativeName, locale, dir: d, flag, script };
  }).sort((x, y) => x.nativeName.localeCompare(y.nativeName, 'en'));
  const sorted = Object.fromEntries(Object.keys(courses).sort().map((k) => [k, courses[k]]));
  writeFileSync(path.join(CONTENT, 'catalog.json'), JSON.stringify({ version: 3, languages, courses: sorted }, null, 1));
  console.log(Object.keys(sorted).length, 'of 210 pairs have sentence lessons;', readdirSync(OUT).length, 'new files');
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
