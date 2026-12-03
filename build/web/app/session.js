// Builds and runs study sessions. Pure logic: no DOM, no storage.

import { schedule, isDue, Rating, newCard, maturity } from './fsrs.js';
import { normalize, UNSPACED } from './text.js';
import { skillOf, mergeSkills } from './practice.js';

export const LATIN_TYPING = new Set(['es', 'fr', 'de', 'it', 'pt', 'ms', 'tl', 'en']);
export const NEW_PER_LESSON = 8;
export const MAX_REVIEWS_IN_LESSON = 4;
export const MAX_REVIEWS_IN_REVIEW = 20;
export const MAX_RETRIES = 2;
// Same reward whatever you say about your own speaking, so rating is honest.
const SPEAK_XP = 8;
const SELF_RATED = new Set(['speak', 'sayIt', 'sayThree', 'writeLetter']);
// Rounds of several sentences: scored together, never repeated.
const ROUNDS = new Set(['match', 'soundMatch', 'order']);

/** Seedable RNG so tests and sessions are reproducible. */
export function rng(seed = Date.now()) {
  let a = seed >>> 0;
  return () => {
    a = (a + 0x6d2b79f5) >>> 0;
    let t = a;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

export function shuffle(arr, rand = Math.random) {
  const a = [...arr];
  for (let i = a.length - 1; i > 0; i--) {
    const j = Math.floor(rand() * (i + 1));
    [a[i], a[j]] = [a[j], a[i]];
  }
  return a;
}

/** Index a course: card lookup and lessons in teaching order. */
export function indexCourse(course) {
  const cards = new Map();
  const lessons = [];
  course.units.forEach((u, ui) =>
    u.lessons.forEach((l, li) => {
      lessons.push({ id: l.id, unitId: u.id, unitIndex: ui, index: li, cards: l.cards.map((c) => c.id) });
      l.cards.forEach((c) => cards.set(c.id, { ...c, lessonId: l.id, unitId: u.id }));
    }),
  );
  return { cards, lessons };
}

export function nextLesson(index, progress) {
  const done = new Set(progress.lessonsDone);
  // A finished lesson whose contents were re-ordered may hold sentences the
  // learner has never seen; those are taught rather than silently skipped.
  return index.lessons.find((l) => !done.has(l.id) || l.cards.some((id) => !progress.cards[id])) ?? null;
}

export function dueIds(progress, now = Date.now()) {
  return Object.entries(progress.cards)
    .filter(([, c]) => isDue(c, now))
    .sort((a, b) => a[1].due - b[1].due)
    .map(([id]) => id);
}

/** Up to `n` distinct wrong options for a multiple-choice question. */
export function distractors(answer, pool, n, field, code, rand = Math.random) {
  const key = (c) => normalize(c[field], code);
  const target = normalize(answer[field], code);
  const len = [...answer[field]].length;
  const seen = new Set([target]);
  const candidates = shuffle(pool, rand).sort(
    (a, b) => Math.abs([...a[field]].length - len) - Math.abs([...b[field]].length - len),
  );
  const out = [];
  for (const c of candidates.slice(0, n * 6)) {
    const k = key(c);
    if (seen.has(k)) continue;
    seen.add(k);
    out.push(c[field]);
    if (out.length === n) break;
  }
  return out;
}

/** Pick an exercise type for a review card based on how well it is known. */
export function reviewType(card, caps, rand) {
  const s = card?.s ?? 0;
  const options = s < 3 ? ['meaning', caps.tts ? 'listen' : 'recall'] : s < 10 ? ['recall', 'build'] : [caps.typing ? 'type' : 'build', 'build'];
  return options[Math.floor(rand() * options.length)];
}

/**
 * Build a session.
 *  mode 'lesson': teaches the next lesson's new cards plus a few due reviews.
 *  mode 'review': due reviews only.
 * caps: { tts: boolean (a voice exists for this language), typing: boolean }
 */
export function buildSession({ course, index, progress, mode = 'lesson', now = Date.now(), caps = {}, seed = now }) {
  const rand = rng(seed);
  const code = course.code;
  const capsFull = { tts: !!caps.tts, typing: caps.typing ?? LATIN_TYPING.has(code) };
  const due = dueIds(progress, now).filter((id) => index.cards.has(id));
  const items = [];
  let lesson = null;

  if (mode === 'lesson') {
    lesson = nextLesson(index, progress);
    if (!lesson) return null;
    const fresh = lesson.cards.filter((id) => !progress.cards[id] || progress.cards[id].state === 'new');
    // Phase 1: meet each card, then recognise it straight away (pairs keep it lively).
    for (let i = 0; i < fresh.length; i += 2) {
      const pair = fresh.slice(i, i + 2);
      pair.forEach((id) => items.push({ type: 'intro', id }));
      pair.forEach((id) => items.push({ type: capsFull.tts && rand() < 0.4 ? 'listen' : 'meaning', id }));
    }
    // Phase 2: produce it (build the sentence, or type it for Latin scripts).
    const produce = shuffle(fresh, rand).map((id, i) => ({
      type: capsFull.typing && i % 3 === 2 ? 'type' : 'build',
      id,
    }));
    const reviews = due.slice(0, MAX_REVIEWS_IN_LESSON).map((id) => ({ type: reviewType(progress.cards[id], capsFull, rand), id, review: true }));
    const tail = [...produce];
    reviews.forEach((r) => tail.splice(Math.floor(rand() * (tail.length + 1)), 0, r));
    items.push(...tail);
    return { mode, lessonId: lesson.id, code, items, newIds: fresh, reviewIds: reviews.map((r) => r.id), caps: capsFull, seed };
  }

  const reviewIds = due.slice(0, MAX_REVIEWS_IN_REVIEW);
  if (!reviewIds.length) return null;
  shuffle(reviewIds, rand).forEach((id) => items.push({ type: reviewType(progress.cards[id], capsFull, rand), id, review: true }));
  return { mode, lessonId: null, code, items, newIds: [], reviewIds, caps: capsFull, seed };
}

/**
 * Runs a session: tracks the queue, re-queues mistakes, and turns the results
 * into one FSRS rating per card when the session ends.
 */
export class SessionRunner {
  constructor(session) {
    this.session = session;
    this.queue = session.items.map((it, i) => ({ ...it, key: i }));
    this.pos = 0;
    this.total = this.queue.length;
    this.mistakes = new Map(); // id -> count
    this.firstTry = new Map(); // review id -> 'correct' | 'almost' | 'wrong'
    this.tries = {}; // skill -> { n, ok } first tries in this session
    this.cleared = new Set(); // sentences answered right first time
    this.correct = 0;
    this.answered = 0;
    this.xp = 0;
  }

  get current() {
    return this.queue[this.pos] ?? null;
  }

  get done() {
    return this.pos >= this.queue.length;
  }

  /** Progress 0..1 that never goes backwards when mistakes are re-queued. */
  get progress() {
    return Math.min(1, this.pos / Math.max(this.total, this.queue.length));
  }

  /** result: 'seen' (intro), 'correct', 'almost', 'wrong' */
  answer(result, tally = null) {
    const item = this.current;
    if (!item) return;
    if (item.type !== 'intro' && item.type !== 'letterIntro' && item.type !== 'wordIntro') {
      this.answered += 1;
      // Skills are measured in Practice only; lessons teach.
      const skill = this.session.mode === 'skill' ? skillOf(item.type) : null;
      if (skill && !item.retry) {
        const t = (this.tries[skill] ??= { n: 0, ok: 0 });
        t.n += tally?.n ?? 1;
        t.ok += tally?.ok ?? (result !== 'wrong' ? 1 : 0);
        if (result !== 'wrong' && !SELF_RATED.has(item.type) && !ROUNDS.has(item.type)) this.cleared.add(item.id);
      }
      if (item.review && !item.retry && !this.firstTry.has(item.id)) this.firstTry.set(item.id, result);
      // A speaking self-rating of "not yet" is not a mistake to drill elsewhere.
      if (result === 'wrong' && SELF_RATED.has(item.type)) {
        this.xp += SPEAK_XP;
      } else if (result === 'wrong' && ROUNDS.has(item.type)) {
        // Nothing to repeat.
      } else if (result === 'wrong') {
        const m = (this.mistakes.get(item.id) ?? 0) + 1;
        this.mistakes.set(item.id, m);
        // Try again a few steps later as an easier recognition exercise (at most twice,
        // so a hard sentence never traps the learner in a loop; FSRS brings it back soon).
        if (m <= MAX_RETRIES) {
          const retry = { type: item.retryType ?? 'meaning', retryType: item.retryType, id: item.id, review: item.review, retry: true, key: `r${this.answered}` };
          // A closing free-writing step stays last.
          const end = this.queue.length - (this.queue[this.queue.length - 1].type === 'compose' ? 1 : 0);
          this.queue.splice(Math.min(end, this.pos + 3), 0, retry);
        }
      } else {
        this.correct += 1;
        this.xp += SELF_RATED.has(item.type) ? SPEAK_XP : result === 'correct' ? 10 : 6;
      }
    }
    this.pos += 1;
  }

  /** Move on without recording anything. */
  skip() {
    if (this.current) this.pos += 1;
  }

  /** FSRS rating per card id. */
  ratings() {
    const out = {};
    for (const id of this.session.newIds) {
      const m = this.mistakes.get(id) ?? 0;
      out[id] = m === 0 ? Rating.Good : m === 1 ? Rating.Hard : Rating.Again;
    }
    for (const id of this.session.reviewIds) {
      const first = this.firstTry.get(id);
      if (!first) continue;
      out[id] = first === 'correct' ? Rating.Good : first === 'almost' ? Rating.Hard : Rating.Again;
    }
    return out;
  }

  /** Apply results to a course progress object; returns a new progress object. */
  commit(progress, now = Date.now()) {
    const cards = { ...progress.cards };
    for (const [id, rating] of Object.entries(this.ratings())) {
      cards[id] = schedule(cards[id] ?? newCard(), rating, now);
    }
    const lessonsDone = [...progress.lessonsDone];
    if (this.session.lessonId && !lessonsDone.includes(this.session.lessonId)) lessonsDone.push(this.session.lessonId);
    const bonus = !this.answered ? 0 : this.session.mode === 'lesson' ? 20 : 10;
    this.xp += bonus;
    // Sentences to try again: added on a miss, removed once right first time.
    const mistakes = { ...(progress.mistakes ?? {}) };
    for (const id of this.cleared) if (!this.mistakes.has(id)) delete mistakes[id];
    // A landing costs nothing: its misses are not added to the list to try again.
    if (this.session.mode !== 'landing') for (const id of this.mistakes.keys()) mistakes[id] = now;
    return { ...progress, cards, lessonsDone, mistakes, skills: mergeSkills(progress.skills, this.tries, now) };
  }

  get accuracy() {
    return this.answered ? this.correct / this.answered : 1;
  }

  /** Everything needed to pick the session up again later, as plain JSON. */
  snapshot() {
    return {
      queue: this.queue, pos: this.pos, total: this.total,
      mistakes: [...this.mistakes], firstTry: [...this.firstTry], tries: this.tries,
      cleared: [...this.cleared], correct: this.correct, answered: this.answered, xp: this.xp,
    };
  }

  /** A runner for `session` at the point `snap` was taken. */
  static restore(session, snap) {
    const run = new SessionRunner(session);
    Object.assign(run, {
      queue: snap.queue, pos: snap.pos, total: snap.total,
      mistakes: new Map(snap.mistakes), firstTry: new Map(snap.firstTry), tries: snap.tries,
      cleared: new Set(snap.cleared), correct: snap.correct, answered: snap.answered, xp: snap.xp,
    });
    return run;
  }
}

// ---------- Picking a session up again ----------
// One unfinished lesson, one review and one landing per device, each kept for 12 hours.
// Nothing is applied to progress until the session finishes, so a saved place
// never changes what the learner has learned.
export const RESUME_KEY = 'sparklingo:resume';
export const RESUME_MS = 12 * 60 * 60 * 1000;
export const RESUMABLE = new Set(['lesson', 'review', 'landing']);

/** What to save after an answer, or null when this session is not resumable. */
export function resumePoint(courseKey, session, runner, now = Date.now()) {
  if (!RESUMABLE.has(session.mode) || runner.done || !(runner instanceof SessionRunner)) return null;
  return { v: 1, at: now, key: courseKey, session, runner: runner.snapshot() };
}

/** The saved place for this course and mode, if it is still usable. */
export function resumable(saved, courseKey, mode, progress, now = Date.now(), hasCard = () => true) {
  if (!saved || saved.v !== 1 || saved.key !== courseKey || saved.session?.mode !== mode) return null;
  if (!(now - saved.at >= 0 && now - saved.at < RESUME_MS)) return null;
  // A lesson finished some other way since then is not offered again.
  if (saved.session.lessonId && progress.lessonsDone.includes(saved.session.lessonId)) return null;
  const r = saved.runner;
  if (!Array.isArray(r?.queue) || !(r.pos > 0 && r.pos < r.queue.length)) return null;
  // After a content update a saved sentence may be gone: start fresh instead.
  if (!r.queue.every((it) => hasCard(it.id))) return null;
  return saved;
}

/** Sentences saved from Sparky corrections live in progress.customCards and
 * are reviewed alongside course cards. Merge them into the course index. */
export function mergeCustomCards(index, progress) {
  for (const [id, c] of Object.entries(progress?.customCards ?? {})) {
    if (!index.cards.has(id)) index.cards.set(id, { id, t: c.t, g: c.g, lessonId: null, unitId: 'sparky', custom: true });
  }
  return index;
}

/** Stable id for a saved sentence. */
export function customCardId(code, text) {
  let h1 = 0x811c9dc5;
  for (const ch of `${code}:${text}`) h1 = Math.imul(h1 ^ ch.codePointAt(0), 16777619) >>> 0;
  return `sp_${code}_${h1.toString(36)}`;
}

/**
 * Save a sentence as a review card. It enters learning straight away (first
 * review in about 10 minutes), like a sentence you got wrong in a lesson.
 * Returns { progress, id, added } without mutating the input.
 */
export function addCustomCard(progress, code, { t, g }, now = Date.now()) {
  const text = String(t ?? '').trim().slice(0, 200);
  if (!text) return { progress, id: null, added: false };
  const id = customCardId(code, text);
  if (progress.customCards?.[id]) return { progress, id, added: false };
  return {
    id,
    added: true,
    progress: {
      ...progress,
      customCards: { ...(progress.customCards ?? {}), [id]: { t: text, g: String(g ?? '').slice(0, 300), source: 'sparky', created: now } },
      cards: { ...progress.cards, [id]: schedule(newCard(), Rating.Again, now) },
    },
  };
}

/** Counts of cards by maturity, and reviews due per day for the next `days` days. */
export function deckStats(progress, now = Date.now(), days = 7) {
  const counts = { new: 0, learning: 0, young: 0, mature: 0 };
  const forecast = Array(days).fill(0);
  const startOfToday = new Date(now);
  startOfToday.setHours(0, 0, 0, 0);
  for (const c of Object.values(progress.cards)) {
    counts[maturity(c)] += 1;
    if (c.state === 'new') continue;
    const day = Math.max(0, Math.floor((c.due - startOfToday.getTime()) / 86_400_000));
    if (day < days) forecast[day] += 1;
  }
  return { counts, forecast };
}

/** Tiles for a sentence-building exercise: the answer tokens plus a few decoys. */
export function buildTiles(tokens, decoyPool, rand, decoys = 2) {
  const set = new Set(tokens);
  const extra = shuffle(decoyPool.filter((t) => !set.has(t)), rand).slice(0, decoys);
  return shuffle([...tokens, ...extra].map((text, i) => ({ text, i })), rand);
}

export { UNSPACED };
