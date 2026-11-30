import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { schedule, newCard } from '../app/fsrs.js';
import { indexCourse, nextLesson, buildSession, SessionRunner, deckStats, dueIds } from '../app/session.js';
import { skillOf, mergeSkills, skillSummary, buildPractice, gapIndex, gapParts, wordOptions, spellTiles, swapWord, splitHalf, activitiesFor, ACTIVITIES, mistakeIds, unavailable, SKILLS, MIN_TRIES, CHARACTER_TILES } from '../app/practice.js';
import { addJamo, backspace, keysFor, press } from '../app/keyboard.js';
import { createStore, emptyProgress, STORAGE_KEY, validate } from '../app/store.js';
import { gradeTyped, tokenize, normalize } from '../app/text.js';

const T0 = Date.UTC(2026, 10, 1, 9);
const CODES = ['es', 'fr', 'de', 'it', 'pt', 'ar', 'ja', 'zh', 'ko', 'ru', 'hi', 'th', 'ms', 'tl', 'en'];
const load = (c) => JSON.parse(readFileSync(new URL(`../content/${c}.json`, import.meta.url)));
const courses = Object.fromEntries(CODES.map((c) => [c, load(c)]));
const caps = { tts: true, recorder: true };
const met = (index, n = 30) => ({ ...emptyProgress(), cards: Object.fromEntries([...index.cards.keys()].slice(0, n).map((id) => [id, schedule(newCard(), 3, T0)])) });

test('recognising or ordering given words is never recorded as writing or speaking', () => {
  for (const t of ['meaning', 'match', 'flash', 'spot']) assert.equal(skillOf(t), 'read');
  for (const t of ['soundMatch', 'order', 'trueFalse', 'dictate']) assert.equal(skillOf(t), 'listen');
  for (const t of ['type', 'spell', 'finishIt', 'fixIt']) assert.equal(skillOf(t), 'write');
  assert.equal(skillOf('speak'), 'speak');
  for (const t of ['speak', 'sayIt', 'sayThree']) assert.equal(skillOf(t), 'speak');
  for (const t of ['intro', 'preview', 'wordIntro']) assert.equal(skillOf(t), null);
  assert.equal(skillOf('compose'), null, 'a self-checked sentence is never scored');
});

test('a percentage appears only after enough first tries', () => {
  assert.equal(skillSummary({ n: MIN_TRIES - 1, ok: 9 }).percent, null);
  assert.equal(skillSummary({ n: 20, ok: 15 }).percent, 75);
  assert.deepEqual(skillSummary(undefined), { n: 0, ok: 0, last: null, percent: null });
  const m = mergeSkills({ read: { n: 5, ok: 4, last: 1 } }, { read: { n: 2, ok: 1 }, bogus: { n: 9, ok: 9 } }, T0);
  assert.deepEqual(m.read, { n: 7, ok: 5, last: T0 });
  assert.equal(m.bogus, undefined);
});

test('every skill builds a session in all 15 courses', () => {
  for (const code of CODES) {
    const course = courses[code];
    const index = indexCourse(course);
    for (const skill of SKILLS) {
      const s = buildPractice({ course, index, progress: met(index), skill, caps, seed: 5 });
      assert.ok(s && s.items.length >= 4, `${code} ${skill}`);
      for (const it of s.items) if (it.type !== 'compose' && it.type !== 'preview') assert.equal(skillOf(it.type), skill, `${code} ${skill} ${it.type}`);
      assert.equal(s.items.filter((it) => it.type === 'compose').length, skill === 'write' ? 1 : 0);
    }
  }
});

