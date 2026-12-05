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
import * as session from '../app/session.js';
import * as practice from '../app/practice.js';
import { visibleSteps } from '../app/stairs.js';
import * as fun from '../app/fun.js';
import * as keyboard from '../app/keyboard.js';
import * as rules from '../app/rules.js';
import * as words from '../app/words.js';
import * as letters from '../app/letters.js';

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

// ---------- Lessons, reviews and practice ----------
// A simulated learner takes lessons and reviews over several days. Each step
// records the progress it started from, so the Dart replay of one step never
// depends on its own earlier results.
{
  const realNow = Date.now;
  Date.now = () => T0;
  const courses = [
    { name: 'es', file: 'content/es.json', code: 'es', locale: 'es-ES' },
    { name: 'ja', file: 'content/ja.json', code: 'ja', locale: 'ja-JP' },
    { name: 'ar', file: 'content/ar.json', code: 'ar', locale: 'ar' },
    { name: 'ar-ja', file: 'content/pairs/ar-ja.json', code: 'ja', locale: 'ja-JP' },
  ].map((c) => ({ ...c, locale: localeOf[c.code] }));

  const lessons = [];
  const practices = [];
  const helpers = [];
  for (const c of courses) {
    const file = JSON.parse(readFileSync(join(root, c.file), 'utf8'));
    const course = { code: c.code, locale: c.locale, units: file.units };
    const index = session.indexCourse(course);
    const pick = rng(c.name.length * 31 + 7);
    let progress = store.emptyProgress();
    let now = T0;
    const states = [];
    for (let step = 0; step < 14; step++) {
      const mode = step % 4 === 3 ? 'review' : 'lesson';
      const tts = step % 2 === 0;
      const seed = now + step;
      const before = progress;
      const s = session.buildSession({ course, index, progress, mode, now, caps: { tts }, seed });
      const record = { course: c.name, step, mode, tts, now, seed, progress: before, session: s };
      if (s) {
        const runner = new session.SessionRunner(s);
        const answers = [];
        let mid = null;
        while (!runner.done) {
          const it = runner.current;
          const x = pick();
          const r = it.type === 'intro' ? 'seen' : x < 0.6 ? 'correct' : x < 0.75 ? 'almost' : 'wrong';
          answers.push(r);
          runner.answer(r);
          // snapshot() shares the live queue, so copy it as it is now.
          if (answers.length === 5) mid = JSON.parse(JSON.stringify(runner.snapshot()));
        }
        const at = now + 5 * 60_000;
        Object.assign(record, { answers, mid, ratings: runner.ratings(), end: runner.snapshot(), progressAfter: null, at });
        record.progressAfter = runner.commit(before, at);
        Object.assign(record, { xp: runner.xp, accuracy: runner.accuracy });
        progress = record.progressAfter;
      }
      lessons.push(record);
      states.push(progress);
      now += [10 * MIN, 5 * 3600_000, DAY, 3 * DAY][step % 4];
    }
    // Deck figures and lesson practice on the final state.
    const last = states[states.length - 1];
    helpers.push({ kind: 'deck', course: c.name, progress: last, now, out: session.deckStats(last, now) });
    const done = index.lessons[0];
    helpers.push({ kind: 'lessonPractice', course: c.name, lesson: done.id, progress: last, seed: 77, tts: true, out: (() => {
      const rand = rng(77);
      const caps = { tts: true, typing: session.LATIN_TYPING.has(c.code) };
      const ids = session.shuffle(done.cards, rand);
      return { mode: 'practice', lessonId: null, code: c.code, items: ids.map((id) => ({ type: session.reviewType(last.cards[id], { ...caps, typing: caps.typing }, rand), id, review: true })), newIds: [], reviewIds: ids, caps };
    })() });

    // Practice on three states: early, middle and last.
    for (const [k, p] of [[1, states[1]], [6, states[6]], [13, last]]) {
      for (const skill of ['read', 'listen', 'write', 'speak', 'mistakes']) {
        const acts = skill === 'mistakes' ? ['mix'] : ['mix', ...practice.activitiesFor(skill, c.code).map((a) => a.id)];
        for (const activity of acts) {
          for (const length of ['short', 'normal']) {
            for (const caps of [{ tts: true, typing: true, recorder: true }, { tts: false, typing: false, recorder: false }]) {
              const seed = 1000 + k * 7 + practices.length;
              const s = practice.buildPractice({ course, index, progress: p, skill, activity, length, caps, seed });
              const rec = { course: c.name, state: k, skill, activity, length, caps, seed, now, session: s };
              if (s && length === 'short' && caps.tts) {
                const runner = new session.SessionRunner(s);
                const answers = [];
                while (!runner.done) {
                  const x = pick();
                  const r = x < 0.6 ? 'correct' : x < 0.75 ? 'almost' : 'wrong';
                  const tally = s.items[runner.pos]?.ids && x > 0.5 ? { n: 4, ok: 3 } : null;
                  answers.push([r, tally]);
                  runner.answer(r, tally);
                }
                Object.assign(rec, { answers, end: runner.snapshot(), committed: runner.commit(p, now) });
              }
              practices.push(rec);
            }
          }
        }
      }
      practices.push({ course: c.name, state: k, progressOnly: true, progress: p });
    }

    // Word-level helpers on real sentences.
    const cards = [...index.cards.values()];
    const rand = rng(5);
    for (const card of cards.filter((_, i) => i % 23 === 0).slice(0, 40)) {
      const toks = text.tokenize(card.t, c.locale, c.code);
      const pool = cards.filter((x) => x.unitId === card.unitId && x.id !== card.id);
      const seed = Math.floor(rand() * 1e9);
      const r = () => rng(seed);
      helpers.push({
        kind: 'card', course: c.name, id: card.id, seed,
        gapIndex: practice.gapIndex(toks, r()),
        gapParts: practice.gapParts(card.t, toks, Math.floor(toks.length / 2)),
        wordOptions: toks.length ? practice.wordOptions(toks[0], pool, course, r()) : null,
        spellTiles: practice.spellTiles(card.t, pool, r()),
        swapWord: practice.swapWord(card, pool, course, r()),
        splitHalf: practice.splitHalf(card.t, course),
        distractorsT: session.distractors(card, pool, 3, 't', c.code, r()),
        distractorsG: session.distractors(card, pool, 3, 'g', c.code, r()),
        // main.js: what a build item shows, and its tiles (decoys from the same unit).
        shownBuild: toks.length < 2 ? 'recall' : 'build',
        tiles: (() => {
          const decoyPool = [...new Set(pool.flatMap((x) => text.tokenize(x.t, c.locale, c.code)))];
          return session.buildTiles(toks, decoyPool, r(), toks.length > 6 ? 1 : 2);
        })(),
      });
    }
  }

  const rngs = [0, 1, 42, T0, 2 ** 32 + 5, 2 ** 40 + 3, -1].map((seed) => {
    const r = rng(seed);
    const ours = session.rng(seed);
    return { seed, values: Array.from({ length: 50 }, () => ours()), check: r() };
  });
  const shuffles = [0, 3, 99].map((seed) => ({ seed, out: session.shuffle(Array.from({ length: 20 }, (_, i) => i), session.rng(seed)) }));
  const ids = [['es', 'Hola'], ['ja', '日本語を話します。'], ['th', 'สวัสดี'], ['en', '😀 emoji 𝄞'], ['ar', 'مرحبا'], ['es', '']].map(([code, t]) => ({ code, t, id: session.customCardId(code, t) }));
  const custom = [
    [store.emptyProgress(), 'es', { t: '  Hola amigo  ', g: 'Hi friend' }],
    [store.emptyProgress(), 'es', { t: '   ', g: 'x' }],
    [store.emptyProgress(), 'ja', { t: 'あ'.repeat(250), g: 'g'.repeat(400) }],
  ].map(([p, code, card]) => ({ progress: p, code, card, out: session.addCustomCard(p, code, card, T0) }));
  const again = custom[0].out.progress;
  custom.push({ progress: again, code: 'es', card: { t: 'Hola amigo', g: 'other' }, out: session.addCustomCard(again, 'es', { t: 'Hola amigo', g: 'other' }, T0) });

  const steps = [];
  for (const total of [0, 1, 4, 5, 6, 12, 40]) for (const at of [0, 1, 3, 5, 11, 39]) for (const all of [false, true]) steps.push({ total, at, all, out: visibleSteps(total, at, { all }) });

  const skillsIn = [
    [null, { read: { n: 3, ok: 2 } }],
    [{ read: { n: 9, ok: 9, last: 5 } }, { read: { n: 2, ok: 1 }, write: { n: 0, ok: 0 }, bogus: { n: 3, ok: 3 } }],
    [{ listen: { n: 'x' } }, { listen: { n: 1, ok: 1 } }],
  ].map(([stored, tries]) => ({ stored, tries, out: practice.mergeSkills(stored, tries, T0) }));
  const summaries = [null, {}, { n: 9, ok: 9 }, { n: 10, ok: 7 }, { n: 15, ok: 11, last: 3 }, { n: 3, ok: 1 }].map((e) => ({ entry: e, out: practice.skillSummary(e) }));

  // A saved place, checked as the app checks it before offering to continue.
  const firstLesson = lessons.find((l) => l.session && l.mode === 'lesson' && l.answers.length > 6);
  const resumeRunner = session.SessionRunner.restore(firstLesson.session, firstLesson.mid);
  const point = session.resumePoint('es', firstLesson.session, resumeRunner, T0);
  const resume = [
    [point, 'es', 'lesson', firstLesson.progress, T0 + 1000],
    [point, 'es', 'review', firstLesson.progress, T0 + 1000],
    [point, 'fr', 'lesson', firstLesson.progress, T0 + 1000],
    [point, 'es', 'lesson', firstLesson.progress, T0 + 13 * 3600_000],
    [point, 'es', 'lesson', firstLesson.progress, T0 - 1],
    [point, 'es', 'lesson', { ...firstLesson.progress, lessonsDone: [firstLesson.session.lessonId] }, T0 + 1000],
    [{ ...point, runner: { ...point.runner, pos: 0 } }, 'es', 'lesson', firstLesson.progress, T0 + 1000],
    [{ ...point, v: 2 }, 'es', 'lesson', firstLesson.progress, T0 + 1000],
    [null, 'es', 'lesson', firstLesson.progress, T0],
  ].map(([saved, key, mode, p, at], i) => ({ saved, key, mode, progress: p, now: at, gone: i === 0 ? null : undefined, out: !!session.resumable(saved, key, mode, p, at) }));
  resume.push({ saved: point, key: 'es', mode: 'lesson', progress: firstLesson.progress, now: T0 + 1000, gone: point.runner.queue[0].id, out: !!session.resumable(point, 'es', 'lesson', firstLesson.progress, T0 + 1000, (id) => id !== point.runner.queue[0].id) });

  Date.now = realNow;
  write('lessons.json', { lessons, helpers, rngs, shuffles, ids, custom, steps, skills: skillsIn, summaries, resume, point });
  write('practice.json', { practices });
}

