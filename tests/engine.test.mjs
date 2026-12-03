import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { schedule, newCard, Rating, retrievability, intervalFor, maturity } from '../app/fsrs.js';
import { gradeTyped, normalize, tokenize, spokenMatch } from '../app/text.js';
import { indexCourse, buildSession, SessionRunner, distractors, dueIds, deckStats, rng, resumePoint, resumable, RESUME_MS } from '../app/session.js';
import { createStore, streak, dayKey, STORAGE_KEY } from '../app/store.js';

const DAY = 86_400_000;
const T0 = Date.UTC(2026, 10, 1, 9);

test('retrievability is 90% after exactly S days', () => {
  assert.ok(Math.abs(retrievability(10, 10) - 0.9) < 1e-9);
  assert.equal(intervalFor(10), 10);
});

test('new card ratings set the FSRS-4.5 initial stability', () => {
  assert.equal(schedule(newCard(), Rating.Good, T0).s, 3.7145);
  const again = schedule(newCard(), Rating.Again, T0);
  assert.equal(again.state, 'learning');
  assert.equal(again.due, T0 + 10 * 60_000);
});

test('successful reviews grow intervals; a lapse shrinks them', () => {
  let c = schedule(newCard(), Rating.Good, T0);
  const first = c.due - T0;
  c = schedule(c, Rating.Good, c.due);
  assert.ok(c.due - c.last > first * 2, 'second interval is much longer');
  const before = c.s;
  c = schedule(c, Rating.Again, c.due);
  assert.ok(c.s < before);
  assert.equal(c.lapses, 1);
  assert.equal(c.state, 'relearning');
});

test('cramming on the same day cannot inflate the interval', () => {
  let c = schedule(newCard(), Rating.Good, T0);
  c = schedule(c, Rating.Good, T0 + 60_000);
  c = schedule(c, Rating.Good, T0 + 120_000);
  assert.ok(c.due - T0 <= 6 * DAY, `interval ${(c.due - T0) / DAY} days`);
});

test('schedule rejects invalid ratings and does not mutate input', () => {
  const c = newCard();
  assert.throws(() => schedule(c, 5));
  schedule(c, 3);
  assert.equal(c.state, 'new');
});

test('typed answers: case, punctuation, accents, typos', () => {
  assert.equal(gradeTyped('tengo sed', '¡Tengo sed!', 'es'), 'exact');
  assert.equal(gradeTyped('cafe', 'café', 'fr'), 'accent');
  assert.equal(gradeTyped('Ich habe Durts', 'Ich habe Durst.', 'de'), 'typo');
  assert.equal(gradeTyped('Hola', 'Adiós', 'es'), 'wrong');
  assert.equal(gradeTyped('', 'Hola', 'es'), 'wrong');
  assert.equal(normalize('كِتَابٌ', 'ar'), 'كتاب');
});

test('tokenize segments unspaced scripts', () => {
  assert.ok(tokenize('我喜欢喝茶。', 'zh-CN', 'zh').length >= 3);
  assert.deepEqual(tokenize('¿Qué tal, amigo?', 'es-ES', 'es'), ['Qué', 'tal', 'amigo']);
  assert.equal(spokenMatch('tengo sed', 'Tengo sed.', 'es-ES', 'es').ratio, 1);
});

const course = JSON.parse(readFileSync(new URL('../content/es.json', import.meta.url)));
const index = indexCourse(course);

test('distractors are unique and never the answer', () => {
  const pool = [...index.cards.values()];
  const ans = pool[0];
  for (let s = 1; s < 30; s++) {
    const d = distractors(ans, pool, 3, 'g', 'es', rng(s));
    assert.equal(d.length, 3);
    assert.equal(new Set(d.map((x) => normalize(x))).size, 3);
    assert.ok(!d.some((x) => normalize(x) === normalize(ans.g)));
  }
});