test('practice never changes review dates and only counts first tries', () => {
  const course = courses.es;
  const index = indexCourse(course);
  const progress = met(index);
  const s = buildPractice({ course, index, progress, skill: 'read', activity: 'spot', caps, seed: 9 });
  const run = new SessionRunner(s);
  let first = true;
  while (!run.done) (run.answer(first ? 'wrong' : 'correct'), (first = false));
  const out = run.commit(progress, T0 + 1000);
  assert.deepEqual(out.cards, progress.cards);
  assert.equal(out.skills.read.n, s.items.length, 'the retry is not a first try');
  assert.equal(out.skills.read.ok, s.items.length - 1);
  assert.deepEqual(mistakeIds(out, index), [s.items[0].id]);
  // Answered right first time in "missed sentences": it leaves the list.
  const again = new SessionRunner(buildPractice({ course, index, progress: out, skill: 'mistakes', caps }));
  while (!again.done) again.answer('correct');
  assert.deepEqual(mistakeIds(again.commit(out, T0 + 2000), index), []);
});

test('a "not yet" speaking rating is no mistake, and skipping records nothing or XP', () => {
  const course = courses.ko;
  const index = indexCourse(course);
  const progress = met(index);
  const run = new SessionRunner(buildPractice({ course, index, progress, skill: 'speak', activity: 'sayIt', caps }));
  run.answer('wrong');
  const afterNotYet = run.xp;
  run.answer('correct');
  assert.equal(run.xp, afterNotYet * 2, 'both ratings earn the same');
  while (!run.done) run.skip();
  const out = run.commit(progress, T0);
  assert.deepEqual(out.mistakes, {});
  assert.deepEqual({ n: out.skills.speak.n, ok: out.skills.speak.ok }, { n: 2, ok: 1 });
  const skipped = new SessionRunner(buildPractice({ course, index, progress, skill: 'speak', caps }));
  while (!skipped.done) skipped.skip();
  skipped.commit(progress, T0);
  assert.equal(skipped.xp, 0);
});

test('lessons never move the skill numbers, and words or letters never count as sentences', () => {
  const course = courses.es;
  const index = indexCourse(course);
  const run = new SessionRunner(buildSession({ course, index, progress: emptyProgress(), now: T0, caps: { tts: true }, seed: 7 }));
  while (!run.done) run.answer(run.current.type === 'intro' ? 'seen' : 'correct');
  const out = run.commit(emptyProgress(), T0);
  for (const k of SKILLS) assert.equal(out.skills?.[k]?.n ?? 0, 0, k);
  const withWords = { ...out, words: { hola: schedule(newCard(), 1, T0) }, letters: { a: schedule(newCard(), 1, T0) } };
  assert.deepEqual(deckStats(withWords, T0), deckStats(out, T0));
  assert.deepEqual(dueIds(withWords, T0 + 1e12), dueIds(out, T0 + 1e12));
});

test('saves from before this version are upgraded without losing progress', () => {
  const old = { v: 2, lang: 'es', courses: { es: { cards: { a: newCard() }, lessonsDone: ['x'], started: 1 }, bad: 7 } };
  const v = validate(old);
  assert.deepEqual(v.courses.es.lessonsDone, ['x']);
  assert.ok(v.courses.es.cards.a);
  for (const k of ['words', 'letters', 'skills', 'mistakes', 'customCards']) assert.deepEqual(v.courses.es[k], {});
  assert.equal(v.courses.bad, undefined);
  const m = new Map([[STORAGE_KEY, JSON.stringify(old)]]);
  const store = createStore({ getItem: (k) => m.get(k) ?? null, setItem: (k, x) => m.set(k, x), removeItem: (k) => m.delete(k) });
  assert.deepEqual(store.progress('es').lessonsDone, ['x']);
});

test('gaps rebuild the sentence and offer four different words', () => {
  for (const code of CODES) {
    const course = courses[code];
    const pool = [...indexCourse(course).cards.values()];
    let tested = 0;
    for (const c of pool.slice(0, 80)) {
      const tokens = tokenize(c.t, course.locale, code);
      const i = gapIndex(tokens);
      if (i < 0) continue;
      const p = gapParts(c.t, tokens, i);
      assert.equal(p.before + p.word + p.after, c.t);
      const o = wordOptions(p.word, pool, course);
      assert.equal(new Set(o.map((x) => normalize(x, code))).size, 4, `${code}: ${o}`);
      assert.ok(o.includes(p.word));
      tested++;
    }
    assert.ok(tested > 20, code);
  }
});

