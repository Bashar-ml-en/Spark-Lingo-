#!/usr/bin/env node
// Spark Lingo content pipeline.
//
// Reads the raw Tatoeba-derived sentence pairs in assets/curriculum/language_pack.json
// and produces curated, learner-ready courses in content/<code>.json plus
// content/catalog.json.
//
// Curation rules (each is tested in tests/content.test.mjs):
//   1. Learner-safe: drop profanity, violence, sexual and drug content.
//   2. Correct script on both sides: Malay is Rumi (Latin) only, Mandarin is
//      Simplified only. Sentences known to be in the wrong language are dropped.
//   3. Beginner-sized: 1–10 words (≤ 18 characters for unspaced scripts).
//   4. No near-duplicates: one target sentence per meaning, one meaning per sentence.
//   5. Ordered by difficulty, grouped into themes by the meaning of the sentence.
//
// This file builds the courses taught from English, and English from Malay.
// All other pairs come from scripts/build_pairs.mjs, which also needs them.
//
// Usage: node scripts/build_content.mjs && node scripts/build_pairs.mjs <tatoeba folder>

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { TRADITIONAL } from './traditional.mjs';
import { isUnsafe } from './unsafe.mjs';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const SRC = path.join(ROOT, 'assets/curriculum/language_pack.json');
const OUT = path.join(ROOT, 'content');

export const LANGS = {
  es: { name: 'Spanish', nativeName: 'Español', locale: 'es-ES', dir: 'ltr', flag: '🇪🇸', native: 'en', script: 'latin' },
  fr: { name: 'French', nativeName: 'Français', locale: 'fr-FR', dir: 'ltr', flag: '🇫🇷', native: 'en', script: 'latin' },
  de: { name: 'German', nativeName: 'Deutsch', locale: 'de-DE', dir: 'ltr', flag: '🇩🇪', native: 'en', script: 'latin' },
  it: { name: 'Italian', nativeName: 'Italiano', locale: 'it-IT', dir: 'ltr', flag: '🇮🇹', native: 'en', script: 'latin' },
  pt: { name: 'Portuguese', nativeName: 'Português', locale: 'pt-BR', dir: 'ltr', flag: '🇧🇷', native: 'en', script: 'latin' },
  ar: { name: 'Arabic', nativeName: 'العربية', locale: 'ar-SA', dir: 'rtl', flag: '🇸🇦', native: 'en', script: 'arabic' },
  ja: { name: 'Japanese', nativeName: '日本語', locale: 'ja-JP', dir: 'ltr', flag: '🇯🇵', native: 'en', script: 'cjk' },
  zh: { name: 'Mandarin', nativeName: '中文 (简体)', locale: 'zh-CN', dir: 'ltr', flag: '🇨🇳', native: 'en', script: 'cjk' },
  ko: { name: 'Korean', nativeName: '한국어', locale: 'ko-KR', dir: 'ltr', flag: '🇰🇷', native: 'en', script: 'hangul' },
  ru: { name: 'Russian', nativeName: 'Русский', locale: 'ru-RU', dir: 'ltr', flag: '🇷🇺', native: 'en', script: 'cyrillic' },
  hi: { name: 'Hindi', nativeName: 'हिन्दी', locale: 'hi-IN', dir: 'ltr', flag: '🇮🇳', native: 'en', script: 'devanagari' },
  th: { name: 'Thai', nativeName: 'ไทย', locale: 'th-TH', dir: 'ltr', flag: '🇹🇭', native: 'en', script: 'thai' },
  ms: { name: 'Malay', nativeName: 'Bahasa Melayu', locale: 'ms-MY', dir: 'ltr', flag: '🇲🇾', native: 'en', script: 'latin' },
  tl: { name: 'Tagalog', nativeName: 'Tagalog', locale: 'fil-PH', dir: 'ltr', flag: '🇵🇭', native: 'en', script: 'latin' },
  en: { name: 'English', nativeName: 'English', locale: 'en-US', dir: 'ltr', flag: '🇬🇧', native: 'ms', script: 'latin' },
};

const TRAD_RE = new RegExp(`[${[...new Set(TRADITIONAL)].join('')}]`);
const ARABIC_RE = /[؀-ۿ]/;
const LATIN_LETTER_RE = /[A-Za-zÀ-ÿ]/;

const UNSPACED = new Set(['ja', 'zh', 'th']);

