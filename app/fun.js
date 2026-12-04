// The fun layer: weekly target with rest days, landings at the top of each
// flight, outfits for the climber, guess-then-reveal cards, the daily phrase,
// the break note and pass-and-play duels. Pure logic: no DOM, no storage.
// Nothing here is paid for, random by odds, or invented: every number comes
// from the learner's own answers.

import { dayKey } from './store.js';
import { shuffle } from './session.js';

/** Lessons per flight of stairs (the same as stairs.js, which needs the DOM). */
export const FLIGHT = 5;

// ---------- Weekly target ----------

export const WEEK_TARGETS = [3, 4, 5, 6, 7];
export const DEFAULT_WEEK_TARGET = 5;

/**
 * This week, day by day. firstDay: 1 = Monday … 7 = Sunday (Intl weekInfo).
 * Days off are "rest" while the target is met or can still be met; after that
 * they are just "off". Nothing here changes the day streak.
 */
export function weekView(activity, target = DEFAULT_WEEK_TARGET, now = Date.now(), firstDay = 1) {
  const today = new Date(now);
  today.setHours(12, 0, 0, 0);
  const iso = today.getDay() || 7;
  const start = new Date(today);
  start.setDate(today.getDate() - ((iso - firstDay + 7) % 7));
  const days = Array.from({ length: 7 }, (_, i) => {
    const d = new Date(start);
    d.setDate(start.getDate() + i);
    const key = dayKey(d.getTime());
    return { key, ts: d.getTime(), active: (activity?.[key] ?? 0) > 0, when: key === dayKey(now) ? 'today' : d < today ? 'past' : 'ahead' };
  });
  const done = days.filter((d) => d.active).length;
  const left = days.filter((d) => d.when !== 'past' && !d.active).length;
  const reachable = done + left >= target;
  for (const d of days) {
    d.state = d.active ? 'done' : d.when === 'today' ? 'today' : d.when === 'ahead' ? 'ahead' : done >= target || reachable ? 'rest' : 'off';
  }
  return { days, done, target, met: done >= target };
}

// ---------- Landings ----------

/** A unit's lessons in flights of FLIGHT. lessons: index.lessons of one unit, in order. */
export const flightsOf = (lessons) => Array.from({ length: Math.ceil(lessons.length / FLIGHT) }, (_, f) => lessons.slice(f * FLIGHT, (f + 1) * FLIGHT));

export const landingKey = (unitId, f) => `${unitId}#${f}`;
export const LANDING_SIZE = 6;
/** Right first time on this many of LANDING_SIZE to pass. */
export const LANDING_PASS = 5;

/** A flight earns a landing once every lesson in it is done (short last flights of 3+ count). */
export function landingOpen(flight, lessonsDone) {
  const done = new Set(lessonsDone);
  return flight.length >= 3 && flight.every((l) => done.has(l.id));
}

/**
 * A short recall test of a flight: build or write sentences from their meaning,
 * never a list of choices. Uses sentences already met. Returns null if too few.
 */
export function landingSession({ course, flight, progress, key, caps, rand = Math.random }) {
  const met = flight.flatMap((l) => l.cards).filter((id) => progress.cards[id] && progress.cards[id].state !== 'new');
  if (met.length < 3) return null;
  const ids = shuffle(met, rand).slice(0, LANDING_SIZE);
  return {
    mode: 'landing', landing: key, lessonId: null, code: course.code,
    items: ids.map((id, i) => ({ type: caps.typing && i % 2 ? 'type' : 'build', id, retryType: 'build' })),
    // A landing never moves review dates: failing it must cost nothing.
    newIds: [], reviewIds: [], caps,
  };
}

/** Passed when nearly every sentence was right on the first try. */
export function landingPassed(total, missed) {
  const need = Math.min(LANDING_PASS, Math.max(1, total - 1));
  return total - missed >= need;
}

// ---------- Outfits ----------

/** The climber's wardrobe. One per landing passed; only which one is a surprise. */
export const OUTFITS = ['party', 'crown', 'headphones', 'glasses', 'bow', 'flower', 'cap', 'wizard', 'scarf', 'star'];

function hash(s) {
  let x = 0x811c9dc5;
  for (const ch of s) x = Math.imul(x ^ ch.codePointAt(0), 16777619) >>> 0;
  return x;
}

/** The outfit a landing gives: picked from those not yet owned, fixed by the landing's key. */
export function outfitFor(owned, key) {
  const left = OUTFITS.filter((o) => !owned.includes(o));
  return left.length ? left[hash(key) % left.length] : null;
}

/** Old saves have no wardrobe; unknown outfits are dropped. */
export function cleanCosmetics(c) {
  const owned = Array.isArray(c?.owned) ? [...new Set(c.owned.filter((o) => OUTFITS.includes(o)))] : [];
  return { owned, worn: owned.includes(c?.worn) ? c.worn : null };
}

// ---------- Guess, then reveal ----------