test('character tiles contain the whole answer', () => {
  for (const code of CHARACTER_TILES) {
    const pool = [...indexCourse(courses[code]).cards.values()];
    const { answer, tiles } = spellTiles(pool[0].t, pool);
    const left = tiles.map((t) => t.text);
    for (const ch of answer) {
      const i = left.indexOf(ch);
      assert.ok(i >= 0, ch);
      left.splice(i, 1);
    }
  }
});

test('letter keys can type every sentence of the script courses', () => {
  for (const code of ['ar', 'ko', 'ru', 'hi', 'th']) {
    const sentences = [...indexCourse(courses[code]).cards.values()].map((c) => c.t);
    const keys = new Set(keysFor(code, sentences));
    let typedOk = 0;
    for (const s of sentences) {
      const target = normalize(s, code);
      const strokes = code === 'ko' ? [...target].flatMap((ch) => [...ch.normalize('NFD')].map(toCompat)) : [...target];
      if (strokes.some((k) => k !== ' ' && !keys.has(k))) continue; // Latin names, digits, compound jamo
      let out = '';
      for (const k of strokes) out = k === ' ' ? `${out} ` : press(out, k, code);
      assert.equal(gradeTyped(out, s, code), 'exact', `${code}: ${s} -> ${out}`);
      typedOk++;
    }
    assert.ok(typedOk / sentences.length > 0.6, `${code} ${typedOk}/${sentences.length}`);
  }
});

// Conjoining jamo (NFD) to the compatibility jamo used on keys.
function toCompat(j) {
  const c = j.codePointAt(0);
  if (c >= 0x1100 && c <= 0x1112) return 'ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ'[c - 0x1100];
  if (c >= 0x1161 && c <= 0x1175) return 'ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ'[c - 0x1161];
  if (c >= 0x11a8 && c <= 0x11c2) return 'ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ'[c - 0x11a8];
  return j;
}

test('Korean composes and deletes by jamo', () => {
  const t = (s) => [...s].reduce(addJamo, '');
  assert.equal(t('ㅎㅏㄴㄱㅜㄱㅇㅓ'), '한국어');
  assert.equal(t('ㅇㅏㄴㅈㅇㅏ'), '앉아');
  assert.equal(t('ㅇㅗㅏ'), '와');
  assert.equal(backspace('값'), '갑');
  assert.equal(backspace('가'), 'ㄱ');
});

test('marks that are letters are not treated as optional accents', () => {
  assert.equal(gradeTyped('की', 'का', 'hi'), 'wrong');
  assert.equal(gradeTyped('かき', 'がき', 'ja'), 'wrong');
  assert.equal(gradeTyped('елка', 'ёлка', 'ru'), 'accent');
  assert.notEqual(gradeTyped('мои', 'мой', 'ru'), 'accent');
  assert.equal(gradeTyped('cafe', 'café', 'fr'), 'accent');
});

test('skills that need a voice or microphone say so', () => {
  assert.ok(unavailable('listen', { tts: false, recorder: true }));
  assert.ok(unavailable('speak', { tts: true, recorder: false }));
  assert.equal(unavailable('read', { tts: false, recorder: false }), null);
});

test('a finished lesson with unseen sentences is offered again', () => {
  const index = indexCourse(courses.es);
  const l = index.lessons[0];
  const cards = Object.fromEntries(l.cards.map((id) => [id, schedule(newCard(), 3, T0)]));
  assert.equal(nextLesson(index, { cards, lessonsDone: [l.id] }).id, index.lessons[1].id);
  delete cards[l.cards[3]];
  assert.equal(nextLesson(index, { cards, lessonsDone: [l.id] }).id, l.id);
});

