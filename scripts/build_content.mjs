#!/usr/bin/env node
// Spark Lingo content pipeline.
//
// Reads the raw Tatoeba-derived sentence pairs in assets/curriculum/language_pack.json
// and produces curated, learner-ready courses in content/<code>.json plus
// content/catalog.json.
//
// Curation rules (each is tested in tests/content.test.mjs):
//   1. Learner-safe: drop profanity, violence, sexual and drug content.
//   2. Correct script: Malay courses keep Rumi (Latin) only, Mandarin keeps
//      Simplified only, the English course keeps Latin-script Malay glosses only.
//   3. Beginner-sized: 1–10 words (≤ 18 characters for unspaced scripts).
//   4. No near-duplicates: one target sentence per meaning, one meaning per sentence.
//   5. Ordered by difficulty, grouped into themes by the meaning of the sentence.
//
// Usage: node scripts/build_content.mjs

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { createHash } from 'node:crypto';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const SRC = path.join(ROOT, 'assets/curriculum/language_pack.json');
const OUT = path.join(ROOT, 'content');

export const LANGS = {
  es: { name: 'Spanish', nativeName: 'Español', locale: 'es-ES', dir: 'ltr', flag: '🇪🇸', gloss: 'en', script: 'latin' },
  fr: { name: 'French', nativeName: 'Français', locale: 'fr-FR', dir: 'ltr', flag: '🇫🇷', gloss: 'en', script: 'latin' },
  de: { name: 'German', nativeName: 'Deutsch', locale: 'de-DE', dir: 'ltr', flag: '🇩🇪', gloss: 'en', script: 'latin' },
  it: { name: 'Italian', nativeName: 'Italiano', locale: 'it-IT', dir: 'ltr', flag: '🇮🇹', gloss: 'en', script: 'latin' },
  pt: { name: 'Portuguese', nativeName: 'Português', locale: 'pt-BR', dir: 'ltr', flag: '🇧🇷', gloss: 'en', script: 'latin' },
  ar: { name: 'Arabic', nativeName: 'العربية', locale: 'ar-SA', dir: 'rtl', flag: '🇸🇦', gloss: 'en', script: 'arabic' },
  ja: { name: 'Japanese', nativeName: '日本語', locale: 'ja-JP', dir: 'ltr', flag: '🇯🇵', gloss: 'en', script: 'cjk' },
  zh: { name: 'Mandarin', nativeName: '中文 (简体)', locale: 'zh-CN', dir: 'ltr', flag: '🇨🇳', gloss: 'en', script: 'cjk' },
  ko: { name: 'Korean', nativeName: '한국어', locale: 'ko-KR', dir: 'ltr', flag: '🇰🇷', gloss: 'en', script: 'hangul' },
  ru: { name: 'Russian', nativeName: 'Русский', locale: 'ru-RU', dir: 'ltr', flag: '🇷🇺', gloss: 'en', script: 'cyrillic' },
  hi: { name: 'Hindi', nativeName: 'हिन्दी', locale: 'hi-IN', dir: 'ltr', flag: '🇮🇳', gloss: 'en', script: 'devanagari' },
  th: { name: 'Thai', nativeName: 'ไทย', locale: 'th-TH', dir: 'ltr', flag: '🇹🇭', gloss: 'en', script: 'thai' },
  ms: { name: 'Malay', nativeName: 'Bahasa Melayu', locale: 'ms-MY', dir: 'ltr', flag: '🇲🇾', gloss: 'en', script: 'latin' },
  tl: { name: 'Tagalog', nativeName: 'Tagalog', locale: 'fil-PH', dir: 'ltr', flag: '🇵🇭', gloss: 'en', script: 'latin' },
  en: { name: 'English', nativeName: 'English', locale: 'en-US', dir: 'ltr', flag: '🇬🇧', gloss: 'ms', script: 'latin' },
};

// Words that make a sentence unsuitable for a general-audience course.
// Matched on the English side of the pair, as whole words.
const UNSAFE = [
  'fuck\\w*', 'shit\\w*', 'damn\\w*', 'bitch\\w*', 'bastard\\w*', 'ass', 'asshole', 'crap', 'hell',
  'kill\\w*', 'murder\\w*', 'shoot\\w*', 'shot', 'gun\\w*', 'knife', 'stab\\w*', 'bomb\\w*', 'weapon\\w*',
  'dead', 'die', 'died', 'dies', 'dying', 'death', 'suicide', 'corpse', 'blood\\w*',
  'sex\\w*', 'naked', 'nude', 'rape\\w*', 'kiss\\w*', 'drunk', 'beer', 'wine', 'vodka', 'whisk(e)?y', 'booze',
  'drug\\w*', 'cocaine', 'marijuana', 'smoke', 'smoking', 'cigarette\\w*',
  'stupid', 'idiot\\w*', 'moron\\w*', 'ugly', 'fat', 'hate\\w*', 'shut up', 'loser', 'dumb',
  'prison', 'jail', 'arrest\\w*', 'steal\\w*', 'stole\\w*', 'thief', 'rob\\w*', 'hit', 'hurt', 'beat',
  'war', 'enemy', 'god', 'devil', 'hell', 'pray\\w*', 'church', 'religion',
];
const UNSAFE_RE = new RegExp(`\\b(${UNSAFE.join('|')})\\b`, 'i');

