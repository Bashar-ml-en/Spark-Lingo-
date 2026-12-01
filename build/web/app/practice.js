// Skill practice: pure logic, no DOM, no storage.
//
// Practice never changes review dates (the FSRS schedule). It only records
// first tries per skill and keeps the list of sentences to try again.
// What counts for which skill is deliberately strict: choosing or ordering
// given words is reading, never writing, and speaking is the learner's own
// rating, never a score.

import { shuffle, rng, buildTiles } from './session.js';
import { tokenize, normalize } from './text.js';
import { N } from './i18n.js';

export const SKILLS = ['read', 'listen', 'write', 'speak'];
export const SKILL_LABEL = { read: N('Reading'), listen: N('Listening'), write: N('Writing'), speak: N('Speaking') };
export const LENGTHS = { short: 6, normal: 12 };
/** Below this many first tries a percentage would mislead, so none is shown. */
export const MIN_TRIES = 10;
/** Courses written with characters that cannot be typed from a small key set. */
export const CHARACTER_TILES = new Set(['ja', 'zh']);

const SKILL_OF = {
  meaning: 'read', match: 'read', flash: 'read', spot: 'read',
  soundMatch: 'listen', order: 'listen', trueFalse: 'listen', dictate: 'listen',
  finishIt: 'write', fixIt: 'write', type: 'write', spell: 'write',
  speak: 'speak', sayIt: 'speak', sayThree: 'speak',
};

/** What you can do in each skill. None of these is a lesson exercise. */
export const ACTIVITIES = {
  read: [
    { id: 'match', title: N('Match'), note: N('Sentences and meanings') },
    { id: 'flash', title: N('Quick read'), note: N('Catch it before it hides') },
    { id: 'spot', title: N('Spot the mistake'), note: N('Find the wrong word') },
  ],
  listen: [
    { id: 'soundMatch', title: N('Sound match'), note: N('Sounds and sentences') },
    { id: 'order', title: N('Order by ear'), note: N('Three in a row') },
    { id: 'trueFalse', title: N('True or false'), note: N('Does the meaning fit?') },
    { id: 'dictate', title: N('Dictation'), note: N('Write what you hear') },
  ],
  write: [
    { id: 'finishIt', title: N('Finish it'), note: N('Write the second half') },
    { id: 'fixIt', title: N('Fix it'), note: N('Correct a wrong word') },
    { id: 'compose', title: N('Your own sentence'), note: N('Checked by you') },
  ],
  speak: [
    { id: 'speak', title: N('Echo'), note: N('Say it like the model') },
    { id: 'sayIt', title: N('From memory'), note: N('Say it, then compare') },
    { id: 'sayThree', title: N('Keep talking'), note: N('Three without stopping') },
  ],
};
const MIN_POOL = 6;
const GROUP_SIZE = { match: 4, soundMatch: 4, order: 3, sayThree: 3 };

/** Activities this course can offer in a skill. */
export function activitiesFor(skill, code) {
  if (skill === 'write' && CHARACTER_TILES.has(code)) return [{ id: 'spell', title: N('Build it'), note: N('Put the characters in order') }, ACTIVITIES.write[2]];
  return ACTIVITIES[skill];
}
export const skillOf = (type) => SKILL_OF[type] ?? null;

export const emptySkills = () => Object.fromEntries(SKILLS.map((k) => [k, { n: 0, ok: 0, last: null }]));

/** Add one session's first tries ({ read: { n, ok } }) to the stored totals. */
export function mergeSkills(stored, tries, now = Date.now()) {
  const out = { ...emptySkills(), ...(stored ?? {}) };
  for (const [k, t] of Object.entries(tries ?? {})) {
    if (!SKILLS.includes(k) || !t.n) continue;
    out[k] = { n: (out[k].n ?? 0) + t.n, ok: (out[k].ok ?? 0) + t.ok, last: now };
  }
  return out;
}

/** What may honestly be shown for a skill: no percentage until MIN_TRIES. */
export function skillSummary(entry) {
  const { n = 0, ok = 0, last = null } = entry ?? {};
  return { n, ok, last, percent: n >= MIN_TRIES ? Math.round((ok / n) * 100) : null };
}

