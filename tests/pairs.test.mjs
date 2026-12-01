import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { courseKey, courseUrl, isPair, lettersFor, makeCourse, parseKey, sentenceCourse } from '../app/pairs.js';
import { createStore, defaultState, emptyProgress, validate, STORAGE_KEY } from '../app/store.js';
import { spread } from '../scripts/build_pairs.mjs';

const CODES = ['es', 'fr', 'de', 'it', 'pt', 'ar', 'ja', 'zh', 'ko', 'ru', 'hi', 'th', 'ms', 'tl', 'en'];
const catalog = JSON.parse(readFileSync(new URL('../content/catalog.json', import.meta.url)));
const all = CODES.flatMap((n) => CODES.filter((t) => t !== n).map((t) => [n, t]));
const memory = (save) => {
  const m = new Map(save ? [[STORAGE_KEY, JSON.stringify(save)]] : []);
  return { getItem: (k) => m.get(k) ?? null, setItem: (k, v) => m.set(k, v), removeItem: (k) => m.delete(k) };
};

test('every pair has its own key, and keys read back', () => {
  assert.equal(new Set(all.map(([n, t]) => courseKey(n, t))).size, 210);
  for (const [native, target] of all) assert.deepEqual(parseKey(courseKey(native, target)), { native, target });
  assert.equal(courseKey('en', 'es'), 'es');
  assert.equal(courseKey('ms', 'en'), 'en');
  assert.equal(courseKey('ar', 'fr'), 'fr-ar');
  assert.equal(courseKey(null, 'fr'), null);
  assert.equal(isPair('en', 'en', CODES), false);
});

test('nothing is preselected for a new learner', () => {
  const s = defaultState();
  assert.equal(s.native, null);
  assert.equal(s.lang, null);
  assert.deepEqual(s.courses, {});
  assert.equal(validate({ v: 2 }).native, null);
});

test('old saves and backups keep every course and card', () => {
  const p = { ...emptyProgress(), cards: { es_a: { state: 'review', s: 3 } }, words: { one: { state: 'review' } }, lessonsDone: ['es_basics_1'] };
  for (const [lang, native] of [['es', 'en'], ['ar', 'en'], ['en', 'ms']]) {
    const save = { v: 2, lang, onboarded: true, courses: { [lang]: p, ja: p }, activity: { '2026-11-30': 40 } };
    const store = createStore(memory(save));
    const s = store.get();
    assert.equal(s.native, native);
    assert.equal(s.nativeConfirmed, false, 'asked once');
    assert.deepEqual(s.courses[courseKey(s.native, s.lang)], p);
    assert.deepEqual(s.courses.ja, p);
    const other = createStore(memory());
    other.importJSON(JSON.stringify(save));
    assert.equal(other.get().native, native);
    assert.deepEqual(other.get().courses, s.courses);
  }
});

test('a chosen native language is never overwritten', () => {
  const s = validate({ v: 2, native: 'fr', nativeConfirmed: true, lang: 'ar', courses: {} });
  assert.equal(s.native, 'fr');
  assert.equal(s.nativeConfirmed, true);
});

test('every one of the 210 pairs opens: sentences from a file that exists, or words only', () => {
  const pairs = new Set(readdirSync(new URL('../content/pairs', import.meta.url)));
  for (const [native, target] of all) {
    const has = sentenceCourse(catalog, native, target);
    const url = courseUrl(native, target);
    if (url.includes('/pairs/')) assert.equal(!!has, pairs.has(`${native}-${target}.json`), `${native}-${target}`);
    const course = makeCourse(catalog, native, target, null);
    assert.equal(course.code, target);
    assert.equal(course.native, native);
    assert.equal(course.meaning.locale, catalog.languages.find((l) => l.code === native).locale);
    assert.deepEqual(course.units, []);
  }
});

test('letter notes never show meanings in a language the learner did not choose', () => {
  const ko = JSON.parse(readFileSync(new URL('../content/letters/ko.json', import.meta.url)));
  assert.equal(lettersFor(ko, 'en'), ko);
  const fr = lettersFor(ko, 'fr');
  assert.ok(fr.words.length && fr.words.every((w) => w.g === '' && w.t));
  assert.ok(fr.groups.flatMap((g) => g.items).every((i) => !i.ex || i.ex.g === ''));
  assert.ok(ko.words.every((w) => w.g), 'the original is unchanged');
});

test('the app never assumes English is the learner\'s language', () => {
  const dir = new URL('../app/', import.meta.url);
  for (const f of readdirSync(dir).filter((x) => x.endsWith('.js') && x !== 'pairs.js')) {
    const src = readFileSync(new URL(f, dir), 'utf8');
    assert.doesNotMatch(src, /gloss\s*===|\bGLOSS_NAME\b|native\s*(\?\?|\|\||=|:)\s*'en'/, f);
  }
});

test('meanings are always marked with the learner\'s language', () => {
  for (const f of ['main', 'activities', 'exercises', 'words-view', 'letters-view']) {
    const src = readFileSync(new URL(`../app/${f}.js`, import.meta.url), 'utf8');
    assert.doesNotMatch(src, /h\('[^']*', \{\}, (?:\w+|l\.ex)\.g\)/, f);
  }
});

test('large pairs are cut to an even, repeatable spread from easy to hard', () => {
  const items = Array.from({ length: 1000 }, (_, i) => ({ target: `s${i}`, n: i % 7, d: i }));
  const a = spread('food', items);
  assert.equal(a.length, 40);
  assert.equal(spread('conversation', items).length, 80);
  assert.deepEqual(a, spread('food', items));
  assert.ok(a.every((x, i) => !i || x.d > a[i - 1].d));
  assert.equal(spread('food', items.slice(0, 5)).length, 5);
});