// Characters that only exist in Traditional Chinese (common ones). A sentence with
// any of these is not Simplified and is dropped from the Mandarin course.
const TRADITIONAL = '們這個來說時會對後還沒長開關門問間點現電話學認語國見讓錢買賣東車過樂麼為與從當應該給頭體氣愛覺歡紙號寫書網業雙歲歷總種區醫藥員帶飯館動樣經師廣場鐘線邊視聽讀詞實戰無機發兩們葉綠藍紅魚鳥馬雞貓狗熱風雲傘飛園筆衛層樓燈們幫謝請陽陰塊趕鬧難題親媽爺妳們誰幾嗎們兒裡廳傳務幹嗎蘋韓獨優質準備報紙興趣記憶';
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
const REST_THEME = { id: 'conversation', title: 'Everyday conversation', icon: '🗣️' };

export const LESSON_SIZE = 8;

const clean = (s) => String(s ?? '').normalize('NFC').replace(/\s+/g, ' ').trim();

export function tokenize(text, code) {
  const seg = new Intl.Segmenter(LANGS[code]?.locale ?? code, { granularity: 'word' });
  return [...seg.segment(text)].filter((s) => s.isWordLike).map((s) => s.segment);
}

export function cardId(code, target) {
  return code + '_' + createHash('sha1').update(target).digest('hex').slice(0, 10);
}

/** Why a pair is rejected, or null when it is kept. */
export function rejectReason(code, target, gloss) {
  const meaning = code === 'en' ? target : gloss;
  if (!target || !gloss) return 'empty';
  if (UNSAFE_RE.test(meaning)) return 'unsafe';
  if (code === 'ms' && ARABIC_RE.test(target)) return 'script';
  if (code === 'en' && (ARABIC_RE.test(gloss) || !LATIN_LETTER_RE.test(gloss))) return 'script';
  if (code === 'zh' && TRAD_RE.test(target)) return 'script';
  if (code === 'ko' && /읍니다/.test(target)) return 'archaic';
  if (target === gloss) return 'untranslated';
  const words = tokenize(target, code).length;
  if (words < 1) return 'empty';
  if (UNSPACED.has(code)) {
    if ([...target].length > 18) return 'length';
  } else if (words > 10) {
    return 'length';
  }
  return null;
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
  const meaning = code === 'en' ? pair.target : pair.gloss;
  const words = meaning.split(/\s+/).length;
  const toks = tokenize(pair.target.toLowerCase(), code);
  const rarity = toks.reduce((n, w) => n + 1 / (counts.get(w) ?? 1), 0) / Math.max(1, toks.length);
  return words * 2 + rarity * 3 + difficulty(code, pair.target) / 4;
}

export function themeOf(meaning) {
  return THEME_RES.find((t) => t.re.test(meaning)) ?? REST_THEME;
}

export function curate(code, rawCards) {
  const stats = { input: rawCards.length, kept: 0, rejected: {} };
  const byTarget = new Map();
  for (const c of rawCards) {
    const target = clean(c.front);
    const gloss = clean(c.back);
    const why = rejectReason(code, target, gloss);
    if (why) {
      stats.rejected[why] = (stats.rejected[why] ?? 0) + 1;
      continue;
    }
    if (!byTarget.has(target)) byTarget.set(target, { target, gloss });
  }
  // One target per meaning: keep the shortest wording of each gloss.
  const byGloss = new Map();
  for (const p of byTarget.values()) {
    const key = p.gloss.toLowerCase().replace(/[^\p{L}\p{N} ]/gu, '');
    const prev = byGloss.get(key);
    if (!prev || [...p.target].length < [...prev.target].length) byGloss.set(key, p);
  }
  const dupes = byTarget.size - byGloss.size;
  if (dupes) stats.rejected.duplicate = dupes;

  const grouped = new Map();
  for (const p of byGloss.values()) {
    const meaning = code === 'en' ? p.target : p.gloss;
    const theme = themeOf(meaning);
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

function main() {
  const pack = JSON.parse(readFileSync(SRC, 'utf8'));
  mkdirSync(OUT, { recursive: true });
  const catalog = [];
  for (const [code, meta] of Object.entries(LANGS)) {
    const raw = pack[code].units.flatMap((u) => u.lessons.flatMap((l) => l.cards ?? []));
    const { units, stats } = curate(code, raw);
    const course = {
      code,
      ...meta,
      source: {
        name: 'Tatoeba',
        url: 'https://tatoeba.org',
        license: 'CC BY 2.0 FR',
        licenseUrl: 'https://creativecommons.org/licenses/by/2.0/fr/',
        note: 'Sentences and translations by Tatoeba contributors, filtered and ordered by Spark Lingo.',
      },
      units,
    };
    writeFileSync(path.join(OUT, `${code}.json`), JSON.stringify(course));
    const cards = units.reduce((n, u) => n + u.lessons.length * LESSON_SIZE, 0);
    catalog.push({ code, ...meta, units: units.length, lessons: units.reduce((n, u) => n + u.lessons.length, 0), cards });
    console.log(code.padEnd(3), `kept ${String(stats.kept).padStart(4)} / ${stats.input}`, JSON.stringify(stats.rejected));
  }
  writeFileSync(path.join(OUT, 'catalog.json'), JSON.stringify({ version: 2, languages: catalog }, null, 1));
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
