// The fun layer (app/fun.js): weekly target, landings, outfits, guesses,
// the daily phrase, the break note and duels. Old saves must keep loading.
import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import {
  FLIGHT, weekView, flightsOf, landingOpen, landingSession, landingPassed, LANDING_SIZE, OUTFITS, outfitFor, cleanCosmetics,
  markGuess, dailyPhrase, phraseQuiz, sameScript, meaningQuiz, sitting, sittingEnd, breakDue, BREAK_AFTER, SITTING_GAP, dueByTomorrow, duelCards, duelScore, DUEL_SIZE, funnySet,
} from '../app/fun.js';
import { FLIGHT as STAIRS_FLIGHT } from '../app/stairs.js';
import { validate, streak, dayKey } from '../app/store.js';
import { SessionRunner } from '../app/session.js';
import { phrases } from '../scripts/build_daily.mjs';
import { score } from '../scripts/pick_funny.mjs';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
// Wednesday 10 June 2026, noon local time.
const WED = new Date(2026, 5, 10, 12).getTime();
const day = (offset) => dayKey(WED + offset * 86_400_000);

test('flights are the same size as on the stairs', () => {
  assert.equal(FLIGHT, STAIRS_FLIGHT);
});

test('the week: days off are rest days while the target can still be met', () => {
  const act = { [day(-2)]: 30, [day(-1)]: 0 }; // Monday done, Tuesday off
  const w = weekView(act, 5, WED, 1);
  assert.deepEqual(w.days.map((d) => d.state), ['done', 'rest', 'today', 'ahead', 'ahead', 'ahead', 'ahead']);
  assert.equal(w.done, 1);
  assert.equal(w.met, false);
  // Target 7 can no longer be met after a day off: that day is just "off", never "missed".
  assert.equal(weekView(act, 7, WED, 1).days[1].state, 'off');
  // A week can start on Sunday.
  assert.equal(weekView(act, 5, WED, 7).days[0].key, day(-3));
});

test('the weekly target never changes the day streak', () => {
  const act = { [day(-2)]: 10, [day(-1)]: 10, [day(0)]: 10 };
  const before = streak(act, WED);
  weekView(act, 3, WED, 1);
  assert.equal(streak(act, WED), before);
  assert.equal(weekView(act, 3, WED, 1).met, true);
});

const lessons = Array.from({ length: 12 }, (_, i) => ({ id: `L${i}`, index: i, unitId: 'u', cards: [`c${i}a`, `c${i}b`] }));

test('landings open when a whole flight is done; short last flights need 3 lessons', () => {
  const flights = flightsOf(lessons);
  assert.deepEqual(flights.map((f) => f.length), [5, 5, 2]);
  assert.equal(landingOpen(flights[0], ['L0', 'L1', 'L2', 'L3']), false);
  assert.equal(landingOpen(flights[0], ['L0', 'L1', 'L2', 'L3', 'L4']), true);
  assert.equal(landingOpen(flights[2], ['L10', 'L11']), false);
});

test('a landing asks for production only and never moves review dates', () => {
  const cards = Object.fromEntries(lessons.slice(0, 5).flatMap((l) => l.cards).map((id) => [id, { state: 'review', due: 0 }]));
  const s = landingSession({ course: { code: 'es' }, flight: flightsOf(lessons)[0], progress: { cards }, key: 'u#0', caps: { typing: true }, rand: () => 0.3 });
  assert.equal(s.items.length, LANDING_SIZE);
  assert.ok(s.items.every((i) => ['build', 'type'].includes(i.type) && i.retryType === 'build'));
  assert.deepEqual([s.newIds, s.reviewIds], [[], []]);
  assert.equal(landingSession({ course: { code: 'es' }, flight: flightsOf(lessons)[0], progress: { cards: {} }, key: 'u#0', caps: {} }), null);
  assert.equal(landingPassed(6, 1), true);
  assert.equal(landingPassed(6, 2), false);
  assert.equal(landingPassed(3, 1), true);
});

test('outfits: one per landing, never a duplicate, and old saves get an empty wardrobe', () => {
  let owned = [];
  for (let i = 0; i < OUTFITS.length; i++) owned.push(outfitFor(owned, `k${i}`));
  assert.deepEqual([...owned].sort(), [...OUTFITS].sort());
  assert.equal(outfitFor(owned, 'more'), null);
  assert.equal(outfitFor([], 'same'), outfitFor([], 'same'));
  assert.deepEqual(cleanCosmetics(undefined), { owned: [], worn: null });
  assert.deepEqual(cleanCosmetics({ owned: ['crown', 'nope', 'crown'], worn: 'nope' }), { owned: ['crown'], worn: null });
});

test('every outfit has artwork', () => {
  const ui = read('app/ui.js');
  for (const o of OUTFITS) assert.match(ui, new RegExp(`\\b${o}: \\[\\[`), o);
});

