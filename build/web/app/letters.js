// Letter courses: pure logic, no DOM, no storage.
//
// Letters keep their own FSRS cards in progress.letters, apart from sentences,
// so learning letters never changes how many sentences you are said to know.

import { SessionRunner, shuffle, rng } from './session.js';
import { isDue, newCard, schedule } from './fsrs.js';

export const MAX_LETTER_REVIEWS = 12;

const LEAD = [...'ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ'];
const VOWEL = [...'ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ'];
const TAIL = ['', ...'ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ'];

/** The written parts of a word: jamo for Korean, characters otherwise. */
export function partsOf(text, code) {
  const s = text.normalize('NFC').toLocaleLowerCase(code);
  if (code !== 'ko') return [...s].filter((ch) => !/[\p{P}\p{S}\s]/u.test(ch) && !(code === 'ar' && text.length > 2 && /\p{M}|ـ/u.test(ch)));
  return [...s].flatMap((ch) => {
    const c = ch.codePointAt(0) - 0xac00;
    if (c < 0 || c > 11171) return [ch];
    return [LEAD[Math.floor(c / 588)], VOWEL[Math.floor((c % 588) / 28)], TAIL[c % 28]].filter(Boolean);
  });
}

export const allItems = (letters) => letters.groups.flatMap((g) => g.items);

export const isMet = (progress, id) => !!progress.letters?.[id] && progress.letters[id].state !== 'new';

export function groupProgress(group, progress) {
  const met = group.items.filter((i) => isMet(progress, i.l)).length;
  return { met, total: group.items.length, done: met === group.items.length };
}

export const nextGroup = (letters, progress) => letters.groups.find((g) => !groupProgress(g, progress).done) ?? null;

export const dueLetters = (letters, progress, now = Date.now()) =>
  allItems(letters).filter((i) => isMet(progress, i.l) && isDue(progress.letters[i.l], now)).sort((a, b) => progress.letters[a.l].due - progress.letters[b.l].due);

/** Two letters that cannot be told apart by ear. */
export function soundsAlike(a, b, code) {
  if (a.say && a.say === b.say) return true;
  // Chinese characters: the pinyin before the comma is the sound.
  const sound = (x) => (code === 'zh' ? x.r.split(',')[0] : x.r);
  return sound(a) === sound(b);
}

/** Three wrong answers, look-alikes from the same group first. */
export function letterOptions(item, letters, code, by, rand = Math.random) {
  const group = letters.groups.find((g) => g.items.includes(item));
  const same = shuffle(group.items, rand);
  const rest = shuffle(allItems(letters).filter((i) => !group.items.includes(i)), rand);
  const out = [];
  for (const o of [...same, ...rest]) {
    if (o === item || o.l === item.l || o.r === item.r || soundsAlike(o, item, code)) continue;
    // A choice that also appears in what is spoken would be right too.
    if (by === 'sound' && item.say && partsOf(item.say, code).join('').includes(partsOf(o.l, code).join(''))) continue;
    if (out.some((x) => x.r === o.r || x.l === o.l)) continue;
    out.push(o);
    if (out.length === 3) break;
  }
  return shuffle([item, ...out], rand);
}

/** Words the learner can read: every part has been met (or is being taught). */
export function readableWords(letters, progress, code, extra = []) {
  const known = new Set([...allItems(letters).filter((i) => isMet(progress, i.l)).map((i) => i.l), ...extra].flatMap((l) => partsOf(l, code)));
  return letters.words.filter((w) => partsOf(w.w, code).every((p) => known.has(p)));
}

// Pinyin is Latin letters, so there is no new shape to write.
const canWrite = (i) => !/^\p{Script=Latin}/u.test(i.l);

/** Session for a group of new letters, or for letters that are due. */
export function buildLetterSession({ letters, progress, group = null, caps = {}, now = Date.now(), seed = now }) {
  const rand = rng(seed);
  const code = letters.code;
  const items = [];
  const list = group ? group.items : dueLetters(letters, progress, now).slice(0, MAX_LETTER_REVIEWS);
  if (!list.length) return null;
  const hear = (i) => caps.tts && i.say;
  if (group) {
    for (let k = 0; k < list.length; k += 2) {
      const pair = list.slice(k, k + 2);
      pair.forEach((i) => items.push({ type: 'letterIntro', id: i.l }));
      pair.forEach((i) => items.push({ type: hear(i) ? 'hearTap' : 'seeSound', id: i.l }));
    }
    shuffle(list, rand).forEach((i) => items.push({ type: hear(i) && rand() < 0.4 ? 'hearTap' : 'seeSound', id: i.l }));
    if (letters.write) list.filter(canWrite).forEach((i) => items.push({ type: 'writeLetter', id: i.l }));
  } else {
    shuffle(list, rand).forEach((i) => items.push({ type: hear(i) && rand() < 0.5 ? 'hearTap' : 'seeSound', id: i.l, review: true }));
    if (letters.write) shuffle(list.filter(canWrite), rand).slice(0, 3).forEach((i) => items.push({ type: 'writeLetter', id: i.l }));
  }
  // Read and build real words made only of letters already met.
  const words = shuffle(readableWords(letters, progress, code, group ? list.map((i) => i.l) : []), rand);
  if (caps.tts) words.slice(0, 3).forEach((w, i) => items.push({ type: i < 2 && words.length >= 4 ? 'readWord' : 'buildWord', id: `w:${w.w}`, retryType: 'buildWord' }));
  const ids = list.map((i) => i.l);
  return { mode: 'letters', code, lessonId: null, items: items.map((it) => ({ retryType: 'seeSound', ...it })), newIds: group ? ids.filter((id) => !isMet(progress, id)) : [], reviewIds: group ? [] : ids, caps, seed };
}

/** Card lookup for a letter session: letters and words as cards. */
export function letterIndex(letters) {
  const cards = new Map(allItems(letters).map((i) => [i.l, { id: i.l, t: i.l, g: i.r, say: i.say, letter: i }]));
  for (const w of letters.words) cards.set(`w:${w.w}`, { id: `w:${w.w}`, t: w.w, g: w.g ? `${w.t} (${w.g})` : w.t, say: w.w, word: w });
  return { cards };
}

export class LetterRunner extends SessionRunner {
  commit(progress, now = Date.now()) {
    const letters = { ...(progress.letters ?? {}) };
    for (const [id, rating] of Object.entries(this.ratings())) letters[id] = schedule(letters[id] ?? newCard(), rating, now);
    if (this.answered) this.xp += 10;
    return { ...progress, letters };
  }
}
