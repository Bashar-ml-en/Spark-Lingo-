// On-screen letter keys, so any course can be typed without installing a
// keyboard. Key sets come from the course's own sentences.

const LATIN = new Set(['es', 'fr', 'de', 'it', 'pt', 'ms', 'tl', 'en']);

// Korean jamo in keyboard order; syllable blocks are composed as you type.
const LEAD = [...'ㄱㄲㄴㄷㄸㄹㅁㅂㅃㅅㅆㅇㅈㅉㅊㅋㅌㅍㅎ'];
const VOWEL = [...'ㅏㅐㅑㅒㅓㅔㅕㅖㅗㅘㅙㅚㅛㅜㅝㅞㅟㅠㅡㅢㅣ'];
const TAIL = ['', ...'ㄱㄲㄳㄴㄵㄶㄷㄹㄺㄻㄼㄽㄾㄿㅀㅁㅂㅄㅅㅆㅇㅈㅊㅋㅌㅍㅎ'];
const VOWEL_PAIR = { 'ㅗㅏ': 'ㅘ', 'ㅗㅐ': 'ㅙ', 'ㅗㅣ': 'ㅚ', 'ㅜㅓ': 'ㅝ', 'ㅜㅔ': 'ㅞ', 'ㅜㅣ': 'ㅟ', 'ㅡㅣ': 'ㅢ' };
const TAIL_PAIR = { 'ㄱㅅ': 'ㄳ', 'ㄴㅈ': 'ㄵ', 'ㄴㅎ': 'ㄶ', 'ㄹㄱ': 'ㄺ', 'ㄹㅁ': 'ㄻ', 'ㄹㅂ': 'ㄼ', 'ㄹㅅ': 'ㄽ', 'ㄹㅌ': 'ㄾ', 'ㄹㅍ': 'ㄿ', 'ㄹㅎ': 'ㅀ', 'ㅂㅅ': 'ㅄ' };
const split = (map) => Object.fromEntries(Object.entries(map).map(([k, v]) => [v, [...k]]));
const VOWEL_SPLIT = split(VOWEL_PAIR);
const TAIL_SPLIT = split(TAIL_PAIR);

const block = (l, v, t = '') => String.fromCharCode(0xac00 + (LEAD.indexOf(l) * 21 + VOWEL.indexOf(v)) * 28 + TAIL.indexOf(t));
function unblock(ch) {
  const c = ch.charCodeAt(0) - 0xac00;
  if (c < 0 || c > 11171) return null;
  return { l: LEAD[Math.floor(c / 588)], v: VOWEL[Math.floor((c % 588) / 28)], t: TAIL[c % 28] };
}

/** Text after typing one jamo at its end, composing syllable blocks. */
export function addJamo(text, jamo) {
  const chars = [...text];
  const last = chars.pop() ?? '';
  const head = chars.join('');
  const isVowel = VOWEL.includes(jamo);
  if (LEAD.includes(last) && isVowel) return head + block(last, jamo);
  const s = last && unblock(last);
  if (!s) return text + jamo;
  if (isVowel) {
    if (!s.t) {
      const pair = VOWEL_PAIR[s.v + jamo];
      return pair ? head + block(s.l, pair) : text + jamo;
    }
    // A vowel takes the final consonant with it into a new block.
    const parts = TAIL_SPLIT[s.t];
    const keep = parts ? parts[0] : '';
    const move = parts ? parts[1] : s.t;
    return head + block(s.l, s.v, keep) + block(move, jamo);
  }
  if (!s.t) return TAIL.includes(jamo) ? head + block(s.l, s.v, jamo) : text + jamo;
  const pair = TAIL_PAIR[s.t + jamo];
  return pair ? head + block(s.l, s.v, pair) : text + jamo;
}

/** Text after backspace: Korean loses one jamo, other scripts one code point. */
export function backspace(text) {
  const chars = [...text];
  const last = chars.pop();
  if (!last) return '';
  const s = unblock(last);
  const head = chars.join('');
  if (!s) return head;
  if (s.t) return head + block(s.l, s.v, TAIL_SPLIT[s.t]?.[0] ?? '');
  if (VOWEL_SPLIT[s.v]) return head + block(s.l, VOWEL_SPLIT[s.v][0]);
  return head + s.l;
}

/** Letter keys for a course, or null when the device keyboard is enough. */
export function keysFor(code, sentences) {
  if (LATIN.has(code) || code === 'ja' || code === 'zh') return null;
  if (code === 'ko') return [...'ㄱㄴㄷㄹㅁㅂㅅㅇㅈㅊㅋㅌㅍㅎㄲㄸㅃㅆㅉㅏㅑㅓㅕㅗㅛㅜㅠㅡㅣㅐㅒㅔㅖ'];
  const script = { ar: /\p{Script=Arabic}/u, ru: /\p{Script=Cyrillic}/u, hi: /\p{Script=Devanagari}/u, th: /\p{Script=Thai}/u }[code];
  if (!script) return null;
  const seen = new Set();
  for (const s of sentences) {
    for (const ch of s.normalize('NFC').toLocaleLowerCase(code)) {
      if (!script.test(ch) || /\p{P}|\p{S}|\p{N}/u.test(ch)) continue;
      if (code === 'ar' && /\p{M}|ـ/u.test(ch)) continue; // vowel marks are not graded
      seen.add(ch);
    }
  }
  return [...seen].sort((a, b) => a.codePointAt(0) - b.codePointAt(0));
}

/** Combining marks need a carrier to be readable on a key. */
export const keyLabel = (ch) => (/\p{M}/u.test(ch) ? `◌${ch}` : ch);

export function press(text, key, code) {
  return code === 'ko' ? addJamo(text, key) : text + key;
}