test('lesson session teaches 8 new cards; perfect run schedules them all as Good', () => {
  const progress = { cards: {}, lessonsDone: [] };
  const s = buildSession({ course, index, progress, mode: 'lesson', now: T0, caps: { tts: true }, seed: 7 });
  assert.equal(s.newIds.length, 8);
  assert.equal(s.items.filter((i) => i.type === 'intro').length, 8);
  const run = new SessionRunner(s);
  while (!run.done) run.answer(run.current.type === 'intro' ? 'seen' : 'correct');
  const next = run.commit(progress, T0);
  assert.deepEqual(next.lessonsDone, [s.lessonId]);
  assert.equal(Object.keys(next.cards).length, 8);
  assert.ok(Object.values(next.cards).every((c) => c.state === 'review'));
  assert.equal(run.accuracy, 1);
});

test('mistakes are re-queued and lower the rating', () => {
  const progress = { cards: {}, lessonsDone: [] };
  const s = buildSession({ course, index, progress, now: T0, seed: 3 });
  const run = new SessionRunner(s);
  const victim = s.newIds[0];
  let failures = 0;
  while (!run.done) {
    const it = run.current;
    if (it.type === 'intro') run.answer('seen');
    else if (it.id === victim && failures < 2) (failures++, run.answer('wrong'));
    else run.answer('correct');
  }
  assert.ok(run.total < run.queue.length, 'retries added');
  assert.equal(run.ratings()[victim], Rating.Again);
  assert.ok(run.progress <= 1);
});

test('review session only contains due cards, and dueIds sorts by due date', () => {
  const ids = [...index.cards.keys()].slice(0, 5);
  const cards = Object.fromEntries(ids.map((id, i) => [id, { ...schedule(newCard(), 3, T0 - 30 * DAY), due: T0 - i * 1000 }]));
  cards[ids[4]].due = T0 + DAY; // not due
  const progress = { cards, lessonsDone: [] };
  assert.deepEqual(dueIds(progress, T0), [ids[3], ids[2], ids[1], ids[0]]);
  const s = buildSession({ course, index, progress, mode: 'review', now: T0 });
  assert.equal(s.items.length, 4);
  assert.ok(!s.items.some((i) => i.id === ids[4]));
  assert.equal(buildSession({ course, index, progress: { cards: {}, lessonsDone: [] }, mode: 'review', now: T0 }), null);
  const st = deckStats(progress, T0);
  assert.equal(st.counts.young + st.counts.learning + st.counts.mature, 5);
  assert.equal(maturity(undefined), 'new');
});

function memoryStorage() {
  const m = new Map();
  return { getItem: (k) => m.get(k) ?? null, setItem: (k, v) => m.set(k, v), removeItem: (k) => m.delete(k), m };
}

test('store drops legacy fake XP, survives corrupt data, round-trips export', () => {
  const mem = memoryStorage();
  mem.setItem('spark_user_xp', '1420');
  mem.setItem(STORAGE_KEY, '{not json');
  const store = createStore(mem);
  assert.equal(mem.getItem('spark_user_xp'), null);
  assert.equal(store.get().onboarded, false);
  store.update((s) => ((s.lang = 'es'), s));
  store.addXp(30, T0);
  const dump = store.exportJSON();
  store.reset();
  assert.equal(store.get().lang, null);
  store.importJSON(dump);
  assert.equal(store.get().lang, 'es');
  assert.throws(() => store.importJSON('{"v":1}'));
});

test('streak counts consecutive active days', () => {
  const day = (n) => dayKey(T0 - n * DAY);
  assert.equal(streak({}, T0), 0);
  assert.equal(streak({ [day(0)]: 10, [day(1)]: 5, [day(3)]: 5 }, T0), 2);
  assert.equal(streak({ [day(1)]: 5, [day(2)]: 5 }, T0), 2, 'today not yet practised keeps streak');
});