/** Sentences the learner has met, weakest first with some variety. */
export function metIds(progress, index, rand = Math.random) {
  const ids = Object.entries(progress.cards)
    .filter(([id, c]) => c.state !== 'new' && index.cards.has(id))
    .map(([id, c]) => ({ id, w: (c.s ?? 0) * (0.5 + rand()) }));
  return ids.sort((a, b) => a.w - b.w).map((x) => x.id);
}

export const mistakeIds = (progress, index) =>
  Object.entries(progress.mistakes ?? {})
    .filter(([id]) => index.cards.has(id))
    .sort((a, b) => b[1] - a[1])
    .map(([id]) => id);

/** Position of the word to hide, or -1 when the sentence is too short. */
export function gapIndex(tokens, rand = Math.random) {
  if (tokens.length < 2) return -1;
  const longest = tokens.map((t, i) => [i, [...t].length]).sort((a, b) => b[1] - a[1]).slice(0, Math.max(1, Math.ceil(tokens.length / 2)));
  return longest[Math.floor(rand() * longest.length)][0];
}

/** Split a sentence around one token so it can be shown with a blank. */
export function gapParts(text, tokens, i) {
  let from = 0;
  for (let k = 0; k <= i; k++) {
    const at = text.indexOf(tokens[k], from);
    if (at < 0) return null;
    if (k === i) return { before: text.slice(0, at), word: tokens[k], after: text.slice(at + tokens[k].length) };
    from = at + tokens[k].length;
  }
  return null;
}

/** Three other words of similar length from sentences in the course. */
export function wordOptions(word, pool, course, rand = Math.random) {
  const key = normalize(word, course.code);
  const len = [...word].length;
  const seen = new Set([key]);
  const out = [];
  const words = shuffle(pool.flatMap((c) => tokenize(c.t, course.locale, course.code)), rand)
    .sort((a, b) => Math.abs([...a].length - len) - Math.abs([...b].length - len));
  for (const w of words) {
    const k = normalize(w, course.code);
    if (!k || seen.has(k)) continue;
    seen.add(k);
    out.push(w);
    if (out.length === 3) break;
  }
  return shuffle([word, ...out], rand);
}

/** Character tiles for ja/zh: the sentence's characters plus a few others. */
export function spellTiles(text, pool, rand = Math.random) {
  const chars = [...text].filter((ch) => /[\p{L}\p{N}ー々]/u.test(ch));
  const others = [...new Set(pool.flatMap((c) => [...c.t].filter((ch) => /\p{L}/u.test(ch))))];
  return { answer: chars, tiles: buildTiles(chars, others, rand, 4) };
}

/** A sentence with one word swapped for another of similar length. */
export function swapWord(card, pool, course, rand = Math.random) {
  const tokens = tokenize(card.t, course.locale, course.code);
  if (tokens.length < 3) return null;
  const at = gapIndex(tokens, rand);
  const parts = gapParts(card.t, tokens, at);
  if (!parts) return null;
  const wrong = wordOptions(parts.word, pool, course, rand).find((w) => normalize(w, course.code) !== normalize(parts.word, course.code) && !tokens.some((t) => normalize(t, course.code) === normalize(w, course.code)));
  if (!wrong) return null;
  // Same capital as the word it replaces, so the capital gives nothing away.
  const first = [...parts.word][0];
  const upper = first !== first.toLocaleLowerCase(course.code);
  const [h, ...tail] = [...wrong];
  const shown = course.code === 'de' ? wrong : (upper ? h.toLocaleUpperCase(course.code) : h.toLocaleLowerCase(course.code)) + tail.join('');
  return { at, original: parts.word, tokens: tokens.map((t, i) => (i === at ? shown : t)), text: parts.before + shown + parts.after };
}

/** Beginning and rest of a sentence, or null when it is too short. */
export function splitHalf(text, course) {
  const tokens = tokenize(text, course.locale, course.code);
  if (tokens.length < 4) return null;
  const p = gapParts(text, tokens, Math.floor(tokens.length / 2));
  return p ? { start: p.before.trim(), rest: (p.word + p.after).trim() } : null;
}