test('a v2 save and backup from before the fun layer load unchanged', () => {
  const old = { v: 2, native: 'en', lang: 'es', onboarded: true, settings: { goal: 50, theme: 'light' }, courses: { 'en:es': { cards: { a: { state: 'review', due: 1 } }, lessonsDone: ['L0'] } }, activity: { '2026-06-01': 40 } };
  const s = validate(JSON.parse(JSON.stringify(old)));
  assert.deepEqual(s.cosmetics, { owned: [], worn: null });
  assert.equal(s.settings.weekTarget, 5);
  assert.deepEqual(s.courses['en:es'].landings, {});
  assert.deepEqual(s.courses['en:es'].cards, old.courses['en:es'].cards);
  assert.deepEqual(s.courses['en:es'].lessonsDone, ['L0']);
  assert.deepEqual(s.activity, old.activity);
  // A broken wardrobe in a file never breaks loading.
  assert.deepEqual(validate({ ...old, cosmetics: { owned: 'x', worn: 5 } }).cosmetics, { owned: [], worn: null });
});

test('one guess per flight: the middle lesson only', () => {
  const session = () => ({ items: [{ type: 'intro', id: 'a' }, { type: 'intro', id: 'b' }, { type: 'meaning', id: 'a' }] });
  assert.equal(markGuess(session(), 2).items[0].guess, true);
  assert.equal(markGuess(session(), 2).items[1].guess, undefined);
  for (const i of [0, 1, 3, 4, 5]) assert.equal(markGuess(session(), i).items.some((x) => x.guess), false);
  assert.equal(markGuess(session(), 7).items[0].guess, true);
});

test('the daily phrase is the same all day and changes the next', () => {
  const list = Array.from({ length: 30 }, (_, i) => ({ en: `p${i}` }));
  assert.equal(dailyPhrase(list, WED), dailyPhrase(list, WED + 3_600_000));
  assert.notEqual(dailyPhrase(list, WED), dailyPhrase(list, WED + 86_400_000));
  assert.equal(dailyPhrase([], WED), null);
  const q = phraseQuiz({ es: 'a', fr: 'b', de: 'c', it: 'd', en: 'e', pt: 'f' }, 'es', () => 0.5, ['en']);
  assert.equal(q.length, 4);
  assert.ok(q.includes('es') && !q.includes('en'));
});

test('phrase guesses are not given away by the script', () => {
  const script = { es: 'latin', fr: 'latin', it: 'latin', pt: 'latin', de: 'latin', en: 'latin', ru: 'cyrillic', th: 'thai', ja: 'cjk', zh: 'cjk', ar: 'arabic', hi: 'devanagari' };
  const phrase = Object.fromEntries(Object.keys(script).map((c) => [c, c]));
  for (let seed = 1; seed < 20; seed++) {
    let x = seed;
    const rand = () => ((x = (x * 16807) % 2147483647) / 2147483647);
    // A Latin course: every guess is Latin too.
    const es = phraseQuiz(phrase, 'es', rand, ['en'], (c) => script[c]);
    assert.deepEqual(es.map((c) => script[c]), ['latin', 'latin', 'latin', 'latin']);
    // Japanese: Chinese shares the script and comes first; the rest are other non-Latin scripts.
    const ja = phraseQuiz(phrase, 'ja', rand, ['en'], (c) => script[c]);
    assert.ok(ja.includes('zh'));
    assert.ok(ja.every((c) => script[c] !== 'latin'));
  }
  // Thai has no other language in its script: the meaning guess is used instead.
  assert.equal(sameScript(phrase, 'th', (c) => script[c], ['en']), 0);
  assert.equal(sameScript(phrase, 'es', (c) => script[c], ['en']), 4);
  const days = Array.from({ length: 8 }, (_, i) => ({ en: `e${i}`, th: i === 5 ? 't1' : `t${i}` }));
  for (let seed = 1; seed < 20; seed++) {
    let x = seed;
    const rand = () => ((x = (x * 16807) % 2147483647) / 2147483647);
    const q = meaningQuiz(days, days[1], 'th', rand);
    assert.equal(q.length, 4);
    assert.ok(q.includes(days[1]));
    // Four different Thai sentences: a repeat of today's text is never offered.
    assert.equal(new Set(q.map((p) => p.th)).size, 4);
  }
  assert.equal(meaningQuiz([days[0]], days[0], 'th'), null);
  // Without script information it still works as before.
  assert.equal(phraseQuiz(phrase, 'th', () => 0.3, ['en']).length, 4);
});