// ---------- Fun, keyboard and exercise rules ----------
// Each case calls the web app's own functions (fun.js, keyboard.js, rules.js).
{
  const catalog = JSON.parse(readFileSync(join(root, 'content/catalog.json'), 'utf8'));
  const scriptOf = (c) => catalog.languages.find((l) => l.code === c)?.script;
  const scripts = Object.fromEntries(catalog.languages.map((l) => [l.code, l.script]));
  const daily = JSON.parse(readFileSync(join(root, 'content/daily.json'), 'utf8')).phrases;
  const funnyData = JSON.parse(readFileSync(join(root, 'content/funny.json'), 'utf8'));
  const courseFile = (c) => JSON.parse(readFileSync(join(root, `content/${c}.json`), 'utf8'));
  const sentencesOf = (file) => file.units.flatMap((u) => u.lessons.flatMap((l) => l.cards.map((c) => c.t)));
  const plain = (v) => JSON.parse(JSON.stringify(v));

  // The week: every weekday as "now", every target and first day, odd stored values too.
  const pickA = rng(11);
  const activity = {};
  for (let d = -20; d < 20; d++) {
    const x = pickA();
    activity[store.dayKey(T0 + d * DAY)] = x < 0.45 ? 0 : Math.round(x * 40);
  }
  // Damaged saves: numbers as text, flags and gaps, as JavaScript's `> 0` reads them.
  [String(5), ' 2 ', 'x', '', true, false, null].forEach((v, i) => (activity[store.dayKey(T0 + (i * 3 - 9) * DAY)] = v));
  const weeks = [];
  for (let d = -9; d < 9; d++) {
    for (const target of [3, 5, 7]) {
      for (const firstDay of [1, 6, 7]) {
        const now = T0 + d * DAY + (d % 3) * 5 * 3600_000;
        weeks.push({ now, target, firstDay, out: fun.weekView(activity, target, now, firstDay) });
      }
    }
  }
  weeks.push({ now: T0, target: 5, firstDay: 1, empty: true, out: fun.weekView(undefined, 5, T0, 1) });

  // Landings over three courses: a seeded learner has finished some lessons.
  const landings = [];
  const duels = [];
  const dues = [];
  const others = [];
  for (const code of ['es', 'ja', 'ar']) {
    const file = courseFile(code);
    const index = session.indexCourse({ code, units: file.units });
    const pick = rng(code.charCodeAt(0) * 7 + code.charCodeAt(1));
    const progress = { cards: {}, lessonsDone: [] };
    const units = [...new Set(index.lessons.map((l) => l.unitId))].slice(0, 3);
    for (const l of index.lessons.filter((x) => units.includes(x.unitId))) {
      const x = pick();
      if (x < 0.25) continue;
      if (x > 0.4) progress.lessonsDone.push(l.id);
      for (const id of l.cards) {
        const y = pick();
        progress.cards[id] = y < 0.2 ? { state: 'new', due: T0 } : { state: 'review', due: T0 + Math.round((y - 0.5) * 6 * DAY) };
      }
    }
    for (const unitId of units) {
      const flights = fun.flightsOf(index.lessons.filter((l) => l.unitId === unitId));
      flights.forEach((flight, f) => {
        const key = fun.landingKey(unitId, f);
        for (const typing of [false, true]) {
          const seed = landings.length + 3;
          landings.push({
            code, unitId, f, key, typing, seed,
            flight: flight.map((l) => l.id),
            open: fun.landingOpen(flight, progress.lessonsDone),
            session: plain(fun.landingSession({ course: { code }, flight, progress, key, caps: { tts: true, typing }, rand: rng(seed) })),
          });
        }
      });
    }
    for (let k = 0; k < 4; k++) dues.push({ code, now: T0 + k * 17 * 3600_000, out: fun.dueByTomorrow(progress, T0 + k * 17 * 3600_000) });
    for (const seed of [1, 2, 3]) duels.push({ code, seed, few: false, out: fun.duelCards(index, progress, rng(seed)) });
    const few = { cards: Object.fromEntries(Object.entries(progress.cards).slice(0, 4)), lessonsDone: [] };
    duels.push({ code, seed: 9, few: true, out: fun.duelCards(index, few, rng(9)) });

    // True or false: the other sentence, from pools of different sizes.
    const pool = [...index.cards.values()].slice(0, 30);
    for (let i = 0; i < 12; i++) {
      const card = pool[(i * 7) % pool.length];
      const size = [1, 2, 5, 30][i % 4];
      const seed = 100 + i;
      const got = rules.otherSentence(pool.slice(0, size), card, 'en', code, rng(seed));
      others.push({ code, card: card.id, size, seed, out: got ? got.id : null });
    }
    landings.push({ progressOf: code, progress });
  }
  const passed = [];
  for (let total = 0; total <= 8; total++) for (let missed = 0; missed <= total; missed++) passed.push({ total, missed, out: fun.landingPassed(total, missed) });

  // Outfits and the wardrobe.
  const outfits = [];
  for (let n = 0; n <= fun.OUTFITS.length; n++) {
    for (const key of ['u1#0', 'u2#3', 'unit-ö#1', '😀#2', '']) outfits.push({ owned: fun.OUTFITS.slice(0, n), key, out: fun.outfitFor(fun.OUTFITS.slice(0, n), key) });
  }
  const cosmetics = [null, undefined, {}, { owned: 'crown' }, { owned: ['crown', 'crown', 'nope', 3, 'star'], worn: 'star' }, { owned: ['cap'], worn: 'crown' }, { owned: [], worn: null }]
    .map((c) => ({ input: c ?? null, out: fun.cleanCosmetics(c) }));

  // Guess first: one lesson in each flight.
  const lessonPlan = { mode: 'lesson', lessonId: 'l1', code: 'es', items: [{ type: 'meaning', id: 'a' }, { type: 'intro', id: 'b' }, { type: 'intro', id: 'c' }], newIds: ['b', 'c'], reviewIds: [], caps: { tts: true, typing: true }, seed: 4 };
  const guesses = [0, 1, 2, 3, 7, 12, 13].map((i) => {
    const out = fun.markGuess(plain(lessonPlan), i);
    // The runner keeps the mark on its own copy of each step.
    return { index: i, session: lessonPlan, out, runner: plain(new session.SessionRunner(out).snapshot()) };
  });
  guesses.push({ index: 2, session: { ...lessonPlan, items: [{ type: 'meaning', id: 'a' }] }, out: fun.markGuess(plain({ ...lessonPlan, items: [{ type: 'meaning', id: 'a' }] }), 2) });

  // The daily phrase over two months, and its two quizzes.
  const days = [];
  for (let d = 0; d < 60; d++) {
    const now = T0 + d * DAY + (d % 5) * 4 * 3600_000;
    const p = fun.dailyPhrase(daily, now);
    days.push({ now, out: daily.indexOf(p) });
  }
  for (const n of [1, 3, 7]) days.push({ now: T0, first: n, out: fun.dailyPhrase(daily.slice(0, n), T0) === null ? -1 : daily.indexOf(fun.dailyPhrase(daily.slice(0, n), T0)) });
  const quizzes = [];
  const meanings = [];
  const codes = catalog.languages.map((l) => l.code);
  codes.forEach((target, i) => {
    const phrase = daily[(i * 5) % daily.length];
    for (const withScripts of [false, true]) {
      const skip = i % 2 ? ['en'] : [];
      const seed = 200 + i * 2 + (withScripts ? 1 : 0);
      quizzes.push({
        phrase: daily.indexOf(phrase), target, skip, withScripts, seed,
        out: fun.phraseQuiz(phrase, target, rng(seed), skip, withScripts ? scriptOf : undefined),
        same: fun.sameScript(phrase, target, scriptOf, skip),
      });
    }
    const seed = 300 + i;
    const got = fun.meaningQuiz(daily, phrase, target, rng(seed));
    meanings.push({ today: daily.indexOf(phrase), target, seed, out: got && got.map((p) => daily.indexOf(p)) });
  });
  quizzes.push({ phrase: -1, target: 'es', skip: [], withScripts: false, seed: 1, out: fun.phraseQuiz(null, 'es', rng(1)) });
  // Two days with the same sentence in the target language are offered once.
  const twin = [{ es: 'Hola.' }, { es: 'Hola.' }, { es: 'Adiós.' }];
  meanings.push({ custom: twin, today: 0, target: 'es', seed: 5, out: fun.meaningQuiz(twin, twin[0], 'es', rng(5))?.map((p) => twin.indexOf(p)) ?? null });

  // Sittings and the break note, through a day of sessions.
  const sittings = [];
  let s = null;
  let now = T0;
  const pickS = rng(77);
  for (let i = 0; i < 40; i++) {
    const before = s;
    now += Math.round(pickS() * 14 * MIN);
    const started = fun.sitting(before, now);
    const due = fun.breakDue(started, now);
    const told = due > 0 && pickS() < 0.5;
    const end = now + Math.round(pickS() * 8 * MIN);
    const ended = fun.sittingEnd(told ? { ...started, told: true } : started, end);
    sittings.push({ before, now, started, due, told, end, ended });
    s = ended;
  }
  for (const odd of [null, {}, { start: 'x', last: 'y' }, { start: T0, last: T0, told: 1 }, { start: T0, last: null }, { start: null, last: T0 }, { start: String(T0), last: ` ${T0 + 25 * MIN} ` }, { start: T0, last: '' }, { start: T0, last: true }, 0, '']) {
    const started = fun.sitting(odd, T0 + 30 * MIN);
    sittings.push({ before: odd, now: T0 + 30 * MIN, started, due: fun.breakDue(started, T0 + 30 * MIN), told: false, end: T0, ended: fun.sittingEnd(started, T0), oddDue: fun.breakDue(odd, T0 + 30 * MIN), oddEnded: fun.sittingEnd(odd, T0) });
  }

  const scores = [];
  const pickD = rng(5);
  for (let n = 0; n < 12; n++) {
    const rounds = Array.from({ length: n }, () => [pickD() < 0.6, pickD() < 0.5]);
    scores.push({ rounds, out: fun.duelScore(rounds) });
  }
  const funny = ['es', 'ja', 'ko', 'xx'].map((code) => ({ code, out: [...fun.funnySet(funnyData, code)] }));
  funny.push({ code: 'es', none: true, out: [...fun.funnySet(null, 'es')] });

  write('fun.json', { activity, weeks, landings, passed, outfits, cosmetics, guesses, days, quizzes, meanings, scripts, sittings, dues, duels, scores, funny });

  // Keyboard: Korean typed jamo by jamo, then erased, and every course's keys.
  const jamo = [...'ㄱㄴㄷㄹㅁㅂㅅㅇㅈㅊㅋㅌㅍㅎㄲㄸㅃㅆㅉㅏㅑㅓㅕㅗㅛㅜㅠㅡㅣㅐㅒㅔㅖ'];
  const typing = [];
  const pickK = rng(3);
  for (let n = 0; n < 60; n++) {
    let t = ['', 'a', '😀', '한', '닭', '와'][n % 6];
    const start = t;
    const keys = Array.from({ length: 2 + (n % 11) }, () => jamo[Math.floor(pickK() * jamo.length)]);
    const after = keys.map((k) => (t = keyboard.press(t, k, 'ko')));
    const erased = [];
    while (t) erased.push((t = keyboard.backspace(t)));
    typing.push({ start, keys, after, erased });
  }
  const pairs2 = ['ㅗㅏ', 'ㅗㅐ', 'ㅗㅣ', 'ㅜㅓ', 'ㅜㅔ', 'ㅜㅣ', 'ㅡㅣ', 'ㄱㅅ', 'ㄴㅈ', 'ㄴㅎ', 'ㄹㄱ', 'ㄹㅁ', 'ㄹㅂ', 'ㄹㅅ', 'ㄹㅌ', 'ㄹㅍ', 'ㄹㅎ', 'ㅂㅅ'];
  for (const p of pairs2) {
    for (const head of ['ㄱ', '가', '고', '구', '그', '갈', '갑', '간']) {
      let t = head;
      const keys = [...p, 'ㅏ'];
      const after = keys.map((k) => (t = keyboard.press(t, k, 'ko')));
      const erased = [];
      while (t) erased.push((t = keyboard.backspace(t)));
      typing.push({ start: head, keys, after, erased });
    }
  }
  const other = [['abc', 'd', 'es'], ['สวัส', 'ดี', 'th'], ['', 'ب', 'ar']].map(([t, k, code]) => ({ t, k, code, out: keyboard.press(t, k, code), back: keyboard.backspace(t + k) }));
  const keys = [];
  for (const code of ['ar', 'ru', 'hi', 'th', 'ko', 'es', 'ja', 'zh', 'xx']) {
    let list = [];
    try { list = sentencesOf(courseFile(code)); } catch { list = ['abc']; }
    const got = keyboard.keysFor(code, list);
    keys.push({ code, out: got, labels: got && got.map(keyboard.keyLabel) });
  }
  write('keyboard.json', { typing, other, keys });

  // Exercise rules.
  const rounds = [];
  for (let n = 0; n <= 6; n++) for (let ok = 0; ok <= n; ok++) rounds.push({ ok, n, out: rules.roundResult(ok, n) });
  const typed = ['exact', 'accent', 'typo', 'article', 'wrong', 'close', ''].map((g) => ({ g, out: rules.typedResult(g) }));
  const spells = [];
  const grades = [];
  const orders = [];
  for (const code of ['es', 'ja', 'ar', 'ko']) {
    const list = sentencesOf(courseFile(code)).filter((_, i) => i % 97 === 0).slice(0, 12);
    list.forEach((t, i) => {
      const answer = [...t];
      for (const mine of [t, t.toUpperCase(), answer.slice(1).join(''), t + '!', ` ${t} `, '']) spells.push({ code, answer, mine, out: rules.spellCorrect(mine, answer, code) });
      const words = t.split(' ');
      const cut = Math.max(1, Math.floor(words.length / 2));
      const shown = words.slice(0, cut).join(' ');
      const rest = words.slice(cut).join(' ');
      const wrongShown = [...words.slice(0, -1), 'xyz'].join(' ');
      const chars = [...rest];
      const mid = Math.floor(chars.length / 2);
      const typo = chars.map((c, j) => (j === mid ? 'q' : c)).join('');
      const swapped = chars.map((c, j) => (j === mid ? chars[mid + 1] ?? c : j === mid + 1 ? chars[mid] : c)).join('');
      const bare = t.normalize('NFD').replace(/\p{M}/gu, '');
      for (const value of [rest, t, rest.slice(0, -1), t.toLowerCase(), typo, swapped, bare, wrongShown, 'nada', '', shown]) {
        grades.push({ code, value, rest, whole: t, shown: wrongShown, finish: rules.finishItGrade(value, rest, t, code), fix: rules.fixItGrade(value, wrongShown, t, code) });
      }
      const heard = ['a', 'b', 'c', 'd', 'e'].slice(0, 2 + (i % 4));
      const picked = session.shuffle(heard, rng(i + 50));
      orders.push({ picked, heard, out: rules.orderScore(picked, heard) });
    });
  }
  orders.push({ picked: ['a', 'b', 'c'], heard: ['a', 'b'], out: rules.orderScore(['a', 'b', 'c'], ['a', 'b']) });
  write('rules.json', { rounds, typed, spells, grades, orders, others });
}

