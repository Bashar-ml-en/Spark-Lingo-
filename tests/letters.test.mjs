import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { allItems, partsOf, letterOptions, buildLetterSession, letterIndex, LetterRunner, readableWords, nextGroup, dueLetters, soundsAlike, groupProgress } from '../app/letters.js';
import { TEST_VERSION, build } from '../scripts/build_letters.mjs';
import { addJamo } from '../app/keyboard.js';
import { emptyProgress } from '../app/store.js';
import { rng, deckStats } from '../app/session.js';

const T0 = Date.UTC(2026, 10, 1, 9);
const CODES = ['es', 'fr', 'de', 'it', 'pt', 'ar', 'ja', 'zh', 'ko', 'ru', 'hi', 'th', 'ms', 'tl', 'en'];
const load = (f) => JSON.parse(readFileSync(new URL(`../content/${f}`, import.meta.url)));
const data = Object.fromEntries(CODES.map((c) => [c, load(`letters/${c}.json`)]));

test('every course has letters; files match the builder; test scripts are labelled', () => {
  for (const code of CODES) {
    assert.deepEqual(data[code], JSON.parse(JSON.stringify(build(code))), `${code}: run npm run content`);
    assert.equal(data[code].testing, TEST_VERSION.has(code));
  }
  assert.deepEqual([...TEST_VERSION].sort(), ['ar', 'hi', 'th']);
  const view = readFileSync(new URL('../app/letters-view.js', import.meta.url), 'utf8');
  assert.match(view, /letters\.testing \? h\('div\.notice'/, 'the test label is shown');
});

test('letters are unique, grouped in small steps, and have a note', () => {
  for (const code of CODES) {
    const ids = allItems(data[code]).map((i) => i.l);
    assert.equal(new Set(ids).size, ids.length, `${code} duplicate letter`);
    for (const g of data[code].groups) {
      assert.ok(g.items.length >= 2 && g.items.length <= 7, `${code} ${g.title}: ${g.items.length}`);
      for (const i of g.items) assert.ok(i.r && i.r.length <= 60, `${code} ${i.l}`);
    }
  }
  assert.equal(allItems(data.ko).length, 40);
  assert.equal(allItems(data.ru).length, 33);
  const kana = allItems(data.ja).map((i) => i.l).join('');
  for (const ch of 'あいうえおかきくけこさしすせそたちつてとなにぬねのはひふへほまみむめもやゆよらりるれろわをんアイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワヲン') assert.ok(kana.includes(ch), ch);
  for (const ch of 'ابتثجحخدذرزسشصضطظعغفقكلمنهويءةى') assert.ok(ids('ar').includes(ch), ch);
});
const ids = (c) => allItems(data[c]).map((i) => i.l);

test('examples are real course sentences containing the word', () => {
  for (const code of CODES) {
    const cards = new Map(load(`${code}.json`).units.flatMap((u) => u.lessons.flatMap((l) => l.cards.map((c) => [c.t, c.g]))));
    for (const x of [...allItems(data[code]).map((i) => i.ex).filter(Boolean), ...data[code].words]) {
      assert.equal(cards.get(x.t), x.g, `${code} ${x.w}`);
      assert.ok(x.t.includes(x.w), `${code} ${x.w}`);
    }
  }
});

test('no question has two right answers', () => {
  for (const code of CODES)
    for (const item of allItems(data[code]))
      for (const by of ['sound', 'shape']) {
        const o = letterOptions(item, data[code], code, by, rng(3));
        assert.ok(o.includes(item));
        assert.ok(o.length >= (by === 'shape' ? 3 : 2) || data[code].groups[0].items.length < 5, `${code} ${item.l} ${by} ${o.length}`);
        assert.equal(new Set(o.map((x) => x.r)).size, o.length);
        assert.equal(new Set(o.map((x) => x.l)).size, o.length);
        for (const x of o) if (x !== item) assert.ok(!soundsAlike(x, item, code), `${code} ${item.l}/${x.l}`);
      }
  assert.ok(soundsAlike(allItems(data.zh).find((i) => i.l === '他'), allItems(data.zh).find((i) => i.l === '她'), 'zh'));
});

test('practice words use only taught letters, and Korean words rebuild from jamo', () => {
  for (const code of ['ko', 'ru', 'ja', 'ar', 'hi', 'th']) {
    const all = { ...emptyProgress(), letters: Object.fromEntries(ids(code).map((id) => [id, { state: 'review', due: 0 }])) };
    assert.equal(readableWords(data[code], all, code).length, data[code].words.length, code);
    assert.equal(readableWords(data[code], emptyProgress(), code).length, 0);
    for (const w of data[code].words) {
      const p = partsOf(w.w, code);
      if (code === 'ko') assert.equal(p.reduce(addJamo, ''), w.w);
    }
  }
});

test('a new group teaches, writes and schedules letters without touching sentences', () => {
  for (const code of CODES) {
    for (const tts of [true, false]) {
      const letters = data[code];
      const progress = emptyProgress();
      const s = buildLetterSession({ letters, progress, group: letters.groups[0], caps: { tts }, now: T0, seed: 4 });
      const index = letterIndex(letters);
      const types = new Set(s.items.map((i) => i.type));
      assert.ok(types.has('letterIntro') && types.has('seeSound'));
      assert.equal(types.has('writeLetter'), letters.write && code !== 'zh', 'pinyin is not handwritten');
      if (!tts) for (const t of ['hearTap', 'readWord', 'buildWord']) assert.ok(!types.has(t), `${code} ${t} needs a voice`);
      for (const it of s.items) {
        assert.ok(index.cards.get(it.id), `${code} ${it.id}`);
        if (it.type === 'hearTap') assert.ok(index.cards.get(it.id).say);
        if (it.id.startsWith('w:')) assert.equal(it.retryType, 'buildWord');
      }
      const run = new LetterRunner(s);
      while (!run.done) run.answer(run.current.type === 'letterIntro' ? 'seen' : 'correct');
      const out = run.commit(progress, T0);
      assert.deepEqual(Object.keys(out.letters).sort(), letters.groups[0].items.map((i) => i.l).sort());
      assert.deepEqual(out.cards, {});
      assert.deepEqual(out.skills, progress.skills, 'letters are not sentence skills');
      assert.deepEqual(deckStats(out, T0), deckStats(progress, T0));
      assert.ok(groupProgress(letters.groups[0], out).done);
      if (letters.groups[1]) assert.equal(nextGroup(letters, out), letters.groups[1]);
      assert.equal(dueLetters(letters, out, T0).length, 0);
      const later = T0 + 30 * 86_400_000;
      assert.equal(dueLetters(letters, out, later).length, letters.groups[0].items.length);
      assert.ok(buildLetterSession({ letters, progress: out, caps: { tts }, now: later }).items.length);
    }
  }
});

test('a missed letter comes back sooner; "not yet" on writing is not a mistake', () => {
  const letters = data.ko;
  const s = buildLetterSession({ letters, progress: emptyProgress(), group: letters.groups[0], caps: { tts: false }, now: T0, seed: 4 });
  const run = new LetterRunner(s);
  let missed = null;
  while (!run.done) {
    const it = run.current;
    if (it.type === 'letterIntro') run.answer('seen');
    else if (it.type === 'writeLetter') run.answer('wrong');
    else if (!missed && it.type === 'seeSound') (missed = it.id, run.answer('wrong'));
    else run.answer('correct');
  }
  const out = run.commit(emptyProgress(), T0);
  for (const [id, c] of Object.entries(out.letters)) if (id !== missed) assert.ok(out.letters[missed].due < c.due);
});

test('unchecked test letters show only in test builds', () => {
  const read = (f) => readFileSync(new URL(`../${f}`, import.meta.url), 'utf8');
  assert.match(read('app/config.js'), /TEST_LETTERS = false/);
  assert.match(read('build/web/app/config.js'), /TEST_LETTERS = false/, 'the published web build keeps them off');
  assert.match(read('app/main.js'), /data\.testing && !TEST_LETTERS \? null : lettersFor\(data, native\)/);
  assert.equal(read('scripts/build_web.sh').match(/export const TEST_LETTERS = false/g).length, 1, 'a build with Sparky keeps the setting');
  assert.doesNotMatch(read('vercel.json'), /SPARK_TEST_LETTERS/);
  assert.match(read('.github/workflows/android-apk.yml'), /SPARK_TEST_LETTERS: '1'/);
});