test('free writing stays last even when answers are missed', () => {
  const index = indexCourse(courses.es);
  const run = new SessionRunner(buildPractice({ course: courses.es, index, progress: met(index), skill: 'write', caps }));
  const order = [];
  while (!run.done) {
    order.push(run.current.type);
    if (run.current.type === 'compose') run.skip();
    else run.answer('wrong');
  }
  assert.equal(order.at(-1), 'compose');
  assert.equal(order.filter((t) => t === 'compose').length, 1);
});

test('practice needs no lesson: a new learner meets each sentence before being asked about it', () => {
  for (const code of CODES) {
    const course = courses[code];
    const index = indexCourse(course);
    for (const skill of SKILLS) {
      for (const a of ['mix', ...activitiesFor(skill, code).map((x) => x.id)]) {
        const progress = emptyProgress();
        const s = buildPractice({ course, index, progress, skill, activity: a, caps, seed: 3 });
        assert.ok(s?.items.length, `${code} ${skill} ${a}`);
        const shown = new Set();
        for (const it of s.items) {
          if (it.type === 'preview') shown.add(it.id);
          else for (const id of it.ids ?? [it.id]) assert.ok(shown.has(id), `${code} ${skill} ${a} ${it.type}`);
        }
        assert.ok(shown.size <= 6);
        const run = new SessionRunner(s);
        while (!run.done) run.current.type === 'preview' ? run.skip() : run.answer('correct');
        const out = run.commit(progress, T0);
        assert.deepEqual(out.cards, {}, 'practice never adds learned sentences');
        assert.equal(out.lessonsDone.length, 0);
      }
    }
  }
});

test('practice activities are not lesson exercises', () => {
  const index = indexCourse(courses.es);
  const lesson = new Set(buildSession({ course: courses.es, index, progress: emptyProgress(), now: T0, caps: { tts: true }, seed: 7 }).items.map((i) => i.type));
  for (const list of Object.values(ACTIVITIES)) for (const a of list) assert.ok(!lesson.has(a.id), a.id);
  for (const code of CODES) for (const k of SKILLS) assert.ok(activitiesFor(k, code).length <= 4);
});

test('rounds use different sentences, count each one, and are not repeated', () => {
  const course = courses.fr;
  const index = indexCourse(course);
  const s = buildPractice({ course, index, progress: met(index), skill: 'read', activity: 'match', caps, seed: 2 });
  for (const it of s.items) {
    const cards = it.ids.map((id) => index.cards.get(id));
    assert.equal(new Set(cards.map((c) => c.t)).size, 4);
    assert.equal(new Set(cards.map((c) => c.g)).size, 4);
  }
  const run = new SessionRunner(s);
  const rounds = s.items.length;
  while (!run.done) run.answer('wrong', { n: 4, ok: 1 });
  const out = run.commit(met(index), T0);
  assert.deepEqual({ n: out.skills.read.n, ok: out.skills.read.ok }, { n: rounds * 4, ok: rounds });
  assert.deepEqual(out.mistakes, {});
});

test('a swapped word is wrong, and a split sentence joins back', () => {
  for (const code of CODES) {
    const course = courses[code];
    const pool = [...indexCourse(course).cards.values()];
    let swaps = 0;
    for (const c of pool.slice(0, 80)) {
      const s = swapWord(c, pool, course);
      if (s) {
        swaps++;
        assert.notEqual(normalize(s.text, code), normalize(c.t, code));
        assert.notEqual(s.tokens[s.at], s.original);
      }
      const half = splitHalf(c.t, course);
      if (half) assert.equal((half.start + half.rest).replace(/\s/g, ''), c.t.replace(/\s/g, ''));
    }
    assert.ok(swaps > 10, `${code} ${swaps}`);
  }
});
