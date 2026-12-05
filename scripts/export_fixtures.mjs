// Runs the JS engine on fixed inputs and writes what it returns to
// test/fixtures/engine/*.json. The Dart port in lib/engine/ must reproduce
// every one of these results (see test/engine/).
//
//   TZ=UTC node scripts/export_fixtures.mjs           a sample, kept in git
//   TZ=UTC node scripts/export_fixtures.mjs --full <dir>  every course sentence
//                                                       (about 30 MB, not kept)
//
// TZ=UTC is required: day keys and streaks use local dates, and the Dart
// tests replay them with UTC dates.

import { readFileSync, readdirSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

import * as fsrs from '../app/fsrs.js';
import * as text from '../app/text.js';
import * as store from '../app/store.js';
import * as pairs from '../app/pairs.js';

if (new Date(0).getTimezoneOffset() !== 0) {
  console.error('Run with TZ=UTC so day keys match the Dart tests.');
  process.exit(1);
}

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const fullAt = process.argv.indexOf('--full');
const full = fullAt > 0;
const out = full ? process.argv[fullAt + 1] : join(root, 'test/fixtures/engine');
if (!out) throw new Error('--full needs a folder');
// The sample takes every n-th sentence of the sorted list, so every length and script shows up.
const every = (list, n) => (full ? list : list.filter((_, i) => i % n === 0));
mkdirSync(out, { recursive: true });
const write = (name, data) => {
  writeFileSync(join(out, name), JSON.stringify(data) + '\n');
  console.log(`${name}: ${JSON.stringify(data).length} bytes`);
};

// A small seeded generator, so the fixtures are the same on every run.
function rng(seed) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const T0 = Date.UTC(2026, 0, 15, 9, 30); // a fixed "now"
const MIN = 60_000;
const DAY = 86_400_000;

// ---------- FSRS ----------
{
  const rand = rng(45);
  const sequences = [];
  // Hand-picked paths first, then random ones.
  const fixed = [
    [[3, 0]],
    [[1, 0], [3, 10 * MIN], [3, DAY], [3, 3 * DAY], [3, 9 * DAY]],
    [[4, 0], [4, 4 * DAY], [4, 20 * DAY], [4, 90 * DAY], [4, 400 * DAY], [4, 2000 * DAY], [4, 9000 * DAY]],
    [[3, 0], [3, MIN], [3, MIN], [3, MIN]],
    [[2, 0], [1, 2 * DAY], [1, 10 * MIN], [2, DAY], [3, 5 * DAY]],
    [[3, 0], [3, 2 * DAY], [1, 30 * DAY], [3, 10 * MIN], [3, DAY]],
  ];
  for (let n = 0; n < 60; n++) {
    const steps = [];
    const len = 1 + Math.floor(rand() * 12);
    for (let i = 0; i < len; i++) {
      const rating = 1 + Math.floor(rand() * 4);
      const gaps = [0, MIN, 10 * MIN, 5 * 3600_000, DAY, 2 * DAY, 7 * DAY, 30 * DAY, 200 * DAY];
      steps.push([rating, i === 0 ? 0 : gaps[Math.floor(rand() * gaps.length)] + Math.floor(rand() * 3600_000)]);
    }
    fixed.push(steps);
  }
  for (const steps of fixed) {
    let card = fsrs.newCard();
    let now = T0;
    const cards = [];
    for (const [rating, gap] of steps) {
      now += gap;
      card = fsrs.schedule(card, rating, now);
      cards.push({ ...card, maturity: fsrs.maturity(card), dueNow: fsrs.isDue(card, now), dueLater: fsrs.isDue(card, now + 400 * DAY) });
    }
    sequences.push({ start: T0, steps, cards });
  }
  const intervals = [];
  for (const s of [0.1, 0.4872, 1, 1.5, 2.2, 3.7145, 5, 13.8206, 21, 100, 1000, 50000, 1e6]) {
    for (const r of [0.8, 0.85, 0.9, 0.95, 0.97]) intervals.push({ s, r, days: fsrs.intervalFor(s, r) });
  }
  const recall = [];
  for (const s of [0.1, 1, 3.7, 21, 365]) for (const e of [-1, 0, 0.5, 1, 7, 30, 1000]) recall.push({ e, s, r: fsrs.retrievability(e, s) });
  write('fsrs.json', { sequences, intervals, recall });
}

// ---------- Text ----------
const catalog = JSON.parse(readFileSync(join(root, 'content/catalog.json'), 'utf8'));
const codes = catalog.languages.map((l) => l.code);
const localeOf = Object.fromEntries(catalog.languages.map((l) => [l.code, l.locale]));

/** Every target sentence of every course, keyed by target language. */
function sentences() {
  const by = Object.fromEntries(codes.map((c) => [c, new Set()]));
  const glosses = Object.fromEntries(codes.map((c) => [c, new Set()]));
  const add = (file, target, native) => {
    const data = JSON.parse(readFileSync(file, 'utf8'));
    for (const u of data.units ?? []) for (const l of u.lessons ?? []) for (const c of l.cards ?? []) {
      if (c.t) by[target].add(c.t);
      if (c.g && native) glosses[native].add(c.g);
    }
  };
  for (const c of codes) add(join(root, `content/${c}.json`), c, pairs.legacyNative(c));
  for (const f of readdirSync(join(root, 'content/pairs')).filter((f) => f.endsWith('.json'))) {
    const [native, target] = f.replace('.json', '').split('-');
    add(join(root, 'content/pairs', f), target, native);
  }
  return { by, glosses };
}

{
  const { by, glosses } = sentences();
  const rand = rng(7);
  const languages = {};
  for (const code of codes) {
    const locale = localeOf[code];
    const list = [...by[code]].sort();
    const notes = every([...glosses[code]].sort(), 40);
    const forms = (s) => ({ s, n: text.normalize(s, code), f: text.fold(s, code), k: text.tokenize(s, locale, code) });
    const shown = every(list, 15).map(forms);
    const typed = notes.map((s) => ({ s, n: text.normalize(s, code), f: text.fold(s, code) }));

    // Typed answers: the slips a learner really makes.
    const grades = [];
    const sample = every(list, 3).filter((_, i) => full || i % 25 === 0);
    for (const e of sample) {
      const chars = [...e];
      const mid = Math.floor(chars.length / 2);
      const answers = [
        e,
        e.toUpperCase(),
        e.replace(/[\p{P}\p{S}]/gu, '') + '  ',
        e.normalize('NFD').replace(/\p{M}/gu, ''),
        [...chars.slice(0, mid), ...chars.slice(mid + 1)].join(''),
        [...chars.slice(0, mid), chars[mid + 1] ?? '', chars[mid], ...chars.slice(mid + 2)].join(''),
        [...chars.slice(0, 2), 'x', ...chars.slice(3, mid), 'q', ...chars.slice(mid + 1)].join(''),
        list[Math.floor(rand() * list.length)],
        '',
        '   ',
      ];
      if (code === 'ar') answers.push(e.replace(/ /g, 'ـ ').replace(/ل/, 'لَ'));
      for (const a of answers) grades.push([a, e, text.gradeTyped(a, e, code)]);
    }

    // Speech: what a recogniser might return for the sentence.
    const spoken = [];
    for (const e of every(list, 5).filter((_, i) => full || i % 25 === 0)) {
      const toks = text.tokenize(e, locale, code);
      const join = (t) => text.joinTokens(t, code);
      const shuffled = [...toks].sort(() => rand() - 0.5);
      const heard = [
        e,
        join(toks).toLowerCase(),
        join(shuffled),
        join(toks.slice(1)),
        join([...toks, toks[0] ?? '']),
        join([...toks].reverse()),
        '',
      ];
      // The sentence's own tokens travel with it, as they will in the content files.
      for (const h of heard) spoken.push([h, e, toks, text.spokenMatch(h, e, locale, code)]);
    }
    languages[code] = { locale, shown, typed, grades, spoken };
  }

  const distances = [];
  for (const [a, b] of [['', ''], ['', 'abc'], ['abc', 'abc'], ['abc', 'acb'], ['kitten', 'sitting'], ['ca', 'abc'], ['naïve', 'naive'], ['日本語', '日本'], ['😀a', 'a😀'], ['straße', 'strasse']]) {
    distances.push([a, b, text.levenshtein(a, b)]);
  }
  write('text.json', { languages, distances });
}

// ---------- Store ----------
{
  const realNow = Date.now;
  Date.now = () => T0;
  const card = fsrs.schedule(fsrs.newCard(), 3, T0 - DAY);
  const raws = [
    null,
    1,
    'x',
    [],
    {},
    { v: 1, lang: 'es' },
    { v: '2' },
    { v: 2 },
    { v: 2, lang: 'es' },
    { v: 2, lang: 'en' },
    { v: 2, lang: 'ja', native: 'ar', nativeConfirmed: 'yes' },
    { v: 2, lang: 'fr', native: 'de', nativeConfirmed: true, onboarded: true, extra: { kept: [1, 2] } },
    { v: 2, settings: { goal: 20, theme: 'dark', newKey: 1 } },
    { v: 2, settings: null },
    { v: 2, settings: 'ab' },
    { v: 2, settings: [true] },
    { v: 2, courses: 'x' },
    { v: 2, courses: [] },
    { v: 2, courses: { es: null, fr: 3, de: [], it: {} } },
    {
      v: 2,
      lang: 'es',
      courses: {
        es: { cards: { es_1: card }, lessonsDone: ['es_basics_1'], started: T0 - 30 * DAY, words: [], skills: 'x', extra: 1 },
        'ja-ar': { cards: [], lessonsDone: 'nope', letters: { あ: { s: 1.5 } } },
      },
    },
    { v: 2, cosmetics: { owned: ['hat', 3, null, 'scarf'], worn: 'hat' } },
    { v: 2, cosmetics: { owned: 'hat', worn: 5 } },
    { v: 2, cosmetics: 'x' },
    { v: 2, activity: { '2026-01-14': 30, '2026-01-15': 12.5 } },
    { v: 2, activity: null },
    { v: 2, activity: [] },
    { v: 2, activity: 'x' },
  ];
  const validate = raws.map((raw) => ({ raw, out: store.validate(raw) }));

  const days = [];
  for (const ts of [0, T0, Date.UTC(2026, 1, 28, 23, 59, 59, 999), Date.UTC(2028, 1, 29, 0, 0), Date.UTC(1999, 11, 31, 12), Date.UTC(2026, 9, 25, 1, 30)]) days.push([ts, store.dayKey(ts)]);

  const k = (offset) => store.dayKey(T0 - offset * DAY);
  const streaks = [];
  const acts = [
    {},
    { [k(0)]: 10 },
    { [k(1)]: 10 },
    { [k(0)]: 10, [k(1)]: 5, [k(2)]: 1, [k(4)]: 9 },
    { [k(1)]: 10, [k(2)]: 5 },
    { [k(2)]: 10 },
    { [k(0)]: 0, [k(1)]: 3 },
    { [k(0)]: 5, [k(1)]: 0, [k(2)]: 3 },
    Object.fromEntries(Array.from({ length: 400 }, (_, i) => [k(i), 1])),
    { '2026-03-01': 4, '2026-02-28': 4, '2026-02-27': 4 },
    { '2028-03-01': 4, '2028-02-29': 4, '2028-02-28': 4 },
    { '2026-01-01': 2, '2025-12-31': 2 },
  ];
  const nows = [T0, Date.UTC(2026, 2, 1, 8), Date.UTC(2028, 2, 1, 8), Date.UTC(2026, 0, 1, 23)];
  for (const a of acts) for (const now of nows) streaks.push([a, now, store.streak(a, now)]);

  // A backup written by the web app, as the learner would restore it.
  const memory = new Map();
  const s = store.createStore({ getItem: (key) => memory.get(key) ?? null, setItem: (key, v) => memory.set(key, v), removeItem: (key) => memory.delete(key) });
  s.update((st) => ({ ...st, lang: 'es', native: 'en', onboarded: true, courses: { es: { ...store.emptyProgress(), cards: { es_1: card } } } }));
  s.addXp(20, T0);
  s.addXp(5, T0 + 3600_000);
  s.addXp(7, T0 + DAY);
  const backup = s.exportJSON();

  Date.now = realNow;
  write('store.json', { now: T0, key: store.STORAGE_KEY, defaultState: (Date.now = () => T0, store.defaultState()), emptyProgress: store.emptyProgress(), validate, days, streaks, backup });
  Date.now = realNow;
}

// ---------- Pairs ----------
{
  const keys = [];
  for (const native of codes) for (const target of codes) {
    keys.push({ native, target, key: pairs.courseKey(native, target), url: pairs.courseUrl(native, target), isPair: pairs.isPair(native, target, codes) });
  }
  const parsed = ['es', 'en', 'ja-ar', 'en-de', 'ms', 'ar-en'].map((key) => ({ key, ...pairs.parseKey(key) }));
  const letters = { code: 'ja', words: [{ t: 'あ', g: 'ah' }], groups: [{ items: [{ c: 'あ', ex: { t: 'あめ', g: 'rain' } }, { c: 'い' }] }] };
  const lettersFor = ['en', 'ar', 'es'].map((native) => ({ native, out: pairs.lettersFor(letters, native) }));
  write('pairs.json', { keys, parsed, letters, lettersFor, nulls: [pairs.courseKey(null, 'es'), pairs.courseKey('en', '')] });
}