test('a card that keeps failing is retried at most twice', () => {
  const s = buildSession({ course, index, progress: { cards: {}, lessonsDone: [] }, now: T0, seed: 9 });
  const run = new SessionRunner(s);
  const victim = s.newIds[0];
  let steps = 0;
  while (!run.done && steps++ < 500) {
    const it = run.current;
    run.answer(it.type === 'intro' ? 'seen' : it.id === victim ? 'wrong' : 'correct');
  }
  assert.ok(run.done, 'session terminates');
  assert.ok(run.queue.length <= run.total + 2);
});

test('spoken match needs the words in order and does not over-credit', () => {
  const m = (said) => spokenMatch(said, 'Quiero un café con leche', 'es-ES', 'es');
  assert.deepEqual(m('quiero un cafe con leche'), { hit: 5, total: 5, ratio: 1 });
  assert.equal(m('leche con café un quiero').hit, 1, 'reversed words');
  assert.equal(m('un un un un').hit, 1, 'repeated words');
  assert.equal(m('quiero con leche').hit, 3);
  assert.equal(m('').hit, 0);
  assert.equal(spokenMatch('no no', 'No, no, no', 'es-ES', 'es').hit, 2, 'each word needs its own match');
});

test('a lesson picked up again ends exactly like one done in a single sitting', () => {
  const progress = { cards: {}, lessonsDone: [] };
  const s = buildSession({ course, index, progress, now: T0, seed: 3 });
  const play = (run, stopAt = Infinity) => {
    let n = 0;
    while (!run.done && n++ < stopAt) {
      const it = run.current;
      run.answer(it.type === 'intro' ? 'seen' : it.id === s.newIds[1] && !it.retry ? 'wrong' : 'correct');
    }
    return run;
  };
  const whole = play(new SessionRunner(s));
  const first = play(new SessionRunner(s), 6);
  // Saved as JSON, as on the phone, then picked up again.
  const saved = JSON.parse(JSON.stringify(resumePoint('xx', s, first, T0)));
  const again = resumable(saved, 'xx', 'lesson', progress, T0 + 60_000);
  assert.ok(again, 'the saved place is offered');
  const second = play(SessionRunner.restore(again.session, again.runner));
  assert.deepEqual(second.commit(progress, T0), whole.commit(progress, T0));
  assert.equal(second.xp, whole.xp);
  assert.equal(second.accuracy, whole.accuracy);
});

test('a saved place is not offered when stale, finished, for another course, or not resumable', () => {
  const progress = { cards: {}, lessonsDone: [] };
  const s = buildSession({ course, index, progress, now: T0, seed: 3 });
  const run = new SessionRunner(s);
  run.answer('seen');
  const saved = resumePoint('xx', s, run, T0);
  assert.ok(resumable(saved, 'xx', 'lesson', progress, T0 + 1000));
  assert.equal(resumable(saved, 'xx', 'lesson', progress, T0 + RESUME_MS), null, 'stale');
  assert.equal(resumable(saved, 'yy', 'lesson', progress, T0 + 1000), null, 'other course');
  assert.equal(resumable(saved, 'xx', 'review', progress, T0 + 1000), null, 'other mode');
  assert.equal(resumable(saved, 'xx', 'lesson', { ...progress, lessonsDone: [s.lessonId] }, T0 + 1000), null, 'already finished');
  assert.equal(resumePoint('xx', { ...s, mode: 'practice' }, run, T0), null, 'practice is not kept');
  assert.equal(resumable(resumePoint('xx', s, new SessionRunner(s), T0), 'xx', 'lesson', progress, T0), null, 'nothing answered yet');
});

test('a saved place whose sentences are gone after a content update is not offered', () => {
  const progress = { cards: {}, lessonsDone: [] };
  const s = buildSession({ course, index, progress, now: T0, seed: 3 });
  const run = new SessionRunner(s);
  run.answer('seen');
  const saved = resumePoint('xx', s, run, T0);
  assert.ok(resumable(saved, 'xx', 'lesson', progress, T0 + 1000, (id) => index.cards.has(id)));
  assert.equal(resumable(saved, 'xx', 'lesson', progress, T0 + 1000, (id) => id !== s.newIds[0]), null);
});