// Themes, in teaching order. A sentence goes into the first theme whose
// keywords appear in its meaning (English side).
export const THEMES = [
  { id: 'basics', title: 'First words', icon: '👋', kw: ['hello', 'hi', 'goodbye', 'bye', 'good morning', 'good night', 'good evening', 'thank\\w*', 'please', 'sorry', 'excuse me', 'welcome', 'yes', 'no problem', 'how are you', 'nice to meet', 'see you', 'my name', 'your name', 'cheers'] },
  { id: 'people', title: 'People & family', icon: '👪', kw: ['mother', 'father', 'mom', 'dad', 'brother\\w*', 'sister\\w*', 'son', 'daughter', 'family', 'parents', 'friend\\w*', 'wife', 'husband', 'child\\w*', 'kids?', 'baby', 'grand\\w*', 'uncle', 'aunt', 'cousin', 'boy', 'girl', 'man', 'woman', 'people', 'neighbou?r\\w*'] },
  { id: 'food', title: 'Food & drink', icon: '🍜', kw: ['eat\\w*', 'ate', 'food', 'drink\\w*', 'water', 'coffee', 'tea', 'milk', 'juice', 'hungry', 'thirsty', 'breakfast', 'lunch', 'dinner', 'cook\\w*', 'rice', 'bread', 'fruit', 'apple\\w*', 'banana\\w*', 'meat', 'fish', 'egg\\w*', 'restaurant', 'delicious', 'sugar', 'cake', 'soup', 'vegetable\\w*', 'kitchen'] },
  { id: 'home', title: 'Home & daily life', icon: '🏠', kw: ['house', 'home', 'room', 'bed', 'sleep\\w*', 'wake', 'woke', 'door', 'window', 'table', 'chair', 'clean\\w*', 'wash\\w*', 'shower', 'tv', 'television', 'phone', 'book\\w*', 'read\\w*', 'music', 'watch\\w*', 'dog\\w*', 'cat\\w*', 'garden', 'live', 'lives'] },
  { id: 'travel', title: 'Getting around', icon: '🚆', kw: ['go', 'going', 'went', 'come', 'coming', 'came', 'where', 'station', 'train', 'bus', 'car', 'taxi', 'airport', 'plane', 'hotel', 'street', 'road', 'left', 'right', 'here', 'there', 'city', 'country', 'travel\\w*', 'trip', 'walk\\w*', 'drive', 'map', 'ticket', 'japan', 'france', 'china', 'america', 'tokyo', 'paris', 'boston', 'london', 'australia'] },
  { id: 'shopping', title: 'Shopping & money', icon: '🛍️', kw: ['buy', 'bought', 'sell', 'sold', 'shop\\w*', 'store', 'market', 'money', 'price', 'cost\\w*', 'cheap', 'expensive', 'pay', 'paid', 'dollars?', 'yen', 'how much', 'clothes', 'shirt', 'shoes', 'bag', 'gift', 'present'] },
  { id: 'time', title: 'Time & weather', icon: '⛅', kw: ['today', 'tomorrow', 'yesterday', 'tonight', 'morning', 'evening', 'night', 'week\\w*', 'month\\w*', 'year\\w*', 'time', 'hour\\w*', 'minute\\w*', 'o\'clock', 'monday', 'tuesday', 'wednesday', 'thursday', 'friday', 'saturday', 'sunday', 'weekend', 'summer', 'winter', 'spring', 'autumn', 'weather', 'rain\\w*', 'snow\\w*', 'sun\\w*', 'hot', 'cold', 'warm', 'wind\\w*', 'early', 'late', 'now', 'soon'] },
  { id: 'work', title: 'Work & study', icon: '💼', kw: ['work\\w*', 'job', 'office', 'boss', 'meeting', 'company', 'school', 'student\\w*', 'teacher\\w*', 'class', 'study', 'studied', 'learn\\w*', 'english', 'french', 'japanese', 'language\\w*', 'homework', 'exam', 'test', 'university', 'busy', 'write', 'wrote', 'computer'] },
  { id: 'health', title: 'Health & body', icon: '🩺', kw: ['sick', 'ill', 'doctor', 'hospital', 'medicine', 'head\\w*', 'tooth', 'teeth', 'stomach', 'hand\\w*', 'eyes?', 'feet', 'foot', 'leg\\w*', 'tired', 'rest', 'healthy', 'health', 'fever', 'cold', 'pain', 'exercise', 'swim\\w*', 'run\\w*'] },
  { id: 'feelings', title: 'Feelings & opinions', icon: '💬', kw: ['happy', 'sad', 'angry', 'afraid', 'scared', 'love', 'like', 'likes', 'want\\w*', 'think', 'believe', 'feel\\w*', 'glad', 'sure', 'agree', 'right', 'wrong', 'beautiful', 'good', 'bad', 'great', 'fun', 'interesting', 'boring', 'worried', 'surprised', 'hope', 'wish'] },
];
const THEME_RES = THEMES.map((t) => ({ ...t, re: new RegExp(`\\b(${t.kw.join('|')})\\b`, 'i') }));
export const REST_THEME = { id: 'conversation', title: 'Everyday conversation', icon: '🗣️' };