/** Why a skill cannot be practised here, or null when it can. */
export function unavailable(skill, { tts, recorder }) {
  if ((skill === 'listen' || skill === 'speak') && !tts) return N('Needs a voice for this language on your device.');
  if (skill === 'speak' && !recorder) return N('This device or browser cannot record.');
  return null;
}

/**
 * Sentences to practise with: the ones you have met (weakest first), topped up
 * to six with the next ones in the course so practice never waits for a lesson.
 */
export function practicePool(progress, index, size, rand = Math.random, fits = () => true) {
  const met = metIds(progress, index, rand).slice(0, size);
  const fresh = [];
  const want = MIN_POOL - met.length;
  if (want > 0) {
    const unmet = index.lessons.flatMap((l) => l.cards).filter((id) => !progress.cards[id]).slice(0, 24);
    fresh.push(...[...unmet.filter(fits), ...unmet.filter((id) => !fits(id))].slice(0, want));
  }
  return { ids: [...met, ...fresh], fresh: new Set(fresh) };
}

/**
 * Build a practice session for one skill (one activity, or 'mix'), or for past
 * mistakes. Returns null when there is nothing to practise.
 */
export function buildPractice({ course, index, progress, skill, activity = 'mix', length = 'short', caps, seed = Date.now() }) {
  const rand = rng(seed);
  const size = LENGTHS[length] ?? LENGTHS.short;
  const base = { mode: 'skill', skill, lessonId: null, code: course.code, newIds: [], reviewIds: [], caps, seed };
  const words = (id) => tokenize(index.cards.get(id).t, course.locale, course.code).length;

  if (skill === 'mistakes') {
    const items = mistakeIds(progress, index).slice(0, size).map((id) => ({ type: words(id) >= 3 ? 'spot' : 'meaning', id, retryType: 'meaning' }));
    return items.length ? { ...base, items } : null;
  }
  if (unavailable(skill, caps)) return null;
  const all = activitiesFor(skill, course.code).map((a) => a.id);
  const mixed = activity === 'mix' || !all.includes(activity);
  // Free writing is asked once, at the end, when mixed with the rest.
  const types = mixed ? all.filter((t) => t !== 'compose') : [activity];
  const rounds = types.some((t) => GROUP_SIZE[t]);
  const { ids, fresh } = practicePool(progress, index, rounds ? size * 2 : size, rand, (id) => words(id) >= 4 && words(id) <= 7);
  if (!ids.length) return null;
  const items = [];
  const seen = new Set();
  // Meet a new sentence once before being asked anything about it.
  const meet = (list) => list.forEach((id) => fresh.has(id) && !seen.has(id) && (seen.add(id), items.push({ type: 'preview', id })));
  const queue = shuffle(ids, rand);
  let at = 0;
  // Sentences in one round must differ in text and meaning.
  // Activities about words inside a sentence get sentences long enough for them.
  const take = (n, min = 1) => {
    const out = [];
    if (min > 1) {
      const k = queue.findIndex((id, i) => words(queue[(at + i) % queue.length]) >= min);
      if (k > 0) {
        const j = (at + k) % queue.length;
        [queue[at % queue.length], queue[j]] = [queue[j], queue[at % queue.length]];
      }
    }
    for (let k = 0; k < queue.length && out.length < n; k++) {
      const c = index.cards.get(queue[(at + k) % queue.length]);
      if (!out.some((o) => o.id === c.id || o.t === c.t || o.g === c.g)) out.push(c);
    }
    at += n;
    return out.map((c) => c.id);
  };
  const target = types.length === 1 && (rounds || types[0] === 'compose') ? Math.max(2, Math.round(size / 3)) : size;
  for (let i = 0; i < target; i++) {
    const type = types[i % types.length];
    const n = GROUP_SIZE[type] ?? 1;
    const picked = take(n, { finishIt: 4, fixIt: 3, spot: 3 }[type]);
    if (picked.length < n) continue;
    meet(picked);
    items.push(n > 1 ? { type, id: picked[0], ids: picked } : { type, id: picked[0], retryType: type });
  }
  if (mixed && all.includes('compose')) {
    meet([queue[0]]);
    items.push({ type: 'compose', id: queue[0] });
  }
  return items.length ? { ...base, activity, items } : null;
}