// ---------- Words and letters ----------
// Seeded learners go through word groups and letter groups with the web app's
// own words.js and letters.js; every plan, run and saved result is recorded.
{
  const realNow = Date.now;
  Date.now = () => T0;
  const catalog = JSON.parse(readFileSync(join(root, 'content/catalog.json'), 'utf8'));
  const localeOf = (c) => catalog.languages.find((l) => l.code === c).locale;
  const read = (f) => JSON.parse(readFileSync(join(root, f), 'utf8'));
  const plain = (v) => JSON.parse(JSON.stringify(v));
  const answerAll = (runner, pick, intro) => {
    const answers = [];
    while (!runner.done) {
      const x = pick();
      const r = intro(runner.current.type) ? 'seen' : x < 0.6 ? 'correct' : x < 0.78 ? 'almost' : 'wrong';
      answers.push(r);
      runner.answer(r);
    }
    return answers;
  };

  const oddDues = [1000.9, 1000.2, '999', 'x', 1000.9, null, 1000, ' 998 ', undefined, '', true];
  // Words: four courses for an English speaker, and one pair (Arabic speaker learning Japanese).
  const pairsW = [['en', 'es', 'content/es.json'], ['en', 'ja', 'content/ja.json'], ['en', 'ar', 'content/ar.json'], ['en', 'ko', 'content/ko.json'], ['ar', 'ja', 'content/pairs/ar-ja.json']];
  const lists = [];
  const wordRuns = [];
  const wordOpts = [];
  const wordEnds = [];
  for (const [native, target, file] of pairsW) {
    const course = { ...read(file), locale: localeOf(target) };
    const list = words.composeWords(read(`content/words/${target}.json`), read(`content/words/${native}.json`), course);
    const name = `${native}-${target}`;
    lists.push({ name, native, target, file, out: list });
    const pick = rng(name.length * 13 + target.charCodeAt(0));
    let progress = store.emptyProgress();
    let now = T0;
    for (let step = 0; step < 14; step++) {
      const tts = step % 3 !== 1;
      const caps = { tts, typing: true };
      const again = step === 12;
      const group = again ? list.groups[0] : step % 2 === 0 ? words.nextWordGroup(list, progress) : null;
      const seed = now + step;
      const before = progress;
      const s = words.buildWordSession({ words: list, progress, group, caps, now, seed });
      // Each step starts from the progress the step before saved (step 0: empty).
      const rec = { name, step, group: group ? list.groups.indexOf(group) : null, caps, now, seed, ...(step ? {} : { progress: before }), session: plain(s) };
      if (s) {
        const runner = new words.WordRunner(s);
        rec.answers = answerAll(runner, pick, (t) => t === 'wordIntro');
        rec.end = plain(runner.snapshot());
        rec.committed = runner.commit(before, now + 4 * MIN);
        rec.xp = runner.xp;
        progress = rec.committed;
      }
      wordRuns.push(rec);
      now += Math.round((0.5 + pick() * 2.5) * DAY);
    }
    const items = words.allWords(list);
    items.filter((_, i) => i % 9 === 0).forEach((item, i) => {
      for (const field of ['t', 'g']) wordOpts.push({ name, id: item.id, field, seed: i * 2 + (field === 'g' ? 1 : 0), out: words.wordOptions(item, list, field, rng(i * 2 + (field === 'g' ? 1 : 0))).map((o) => o.id) });
    });
    wordEnds.push({
      name, now, progress,
      states: items.map((i) => [i.id, words.wordState(progress, i), words.understood(progress, i), words.canProduce(progress, i)]),
      groups: list.groups.map((g) => words.groupDone(g, progress)),
      next: words.nextWordGroup(list, progress) ? list.groups.indexOf(words.nextWordGroup(list, progress)) : null,
      due: words.dueWords(list, progress, now).map((x) => [x.id, x.produce]),
      index: [...words.wordIndex(list).cards.values()].filter((_, i) => i % 7 === 0).map((c) => ({ id: c.id, t: c.t, g: c.g, say: c.say, word: c.word.id })),
    });
  }

  // Grading typed words, and where a word stands on its own.
  const grades = [];
  const gradeCases = { es: ['el perro', 'perro', 'la perro', 'El Perro', 'pero', 'gato', ''], fr: ["l'eau", 'eau', 'le eau', "l’eau", 'eaux'], de: ['der Hund', 'Hund', 'die Hund', 'Hunt'], it: ['il cane', 'cane', 'lo cane'], pt: ['o cão', 'cão', 'a cão'], ja: ['一', 'いち', 'いち。', 'に'], ko: ['하나', '하너', ''] };
  for (const [code, answers] of Object.entries(gradeCases)) {
    const list = read(`content/words/${code}.json`);
    const sample = list.groups.flatMap((g) => g.items).filter((_, i) => i % 11 === 0).slice(0, 6);
    for (const item of [...sample, { id: 'x', t: answers[0], ...(code === 'ja' ? { r: answers[1] } : {}) }]) {
      for (const a of [...answers, item.t, item.t.toUpperCase(), item.r ?? '']) grades.push({ code, item, answer: a, bare: words.bareWord(a, code), out: words.gradeWord(a, item, code) });
    }
  }
  const at = [['J’aimerais manger.', 'mer', 'fr'], ['La mer est belle.', 'mer', 'fr'], ['Semata-mata kerana dia.', 'mata', 'ms'], ['Mata saya sakit.', 'mata', 'ms'], ['私は水を飲む。', '水', 'ja'], ['İstanbul', 'stan', 'en'], ['Ein Haus, ein Hund.', 'hund', 'de'], ['El perro-lobo', 'perro', 'es'], ['ab', 'abc', 'en']]
    .map(([text, word, code]) => ({ text, word, code, out: words.wordAt(text, word, code) }));
  for (const { out: list, target } of lists) {
    for (const item of words.allWords(list).filter((i) => i.ex).slice(0, 8)) for (const x of item.ex) at.push({ text: x.t, word: words.bareWord(item.t, target), code: target, out: words.wordAt(x.t, words.bareWord(item.t, target), target) });
  }
  // Odd saved due times: fractions, text and gaps, sorted as JavaScript sorts them.
  const dueOrder = [];
  {
    const list = lists[0].out;
    const ids = words.allWords(list).slice(0, oddDues.length).map((i) => i.id);
    const progress = { words: Object.fromEntries(ids.map((id, k) => [id, k === 8 ? { state: 'review' } : { state: 'review', due: oddDues[k] }])) };
    dueOrder.push({ kind: 'words', name: lists[0].name, progress, now: 2000, out: words.dueWords(list, progress, 2000).map((x) => x.id) });
  }
  write('words.json', { lists, runs: wordRuns, options: wordOpts, ends: wordEnds, grades, at, dueOrder });

  // Letters: every set's parts, and seeded learners in seven scripts (and one Latin course).
  const sets = {};
  for (const code of catalog.languages.map((l) => l.code)) {
    const native = code === 'en' ? 'ms' : 'en';
    sets[code] = { native, out: pairs.lettersFor(read(`content/letters/${code}.json`), native) };
  }
  const parts = [];
  for (const [code, { out: set }] of Object.entries(sets)) {
    const texts = new Set([...letters.allItems(set).flatMap((i) => [i.l, ...(typeof i.say === 'string' ? [i.say] : []), ...(i.ex?.w ? [i.ex.w] : [])]), ...set.words.map((w) => w.w)]);
    parts.push({ code, texts: [...texts], out: [...texts].map((t) => letters.partsOf(t, code)) });
  }
  parts.push({ code: 'ar', texts: ['بِ', 'كِتَاب', 'Hi! 1+1'], out: ['بِ', 'كِتَاب', 'Hi! 1+1'].map((t) => letters.partsOf(t, 'ar')) });
  const letterRuns = [];
  const letterOpts = [];
  const letterEnds = [];
  const alike = [];
  for (const code of ['ko', 'ar', 'ja', 'zh', 'th', 'hi', 'ru', 'es']) {
    const set = sets[code].out;
    const pick = rng(code.charCodeAt(0) * 31 + code.charCodeAt(1));
    let progress = store.emptyProgress();
    let now = T0;
    for (let step = 0; step < 14; step++) {
      const caps = { tts: step % 4 !== 2, typing: false };
      const again = step === 12;
      const group = again ? set.groups[0] : step % 2 === 0 ? letters.nextGroup(set, progress) : null;
      const seed = now + step;
      const before = progress;
      const s = letters.buildLetterSession({ letters: set, progress, group, caps, now, seed });
      const rec = { code, step, group: group ? set.groups.indexOf(group) : null, caps, now, seed, ...(step ? {} : { progress: before }), session: plain(s) };
      if (s) {
        const runner = new letters.LetterRunner(s);
        rec.answers = answerAll(runner, pick, (t) => t === 'letterIntro');
        rec.end = plain(runner.snapshot());
        rec.committed = runner.commit(before, now + 3 * MIN);
        rec.xp = runner.xp;
        progress = rec.committed;
      }
      letterRuns.push(rec);
      now += Math.round((0.5 + pick() * 2.5) * DAY);
    }
    const items = letters.allItems(set);
    items.filter((_, i) => i % 5 === 0).forEach((item, i) => {
      for (const by of ['sound', 'shape']) letterOpts.push({ code, l: item.l, by, seed: i * 2 + (by === 'shape' ? 1 : 0), out: letters.letterOptions(item, set, code, by, rng(i * 2 + (by === 'shape' ? 1 : 0))).map((o) => o.l) });
    });
    const g0 = set.groups[0].items;
    for (const a of g0) for (const b of g0) alike.push({ code, a: a.l, b: b.l, out: letters.soundsAlike(a, b, code) });
    const extra = set.groups[1]?.items.map((i) => i.l) ?? [];
    letterEnds.push({
      code, now, progress,
      groups: set.groups.map((g) => letters.groupProgress(g, progress)),
      next: letters.nextGroup(set, progress) ? set.groups.indexOf(letters.nextGroup(set, progress)) : null,
      due: letters.dueLetters(set, progress, now).map((i) => i.l),
      met: items.map((i) => letters.isMet(progress, i.l)),
      readable: letters.readableWords(set, progress, code).map((w) => w.w),
      readableWith: { extra, out: letters.readableWords(set, store.emptyProgress(), code, extra).map((w) => w.w) },
      index: [...letters.letterIndex(set).cards.values()].filter((_, i) => i % 5 === 0).map((c) => ({ id: c.id, t: c.t, g: c.g, say: c.say ?? null })),
    });
  }
  Date.now = realNow;
  const letterDue = [];
  {
    const set = sets.ko.out;
    const ls = letters.allItems(set).slice(0, oddDues.length).map((i) => i.l);
    const progress = { letters: Object.fromEntries(ls.map((l, k) => [l, k === 8 ? { state: 'review' } : { state: 'review', due: oddDues[k] }])) };
    letterDue.push({ code: 'ko', progress, now: 2000, out: letters.dueLetters(set, progress, 2000).map((i) => i.l) });
  }
  write('letters.json', { sets, parts, runs: letterRuns, options: letterOpts, alike, ends: letterEnds, dueOrder: letterDue });
}