/** One lesson per flight (the middle one) opens with a guess instead of the meaning. */
export function markGuess(session, lessonIndex) {
  if (!session || lessonIndex % FLIGHT !== 2) return session;
  const first = session.items.find((i) => i.type === 'intro');
  if (first) first.guess = true;
  return session;
}

// ---------- Daily phrase ----------

/** The same phrase for everyone on a given day; the order is shuffled once so it is not alphabetical. */
export function dailyPhrase(phrases, now = Date.now()) {
  if (!phrases?.length) return null;
  const d = new Date(now);
  const day = Math.floor(Date.UTC(d.getFullYear(), d.getMonth(), d.getDate()) / 86_400_000);
  const order = phrases.map((_, i) => i).sort((a, b) => hash(`p${a}`) - hash(`p${b}`));
  return phrases[order[day % order.length]];
}

/**
 * Which language is which: the learner's target and three others from the phrase.
 * Guesses in the target's own script come first, then other non-Latin scripts for
 * a non-Latin target, so the answer is not simply the one line in a different script.
 */
export function phraseQuiz(phrase, target, rand = Math.random, skip = [], scriptOf = () => null) {
  if (!phrase?.[target]) return null;
  const own = scriptOf(target);
  const tier = (c) => {
    const sc = scriptOf(c);
    if (own && sc === own) return 0;
    if (own && own !== 'latin' && sc && sc !== 'latin') return 1;
    return 2;
  };
  // The learner's own language would give the answer away.
  const pool = shuffle(Object.keys(phrase).filter((c) => c !== target && !skip.includes(c)), rand);
  const others = pool.map((c, i) => [tier(c), i, c]).sort((a, b) => a[0] - b[0] || a[1] - b[1]).slice(0, 3).map((x) => x[2]);
  return shuffle([target, ...others], rand);
}

/** How many other languages in the phrase share the target's script (the learner's own language left out). */
export function sameScript(phrase, target, scriptOf, skip = []) {
  const own = scriptOf(target);
  return Object.keys(phrase).filter((c) => c !== target && !skip.includes(c) && own && scriptOf(c) === own).length;
}

/**
 * For a course with its own script, "which one is Thai?" is answered by the script alone.
 * Instead: today's sentence and three other days' sentences, all in the target language;
 * the learner finds the one that means today's phrase. Returns phrases, today's among them.
 */
export function meaningQuiz(phrases, today, target, rand = Math.random) {
  if (!today?.[target]) return null;
  const seen = new Set([today[target]]);
  const others = [];
  for (const p of shuffle(phrases.filter((p) => p !== today && p[target]), rand)) {
    if (seen.has(p[target])) continue;
    seen.add(p[target]);
    others.push(p);
    if (others.length === 3) break;
  }
  return others.length ? shuffle([today, ...others], rand) : null;
}

// ---------- Session shape ----------

/** A sitting continues while sessions are less than this far apart. */
export const SITTING_GAP = 10 * 60_000;
export const BREAK_AFTER = 25 * 60_000;

/** At the start of a session: a new sitting after a long gap, else the same one. */
export function sitting(prev, now = Date.now()) {
  if (!prev || now - prev.last > SITTING_GAP) return { start: now, last: now, told: false };
  return { ...prev, last: now };
}

/** At the end of a session: however long it ran, it stays in the same sitting. */
export const sittingEnd = (s, now = Date.now()) => (s ? { ...s, last: now } : { start: now, last: now, told: false });

/** Minutes in this sitting, when it is time to suggest a break (once per sitting). */
export function breakDue(s, now = Date.now()) {
  return s && !s.told && now - s.start >= BREAK_AFTER ? Math.round((now - s.start) / 60_000) : 0;
}

/** Sentences that will be ready to review by the end of tomorrow. */
export function dueByTomorrow(progress, now = Date.now()) {
  const end = new Date(now);
  end.setDate(end.getDate() + 1);
  end.setHours(23, 59, 59, 999);
  return Object.values(progress.cards).filter((c) => c.state !== 'new' && c.due <= end.getTime()).length;
}

// ---------- Pass-and-play duel ----------

export const DUEL_SIZE = 10;

/** Sentences the owner has met first, then the course's first ones. */
export function duelCards(index, progress, rand = Math.random) {
  const met = [...index.cards.keys()].filter((id) => progress.cards[id] && progress.cards[id].state !== 'new' && !index.cards.get(id).custom);
  const ids = met.length >= DUEL_SIZE ? shuffle(met, rand) : [...met, ...[...index.cards.keys()].filter((id) => !met.includes(id) && !index.cards.get(id).custom)];
  return ids.slice(0, DUEL_SIZE);
}

/** Scores from rounds of [p1Right, p2Right]: each player's total and the team's shared steps. */
export function duelScore(rounds) {
  return {
    p1: rounds.filter((r) => r[0]).length,
    p2: rounds.filter((r) => r[1]).length,
    team: rounds.filter((r) => r[0] && r[1]).length,
  };
}

// ---------- Funny sentences ----------

/** Approved ids for one course language (content/funny.json). */
export const funnySet = (data, code) => new Set(Array.isArray(data?.[code]) ? data[code] : []);
