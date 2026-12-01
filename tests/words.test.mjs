import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { emptyProgress } from '../app/store.js';
import { deckStats } from '../app/session.js';
import { allWords, buildWordSession, canProduce, composeWords, dueWords, gradeWord, groupDone, nextWordGroup, understood, WordRunner, wordAt, wordIndex, wordOptions, wordState } from '../app/words.js';

const T0 = Date.UTC(2026, 10, 30, 9);
const CODES = ['es', 'fr', 'de', 'it', 'pt', 'ar', 'ja', 'zh', 'ko', 'ru', 'hi', 'th', 'ms', 'tl', 'en'];
const file = (f) => JSON.parse(readFileSync(new URL(`../content/${f}.json`, import.meta.url)));
const list = Object.fromEntries(CODES.map((c) => [c, file(`words/${c}`)]));
const load = (c) => composeWords(list[c], list[c === 'en' ? 'ms' : 'en'], file(c));
const play = (run, result) => { while (!run.done) run.answer(run.current.type === 'wordIntro' ? 'seen' : result(run.current)); };

test('every course has a word list with meanings and unique ids', () => {
  for (const code of CODES) {
    const w = load(code);
    const items = allWords(w);
    assert.equal(w.code, code);
    assert.ok(items.length >= 95, `${code} ${items.length}`);
    assert.equal(new Set(items.map((i) => i.id)).size, items.length);
    for (const i of items) {
      assert.ok(i.t.trim() && i.g.trim(), `${code} ${i.id}`);
      for (const x of i.ex ?? []) assert.ok(x.t && x.g);
    }
  }
});

test('all 210 pairs have every word, with a meaning in the learner\'s own language', () => {
  const none = (c) => ({ units: [], locale: c });
  let pairs = 0;
  for (const target of CODES) for (const native of CODES) {
    if (native === target) continue;
    pairs += 1;
    const w = composeWords(list[target], list[native], none(target));
    const meanings = new Map(allWords(list[native]).map((i) => [i.id, i.t]));
    assert.equal(allWords(w).length, 102);
    for (const i of allWords(w)) {
      assert.equal(i.g, meanings.get(i.id), `${native}-${target} ${i.id}`);
      for (const f of ['t', 'g']) assert.equal(new Set(wordOptions(i, w, f).map((x) => x[f])).size, 4, `${native}-${target} ${i.id} ${f}`);
    }
  }
  assert.equal(pairs, 210);
});

test('questions always offer four different answers', () => {
  for (const code of CODES) {
    const w = load(code);
    for (const i of allWords(w)) for (const f of ['t', 'g']) {
      const o = wordOptions(i, w, f);
      assert.equal(new Set(o.map((x) => x[f])).size, 4, `${code} ${i.id} ${f}`);
      assert.ok(o.includes(i));
    }
  }
});

test('recognising a word is never counted as producing it', () => {
  const w = load('es');
  const group = nextWordGroup(w, emptyProgress());
  const run = new WordRunner(buildWordSession({ words: w, progress: emptyProgress(), group, caps: { tts: true }, now: T0, seed: 4 }));
  while (!run.done) {
    const t = run.current.type;
    if (t === 'wordType') run.skip();
    else run.answer(t === 'wordIntro' ? 'seen' : 'correct');
  }
  const p = run.commit(emptyProgress(), T0);
  const item = group.items[0];
  assert.ok(understood(p, item));
  assert.equal(canProduce(p, item), false);
  assert.equal(wordState(p, item), 'Understand it');
});

test('words never change sentence counts or skills, and come back for review', () => {
  const w = load('ko');
  const run = new WordRunner(buildWordSession({ words: w, progress: emptyProgress(), group: w.groups[0], caps: {}, now: T0, seed: 4 }));
  play(run, () => 'correct');
  const p = run.commit(emptyProgress(), T0);
  assert.deepEqual(deckStats(p, T0), deckStats(emptyProgress(), T0));
  assert.deepEqual(p.skills ?? {}, {});
  assert.equal(wordState(p, w.groups[0].items[0]), 'Can write it');
  assert.equal(groupDone(w.groups[0], p).met, 5);
  assert.ok(dueWords(w, p, T0 + 60 * 864e5).length > 0);
  assert.ok(buildWordSession({ words: w, progress: p, now: T0 + 60 * 864e5 }).items.length > 0);
  assert.equal(buildWordSession({ words: w, progress: emptyProgress(), now: T0 }), null);
  for (const it of buildWordSession({ words: w, progress: p, now: T0 + 60 * 864e5 }).items) assert.ok(wordIndex(w).cards.has(it.id));
});

test('a missing article is fine, a wrong one is pointed out', () => {
  const de = allWords(load('de')).find((i) => /^(der|die|das) /.test(i.t));
  const bare = de.t.replace(/^\S+ /, '');
  assert.equal(gradeWord(de.t, de, 'de'), 'exact');
  assert.equal(gradeWord(bare, de, 'de'), 'exact');
  const wrong = de.t.startsWith('der') ? 'die' : 'der';
  assert.equal(gradeWord(`${wrong} ${bare}`, de, 'de'), 'article');
  assert.equal(gradeWord('xyzxyz', de, 'de'), 'wrong');
});

test('a written word shown as multiple choice does not count as written', () => {
  const w = load('zh');
  const run = new WordRunner(buildWordSession({ words: w, progress: emptyProgress(), group: w.groups[0], caps: {}, now: T0, seed: 1 }));
  while (!run.done) {
    if (run.current.type === 'wordType') run.current.type = 'wordMeaning'; // what the screen falls back to
    run.answer(run.current.type === 'wordIntro' ? 'seen' : 'correct');
  }
  const p = run.commit(emptyProgress(), T0);
  assert.ok(Object.keys(p.words).length > 0);
  assert.ok(Object.keys(p.words).every((id) => !id.endsWith('>')));
});

test('the gap never falls inside another word', () => {
  assert.equal(wordAt("J'aimerais aller à la mer avec toi.", 'mer', 'fr'), 22);
  assert.equal(wordAt('Kelmarin saya cuma tidak bekerja semata-mata.', 'mata', 'ms'), -1);
  assert.equal(wordAt('El sol sale.', 'sol', 'es'), 3);
  assert.ok(wordAt('我喜欢喝茶。', '茶', 'zh') >= 0);
});
