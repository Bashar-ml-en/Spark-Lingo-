// Vocabulary: pure logic, no DOM, no storage.
//
// Each word has two memories in progress.words: "id" (you understand it) and
// "id>" (you can produce it). Neither counts as a sentence learned.

import { N } from './i18n.js';
import { SessionRunner, shuffle, rng } from './session.js';
import { isDue, newCard, schedule } from './fsrs.js';
import { gradeTyped, tokenize, UNSPACED } from './text.js';

export const NEW_WORDS = 5;
export const MAX_WORD_REVIEWS = 12;

const ARTICLE = {
  es: /^(el|la|los|las) /i, fr: /^(le |la |les |l['’])/i, de: /^(der|die|das) /i,
  it: /^(il |lo |la |i |gli |le |l['’])/i, pt: /^(o|a|os|as) /i,
};
/** The word without its article, lower case. */
export const bareWord = (t, code) => t.toLocaleLowerCase(code).replace(ARTICLE[code] ?? /^$/, '');

/** Typed words are right with or without the article. */
export function gradeWord(answer, item, code) {
  const full = gradeTyped(answer, item.t, code);
  if (full === 'exact') return full;
  const bare = gradeTyped(bareWord(answer.trim(), code), bareWord(item.t, code), code);
  if (bare === 'exact') {
    // A wrong article is worth pointing out; a missing one is fine.
    return ARTICLE[code]?.test(answer.trim()) && ARTICLE[code].test(item.t) ? 'article' : 'exact';
  }
  if (item.r && gradeTyped(answer, item.r, code) === 'exact') return 'exact';
  return full === 'wrong' ? bare : full;
}

/**
 * Where a word stands on its own in a sentence, or -1. "mer" is not found
 * inside "aimerais", nor "mata" inside "semata-mata". Scripts without spaces
 * have no such borders.
 */
export function wordAt(text, word, code) {
  const s = text.toLocaleLowerCase(code);
  if (s.length !== text.length) return -1;
  const inside = /[\p{L}\p{M}-]/u;
  for (let i = s.indexOf(word); i >= 0; i = s.indexOf(word, i + 1)) {
    if (UNSPACED.has(code) || (!inside.test(s[i - 1] ?? ' ') && !inside.test(s[i + word.length] ?? ' '))) return i;
  }
  return -1;
}

/**
 * The word list of a pair: target words, their meaning in the learner's own
 * language, and up to three examples from the pair's own sentences.
 */
export function composeWords(target, native, course) {
  const meaning = new Map(native.groups.flatMap((g) => g.items).map((i) => [i.id, i.t]));
  const code = target.code;
  const cards = course.units.flatMap((u) => u.lessons.flatMap((l) => l.cards)).map((c) => ({ ...c, low: c.t.toLocaleLowerCase(code) }));
  const toks = (c) => (c.toks ??= tokenize(c.low, course.locale, code));
  const examples = (t) => {
    const key = bareWord(t, code);
    const parts = tokenize(key, course.locale, code);
    if (!parts.length) return [];
    // The word must appear whole, so "sea" is never found inside "season".
    return cards
      .filter((c) => parts.every((p) => c.low.includes(p)) && toks(c).some((_, k) => parts.every((p, n) => c.toks[k + n] === p)))
      .sort((a, b) => toks(a).length - toks(b).length)
      .slice(0, 3)
      .map(({ t: x, g }) => ({ t: x, g }));
  };
  return {
    code,
    groups: target.groups.map((g) => ({
      ...g,
      items: g.items.map(({ id, t, r }) => {
        const ex = examples(t);
        return { id, t, ...(r ? { r } : {}), g: meaning.get(id), ...(ex.length ? { ex } : {}) };
      }),
    })),
  };
}

export const allWords = (words) => words.groups.flatMap((g) => g.items);
const met = (p, id) => !!p.words?.[id] && p.words[id].state !== 'new';
export const understood = (progress, item) => met(progress, item.id);
export const canProduce = (progress, item) => met(progress, `${item.id}>`);

/** How far a word has come, in words a learner would use. */
export function wordState(progress, item) {
  if (!met(progress, item.id)) return N('New');
  return canProduce(progress, item) ? N('Can write it') : N('Understand it');
}

export function groupDone(group, progress) {
  const n = group.items.filter((i) => met(progress, i.id)).length;
  return { met: n, total: group.items.length, done: n === group.items.length };
}

export const nextWordGroup = (words, progress) => words.groups.find((g) => !groupDone(g, progress).done) ?? null;

/** Word memories that are due: [{ item, produce }]. */
export function dueWords(words, progress, now = Date.now()) {
  return allWords(words)
    .flatMap((item) => [{ item, produce: false, id: item.id }, { item, produce: true, id: `${item.id}>` }])
    .filter((x) => met(progress, x.id) && isDue(progress.words[x.id], now))
    .sort((a, b) => progress.words[a.id].due - progress.words[b.id].due);
}

export function wordOptions(item, words, field, rand = Math.random) {
  const group = words.groups.find((g) => g.items.includes(item));
  const same = shuffle(group.items.filter((i) => i !== item), rand);
  const rest = shuffle(allWords(words).filter((i) => !group.items.includes(i)), rand);
  const out = [];
  for (const o of [...same, ...rest]) {
    if (o[field] === item[field] || o.g === item.g || out.some((x) => x[field] === o[field])) continue;
    out.push(o);
    if (out.length === 3) break;
  }
  return shuffle([item, ...out], rand);
}

/** New words from a group, or the words that are due. */
export function buildWordSession({ words, progress, group = null, caps = {}, now = Date.now(), seed = now }) {
  const rand = rng(seed);
  const items = [];
  if (group) {
    const fresh = group.items.filter((i) => !met(progress, i.id));
    const list = (fresh.length ? fresh : shuffle(group.items, rand)).slice(0, NEW_WORDS);
    for (let k = 0; k < list.length; k += 2) {
      const pair = list.slice(k, k + 2);
      pair.forEach((i) => items.push({ type: 'wordIntro', id: i.id }));
      pair.forEach((i) => items.push({ type: caps.tts && rand() < 0.5 ? 'wordHear' : 'wordMeaning', id: i.id }));
    }
    shuffle(list, rand).forEach((i) => items.push({ type: i.ex ? 'wordGap' : 'wordMeaning', id: i.id }));
    // Producing the word is its own memory and is never earned by recognising it.
    shuffle(list, rand).forEach((i) => items.push({ type: 'wordType', id: `${i.id}>` }));
    const ids = list.flatMap((i) => [i.id, `${i.id}>`]);
    return finish(words, items, { newIds: ids.filter((id) => !met(progress, id)), reviewIds: [] }, caps, seed);
  }
  const due = dueWords(words, progress, now).slice(0, MAX_WORD_REVIEWS);
  if (!due.length) return null;
  shuffle(due, rand).forEach((x) => items.push({
    type: x.produce ? 'wordType' : x.item.ex && rand() < 0.4 ? 'wordGap' : caps.tts && rand() < 0.5 ? 'wordHear' : 'wordMeaning', id: x.id, review: true,
  }));
  return finish(words, items, { newIds: [], reviewIds: due.map((x) => x.id) }, caps, seed);
}

const finish = (words, items, ids, caps, seed) => ({
  mode: 'words', code: words.code, lessonId: null, caps, seed, ...ids,
  items: items.map((it) => ({ retryType: it.id.endsWith('>') ? 'wordType' : 'wordMeaning', ...it })),
});

export function wordIndex(words) {
  const cards = new Map();
  for (const w of allWords(words)) for (const id of [w.id, `${w.id}>`]) cards.set(id, { id, t: w.t, g: w.g, say: w.t, word: w });
  return { cards };
}

export class WordRunner extends SessionRunner {
  earned = new Set();

  // Only an answer of the right kind counts: a skipped word, or a written word
  // shown as multiple choice, leaves that memory untouched.
  answer(result, tally) {
    const it = this.current;
    if (it && it.type !== 'wordIntro' && (!it.id.endsWith('>') || it.type === 'wordType')) this.earned.add(it.id);
    super.answer(result, tally);
  }

  commit(progress, now = Date.now()) {
    const words = { ...(progress.words ?? {}) };
    for (const [id, rating] of Object.entries(this.ratings())) if (this.earned.has(id)) words[id] = schedule(words[id] ?? newCard(), rating, now);
    if (this.answered) this.xp += 10;
    return { ...progress, words };
  }
}