export const LESSON_SIZE = 8;

const clean = (s) => String(s ?? '').normalize('NFC').replace(/\s+/g, ' ').trim();

// Creating a segmenter is slow, and this runs for hundreds of thousands of sentences.
const segmenters = new Map();
export function tokenize(text, code) {
  if (!segmenters.has(code)) segmenters.set(code, new Intl.Segmenter(LANGS[code]?.locale ?? code, { granularity: 'word' }));
  const seg = segmenters.get(code);
  return [...seg.segment(text)].filter((s) => s.isWordLike).map((s) => s.segment);
}

export function cardId(code, target) {
  return code + '_' + createHash('sha1').update(target).digest('hex').slice(0, 10);
}

// Labelled as Malay in the source, but Turkish.
const WRONG_LANGUAGE = new Set(['Bir kere daha!']);

/** Why one side of a pair is in the wrong script or language, or null. */
export function scriptReason(code, text) {
  if (WRONG_LANGUAGE.has(text)) return 'language';
  if (code === 'ms' && (ARABIC_RE.test(text) || !LATIN_LETTER_RE.test(text))) return 'script';
  if (code === 'zh' && TRAD_RE.test(text)) return 'script';
  if (code === 'ar' && /[کیگپچژ]/.test(text)) return 'script'; // Persian and Urdu letters
  if (code === 'ja' && !/[\u3040-\u30ff\u4e00-\u9fff]/.test(text)) return 'script';
  if (code === 'ko' && !/[\uac00-\ud7a3]/.test(text)) return 'script';
  if (code === 'ko' && /읍니다/.test(text)) return 'archaic';
  return null;
}

/** True when a beginner can handle the length. */
export function fitsLength(code, text) {
  return UNSPACED.has(code) ? [...text].length <= 18 : tokenize(text, code).length <= 10;
}

/** Why a pair is rejected, or null when it is kept. `meanings` are English. */
export function rejectReason(code, target, gloss, native = LANGS[code].native, meanings = [code === 'en' ? target : gloss]) {
  if (!target || !gloss) return 'empty';
  if (!meanings.length || meanings.some((m) => isUnsafe('en', m)) || isUnsafe(code, target) || isUnsafe(native, gloss)) return 'unsafe';
  const script = scriptReason(code, target) ?? scriptReason(native, gloss);
  if (script) return script;
  if (target === gloss) return 'untranslated';
  if (tokenize(target, code).length < 1) return 'empty';
  return fitsLength(code, target) ? null : 'length';
}

/** Rough difficulty: longer sentences and longer words are harder. */
export function difficulty(code, target) {
  const toks = tokenize(target, code);
  const chars = [...target.replace(/\s/g, '')].length;
  return UNSPACED.has(code) ? chars : toks.length * 2 + chars / Math.max(1, toks.length) / 3;
}

/** How often each word form appears in a course's own sentences. */
export function wordCounts(code, targets) {
  const counts = new Map();
  for (const t of targets) for (const w of tokenize(t.toLowerCase(), code)) counts.set(w, (counts.get(w) ?? 0) + 1);
  return counts;
}

/**
 * Order for "First words": short everyday phrases first. Uses the length of
 * the meaning, how common the words are within the course, and difficulty.
 * This is frequency in our sentences, not in the language as a whole.
 */
export function firstWordsRank(code, pair, counts) {
  const meaning = pair.meaning ?? (code === 'en' ? pair.target : pair.gloss);
  const words = meaning.split(/\s+/).length;
  const toks = tokenize(pair.target.toLowerCase(), code);
  const rarity = toks.reduce((n, w) => n + 1 / (counts.get(w) ?? 1), 0) / Math.max(1, toks.length);
  return words * 2 + rarity * 3 + difficulty(code, pair.target) / 4;
}