test('daily phrases use only direct translations already in the courses', () => {
  const course = (code, native, cards) => ({ code, native, units: [{ lessons: [{ cards }] }] });
  const got = phrases([
    course('es', 'en', [{ t: 'Hola.', g: 'Hello.' }]),
    course('fr', 'en', [{ t: 'Bonjour.', g: 'Hello.' }]),
    course('de', 'en', [{ t: 'Hallo.', g: 'Hello.' }, { t: 'Tschüss.', g: 'Bye.' }]),
  ], 4);
  assert.deepEqual(got, [{ from: 'en', t: { en: 'Hello.', es: 'Hola.', fr: 'Bonjour.', de: 'Hallo.' } }]);
  const daily = JSON.parse(read('content/daily.json'));
  assert.ok(daily.phrases.length >= 30);
  assert.ok(daily.phrases.every((p) => Object.keys(p).length >= daily.min));
});

test('a break is suggested once, after a long sitting', () => {
  // Sessions five minutes apart make one sitting.
  let s = sitting(null, 0);
  for (let t = 300_000; t < BREAK_AFTER; t += 300_000) s = sitting(s, t);
  s = sitting(s, BREAK_AFTER - 60_000);
  assert.equal(breakDue(s, BREAK_AFTER - 60_000), 0);
  s = sitting(s, BREAK_AFTER + 60_000);
  assert.equal(breakDue(s, BREAK_AFTER + 60_000), 26);
  assert.equal(breakDue({ ...s, told: true }, BREAK_AFTER + 60_000), 0);
  // A long gap starts a new sitting.
  assert.equal(sitting(s, s.last + SITTING_GAP + 1).start, s.last + SITTING_GAP + 1);
});

test('tomorrow counts real due dates only', () => {
  const cards = { a: { state: 'review', due: WED + 86_400_000 }, b: { state: 'review', due: WED + 3 * 86_400_000 }, c: { state: 'new', due: 0 } };
  assert.equal(dueByTomorrow({ cards }, WED), 1);
});

test('duels: met sentences first, team steps only when both are right, nothing saved', () => {
  const cards = new Map(Array.from({ length: 20 }, (_, i) => [`c${i}`, { id: `c${i}` }]));
  cards.set('mine', { id: 'mine', custom: true });
  const ids = duelCards({ cards }, { cards: { c3: { state: 'review' }, mine: { state: 'review' } } }, () => 0.5);
  assert.equal(ids.length, DUEL_SIZE);
  assert.equal(ids[0], 'c3');
  assert.ok(!ids.includes('mine'));
  assert.deepEqual(duelScore([[true, true], [true, false], [false, false]]), { p1: 2, p2: 1, team: 1 });
  assert.doesNotMatch(read('app/duel.js'), /store|localStorage|addXp|commit/);
});

test('funny tags show only for sentences a person approved', () => {
  assert.equal(funnySet({}, 'es').size, 0);
  assert.equal(funnySet({ es: ['x'] }, 'es').has('x'), true);
  // Every approved id is a real sentence in its course, and none is off-limits.
  const approved = JSON.parse(read('content/funny.json'));
  assert.ok(Object.keys(approved).length > 0);
  for (const [code, ids] of Object.entries(approved)) {
    const cards = new Map(JSON.parse(read(`content/${code}.json`)).units.flatMap((u) => u.lessons.flatMap((l) => l.cards)).map((c) => [c.id, c]));
    assert.equal(new Set(ids).size, ids.length, code);
    for (const id of ids) {
      assert.ok(cards.has(id), `${code} ${id}`);
      assert.ok(score(cards.get(id).g) > 0, `${code} ${id}`);
    }
  }
  assert.equal(score('Hey, look, a three-headed monkey!') > 0, true);
  assert.equal(score('The dog was killed.'), 0);
});

test('the new files are cached for offline use', () => {
  const sw = read('sw.js');
  for (const f of ['app/fun.js', 'app/duel.js', 'content/daily.json', 'content/funny.json']) assert.ok(sw.includes(`'${f}'`), f);
});

test('one long session counts toward the break note', () => {
  const start = sitting(null, 0);
  const end = sittingEnd(start, 30 * 60_000);
  assert.equal(end.start, 0);
  assert.equal(breakDue(end, 30 * 60_000), 30);
});

test('a failed landing adds nothing to the sentences to try again', () => {
  const s = { mode: 'landing', landing: 'u#0', lessonId: null, items: [{ type: 'build', id: 'a', retryType: 'build' }], newIds: [], reviewIds: [] };
  const r = new SessionRunner(s);
  r.answer('wrong');
  while (!r.done) r.answer('correct');
  const before = { cards: { a: { state: 'review', due: 5 } }, lessonsDone: ['L0'], mistakes: {}, skills: {} };
  const after = r.commit(before, 100);
  assert.deepEqual(after.mistakes, {});
  assert.deepEqual(after.cards, before.cards);
  assert.deepEqual(after.lessonsDone, ['L0']);
});

test('topic chips keep their size: no bare style for their state classes', () => {
  // A bare ".ahead" rule once stretched every topic not yet reached to full width.
  const css = read('app/styles.css');
  for (const cls of ['none', 'done', 'ahead']) assert.doesNotMatch(css, new RegExp(`^\\.${cls}\\s*[{,]`, 'm'), cls);
});
