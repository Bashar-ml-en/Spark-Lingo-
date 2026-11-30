// Language-aware text helpers: tokenising, normalising and grading typed answers.

export const UNSPACED = new Set(['ja', 'zh', 'th']);

const segmenters = new Map();
function segmenter(locale) {
  if (!segmenters.has(locale)) {
    segmenters.set(locale, typeof Intl.Segmenter === 'function' ? new Intl.Segmenter(locale, { granularity: 'word' }) : null);
  }
  return segmenters.get(locale);
}

/** Word tokens of a sentence, punctuation removed. */
export function tokenize(text, locale = 'en', code = locale.slice(0, 2)) {
  const seg = segmenter(locale);
  if (seg) return [...seg.segment(text)].filter((s) => s.isWordLike).map((s) => s.segment);
  if (UNSPACED.has(code)) return [...text.replace(/[\p{P}\s]/gu, '')];
  return text.split(/\s+/).map((w) => w.replace(/^[\p{P}]+|[\p{P}]+$/gu, '')).filter(Boolean);
}

/** Join tokens back into a sentence the way the language writes it. */
export const joinTokens = (tokens, code) => tokens.join(UNSPACED.has(code) ? '' : ' ');

const ARABIC_MARKS = /[ً-ٰٟۖ-ۭـ]/g; // harakat, tatweel

/** Strict-ish normal form: case, punctuation, spacing and Arabic vowel marks ignored. */
export function normalize(text, code = 'en') {
  let s = String(text ?? '').normalize('NFC').toLocaleLowerCase(code);
  if (code === 'ar') s = s.replace(ARABIC_MARKS, '');
  s = s.replace(/[’‘`´]/g, "'").replace(/[\p{P}\p{S}]/gu, (ch) => (ch === "'" ? "'" : ' '));
  if (UNSPACED.has(code)) s = s.replace(/\s+/g, '');
  return s.replace(/\s+/g, ' ').trim();
}

// In these scripts a mark is part of the letter (Hindi vowel signs, Thai vowels
// and tones, Japanese voicing), so removing it would change the word.
const MARKS_ARE_LETTERS = new Set(['hi', 'th', 'ja', 'ko', 'zh']);

/** Same as normalize but also removes accents (é→e, ß→ss, ñ→n, ё→е). */
export function fold(text, code = 'en') {
  const s = normalize(text, code);
  if (MARKS_ARE_LETTERS.has(code)) return s;
  if (code === 'ru') return s.replace(/ё/g, 'е'); // й stays й
  return s.normalize('NFD').replace(/\p{M}/gu, '').replace(/ß/g, 'ss');
}

/** Edit distance where swapping two neighbouring letters counts as one slip. */
export function levenshtein(a, b) {
  const A = [...a];
  const B = [...b];
  let prev2 = null;
  let prev = Array.from({ length: B.length + 1 }, (_, i) => i);
  for (let i = 1; i <= A.length; i++) {
    const cur = [i];
    for (let j = 1; j <= B.length; j++) {
      cur[j] = Math.min(prev[j] + 1, cur[j - 1] + 1, prev[j - 1] + (A[i - 1] === B[j - 1] ? 0 : 1));
      if (prev2 && i > 1 && j > 1 && A[i - 1] === B[j - 2] && A[i - 2] === B[j - 1]) cur[j] = Math.min(cur[j], prev2[j - 2] + 1);
    }
    prev2 = prev;
    prev = cur;
  }
  return prev[B.length];
}

/**
 * Grade a typed answer.
 *   exact   – matches (ignoring case/punctuation)
 *   accent  – right apart from accents
 *   typo    – one small slip (≤ 1 edit per 10 characters, min 1)
 *   wrong
 */
export function gradeTyped(answer, expected, code = 'en') {
  const a = normalize(answer, code);
  const e = normalize(expected, code);
  if (!a) return 'wrong';
  if (a === e) return 'exact';
  if (fold(answer, code) === fold(expected, code)) return 'accent';
  const allowed = Math.max(1, Math.floor([...e].length / 10));
  if ([...e].length >= 4 && levenshtein(a, e) <= allowed) return 'typo';
  return 'wrong';
}

/**
 * Words of the expected sentence heard in the right order (longest common
 * subsequence), so shuffled or repeated words are not over-credited.
 */
export function spokenMatch(transcript, expected, locale, code) {
  const exp = tokenize(expected, locale, code).map((t) => fold(t, code));
  const got = tokenize(transcript, locale, code).map((t) => fold(t, code));
  if (!exp.length) return { hit: 0, total: 0, ratio: 0 };
  let row = new Array(got.length + 1).fill(0);
  for (const word of exp) {
    const next = [0];
    for (let j = 1; j <= got.length; j++) next[j] = word === got[j - 1] ? row[j - 1] + 1 : Math.max(row[j], next[j - 1]);
    row = next;
  }
  const hit = row[got.length];
  return { hit, total: exp.length, ratio: hit / exp.length };
}
