// Skill practice: pure logic, no DOM, no storage.
//
// Practice never changes review dates (the FSRS schedule). It only records
// first tries per skill and keeps the list of sentences to try again.
// What counts for which skill is deliberately strict: choosing or ordering
// given words is reading, never writing, and speaking is the learner's own
// rating, never a score.

import { shuffle, rng, buildTiles } from './session.js';
import { tokenize, normalize } from './text.js';

export const SKILLS = ['read', 'listen', 'write', 'speak'];
export const SKILL_LABEL = { read: 'Reading', listen: 'Listening', write: 'Writing', speak: 'Speaking' };
export const LENGTHS = { short: 6, normal: 12 };
/** Below this many first tries a percentage would mislead, so none is shown. */
export const MIN_TRIES = 10;
/** Courses written with characters that cannot be typed from a small key set. */
export const CHARACTER_TILES = new Set(['ja', 'zh']);

const SKILL_OF = {
  meaning: 'read', recall: 'read', build: 'read', gap: 'read',
  listen: 'listen', hearGap: 'listen', dictate: 'listen',
  type: 'write', spell: 'write',
  speak: 'speak',
};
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

/** Exercise types for a skill, given what this course and device can do. */
export function typesFor(skill, { code, tts, recorder, words }) {
  const long = words >= 2;
  if (skill === 'read') return long ? ['gap', 'build', 'meaning'] : ['meaning', 'recall'];
  if (skill === 'listen') return !tts ? [] : long ? ['listen', 'hearGap', 'dictate'] : ['listen', 'dictate'];
  if (skill === 'write') return [CHARACTER_TILES.has(code) ? 'spell' : 'type'];
  if (skill === 'speak') return tts && recorder ? ['speak'] : [];
  return [];
}

/** Why a skill cannot be practised here, or null when it can. */
export function unavailable(skill, { tts, recorder }) {
  if ((skill === 'listen' || skill === 'speak') && !tts) return 'Needs a voice for this language on your device.';
  if (skill === 'speak' && !recorder) return 'This device or browser cannot record.';
  return null;
}

/**
 * Build a practice session for one skill, or for past mistakes.
 * Returns null when there is nothing to practise.
 */
export function buildPractice({ course, index, progress, skill, length = 'short', caps, seed = Date.now() }) {
  const rand = rng(seed);
  const size = LENGTHS[length] ?? LENGTHS.short;
  const ids = (skill === 'mistakes' ? mistakeIds(progress, index) : metIds(progress, index, rand)).slice(0, size);
  if (!ids.length) return null;
  const items = [];
  ids.forEach((id, i) => {
    const words = tokenize(index.cards.get(id).t, course.locale, course.code).length;
    const env = { code: course.code, words, ...caps };
    // Listening climbs: choose, then one missing word, then the whole sentence.
    const types = skill === 'mistakes' ? ['meaning', ...(words >= 2 ? ['build'] : ['recall'])] : typesFor(skill, env);
    if (!types.length) return;
    const step = skill === 'listen' ? Math.min(types.length - 1, Math.floor((i / ids.length) * types.length)) : Math.floor(rand() * types.length);
    items.push({ type: types[step], id, silent: skill === 'read' });
  });
  if (!items.length) return null;
  // Writing ends with one sentence of the learner's own. Nothing can grade it
  // offline, so it is self-checked and never recorded as right or wrong.
  if (skill === 'write') items.push({ type: 'compose', id: ids[ids.length - 1] });
  return { mode: 'skill', skill, lessonId: null, code: course.code, items, newIds: [], reviewIds: [], caps, seed };
}