export function themeOf(meaning) {
  return THEME_RES.find((t) => t.re.test(meaning)) ?? REST_THEME;
}

/** Raw cards: { front, back, meanings? }. Meanings are English; by default the
 * side that is already English. */
export function curate(code, rawCards, native = LANGS[code].native, pick = (theme, items) => items) {
  const stats = { input: rawCards.length, kept: 0, rejected: {} };
  const byTarget = new Map();
  for (const c of rawCards) {
    const target = clean(c.front);
    const gloss = clean(c.back);
    const meanings = c.meanings ?? [code === 'en' ? target : gloss];
    const why = rejectReason(code, target, gloss, native, meanings);
    if (why) {
      stats.rejected[why] = (stats.rejected[why] ?? 0) + 1;
      continue;
    }
    if (!byTarget.has(target)) byTarget.set(target, { target, gloss, meaning: meanings[0], n: c.n ?? 0 });
  }
  // One target per meaning: keep the shortest wording of each gloss.
  const byGloss = new Map();
  for (const p of byTarget.values()) {
    const key = p.gloss.toLowerCase().replace(/[^\p{L}\p{M}\p{N} ]/gu, '');
    const prev = byGloss.get(key);
    if (!prev || [...p.target].length < [...prev.target].length) byGloss.set(key, p);
  }
  const dupes = byTarget.size - byGloss.size;
  if (dupes) stats.rejected.duplicate = dupes;

  const grouped = new Map();
  for (const p of byGloss.values()) {
    const theme = themeOf(p.meaning);
    if (!grouped.has(theme.id)) grouped.set(theme.id, { theme, items: [] });
    grouped.get(theme.id).items.push({ ...p, d: difficulty(code, p.target) });
  }

  const counts = wordCounts(code, [...byTarget.keys()]);
  const order = [...THEMES, REST_THEME].map((t) => t.id);
  const units = [];
  for (const id of order) {
    const g = grouped.get(id);
    if (!g || g.items.length < LESSON_SIZE) continue;
    g.items.sort((a, b) => a.d - b.d || a.target.localeCompare(b.target));
    g.items = pick(id, g.items);
    if (id === 'basics') {
      // Same sentences as before, in a friendlier order (ids do not change).
      g.items = g.items.slice(0, g.items.length - (g.items.length % LESSON_SIZE));
      g.items.sort((a, b) => firstWordsRank(code, a, counts) - firstWordsRank(code, b, counts) || a.target.localeCompare(b.target));
    }
    const usable = g.items.slice(0, g.items.length - (g.items.length % LESSON_SIZE));
    const lessons = [];
    for (let i = 0; i < usable.length; i += LESSON_SIZE) {
      lessons.push({
        id: `${code}_${id}_${lessons.length + 1}`,
        cards: usable.slice(i, i + LESSON_SIZE).map((p) => ({ id: cardId(code, p.target), t: p.target, g: p.gloss })),
      });
    }
    stats.kept += usable.length;
    units.push({ id: `${code}_${id}`, title: g.theme.title, icon: g.theme.icon, lessons });
  }
  return { units, stats };
}

/** A course file: who it is for, what it teaches, and where it comes from. */
export function courseFile(code, native, units) {
  return {
    code,
    ...LANGS[code],
    native,
    source: {
      name: 'Tatoeba',
      url: 'https://tatoeba.org',
      license: 'CC BY 2.0 FR',
      licenseUrl: 'https://creativecommons.org/licenses/by/2.0/fr/',
      note: 'Sentences and translations by Tatoeba contributors, filtered and ordered by Spark Lingo.',
    },
    units,
  };
}

export const rawCards = (pack, code) => pack[code].units.flatMap((u) => u.lessons.flatMap((l) => l.cards ?? []));
export const readPack = () => JSON.parse(readFileSync(SRC, 'utf8'));

function main() {
  const pack = readPack();
  mkdirSync(OUT, { recursive: true });
  for (const code of Object.keys(LANGS)) {
    const { units, stats } = curate(code, rawCards(pack, code));
    writeFileSync(path.join(OUT, `${code}.json`), JSON.stringify(courseFile(code, LANGS[code].native, units)));
    console.log(code.padEnd(3), `kept ${String(stats.kept).padStart(4)} / ${stats.input}`, JSON.stringify(stats.rejected));
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
