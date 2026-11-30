#!/usr/bin/env node
// Letter courses: content/letters/<code>.json
//
// The tables below are written for Spark Lingo (standard facts about each
// writing system). Example words are picked from the course's own sentences,
// so every example is real and shown with its sentence and translation.
//
// Usage: node scripts/build_letters.mjs

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { LANGS, tokenize } from './build_content.mjs';
import { partsOf } from '../app/letters.js';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const OUT = path.join(ROOT, 'content/letters');

// Switched on for testing at the owner's request. A native speaker has not
// checked these scripts, so the app labels them as a test version.
export const TEST_VERSION = new Set(['ar', 'hi', 'th']);

// "letter|sound note|what the voice says" per line; say "-" for no sound.
// Optional 4th field: how the letter is displayed on a tile.
const G = (title, tip, rows) => ({ title, tip, rows: rows.trim().split('\n').map((r) => r.trim().split('|')) });

const kana = (text, sounds) => [...text].map((ch, i) => `${ch}|${sounds[i]}|${ch}`).join('\n');
const ROWS = [
  ['a i u e o', 'あいうえお', 'アイウエオ'], ['ka ki ku ke ko', 'かきくけこ', 'カキクケコ'], ['sa shi su se so', 'さしすせそ', 'サシスセソ'],
  ['ta chi tsu te to', 'たちつてと', 'タチツテト'], ['na ni nu ne no', 'なにぬねの', 'ナニヌネノ'], ['ha hi fu he ho', 'はひふへほ', 'ハヒフヘホ'],
  ['ma mi mu me mo', 'まみむめも', 'マミムメモ'], ['ya yu yo', 'やゆよ', 'ヤユヨ'], ['ra ri ru re ro', 'らりるれろ', 'ラリルレロ'], ['wa o n', 'わをん', 'ワヲン'],
  ['ga gi gu ge go', 'がぎぐげご', 'ガギグゲゴ'], ['za ji zu ze zo', 'ざじずぜぞ', 'ザジズゼゾ'], ['da ji zu de do', 'だぢづでど', 'ダヂヅデド'],
  ['ba bi bu be bo', 'ばびぶべぼ', 'バビブベボ'], ['pa pi pu pe po', 'ぱぴぷぺぽ', 'パピプペポ'],
];
const kanaGroups = (col, name) => ROWS.map(([snd, ...k], i) =>
  G(`${name} ${[...k[col]].join(' ')}`, i === 0 ? (col ? 'Katakana writes foreign words and emphasis.' : 'Hiragana writes most everyday Japanese. Each sign is one beat.') : i === 10 ? 'Two small strokes make the sound voiced: か ka becomes が ga.'.replace(/か ka becomes が ga/, col ? 'カ ka becomes ガ ga' : 'か ka becomes が ga') : i === 14 ? 'A small circle turns h into p.' : '', kana(k[col], snd.split(' '))));

export const LETTERS = {
  ko: [
    G('Basic vowels', 'A vowel alone is written with a silent ㅇ: 아 is "a".', `ㅏ|a, as in father|아
      ㅓ|eo, like the o in "son"|어
      ㅗ|o, lips rounded|오
      ㅜ|oo, as in moon|우
      ㅡ|eu, "oo" with lips spread|으
      ㅣ|ee, as in see|이`),
    G('First consonants', 'A consonant and a vowel make one block: ㄱ + ㅏ = 가.', `ㄱ|g, between g and k|가
      ㄴ|n|나
      ㄷ|d, between d and t|다
      ㄹ|r/l, a light tap|라
      ㅁ|m|마
      ㅂ|b, between b and p|바`),
    G('More consonants', 'ㅇ is silent at the start of a block and "ng" at the end: 앙.', `ㅅ|s, sh before ㅣ|사
      ㅇ|silent first, ng last|앙
      ㅈ|j|자
      ㅎ|h|하`),
    G('Vowels with y', 'One extra short stroke adds a y sound.', `ㅑ|ya|야
      ㅕ|yeo|여
      ㅛ|yo|요
      ㅠ|yu|유`),
    G('Consonants with a puff of air', 'Hold your hand at your mouth: you should feel the air.', `ㅊ|ch, with a puff|차
      ㅋ|k, with a puff|카
      ㅌ|t, with a puff|타
      ㅍ|p, with a puff|파`),
    G('Tense consonants', 'Doubled letters are tight, with no puff of air.', `ㄲ|kk, tense|까
      ㄸ|tt, tense|따
      ㅃ|pp, tense|빠
      ㅆ|ss, tense|싸
      ㅉ|jj, tense|짜`),
    G('The e vowels', 'Many speakers today say ㅐ and ㅔ the same way.', `ㅐ|e, as in bed|애
      ㅔ|e, as in bed|에
      ㅒ|ye, as in yes|얘
      ㅖ|ye, as in yes|예`),
    G('Combined vowels', 'Two vowels glide together. ㅙ, ㅚ and ㅞ usually sound alike.', `ㅘ|wa|와
      ㅝ|wo|워
      ㅟ|wi|위
      ㅢ|ui, "eu" then "ee"|의
      ㅙ|we|왜
      ㅚ|we|외
      ㅞ|we|웨`),
  ],
  ru: [
    G('Look and sound familiar', 'These work much as you expect.', `а|a, as in father|а|А а
      к|k|ка|К к
      м|m|ма|М м
      т|t|та|Т т
      о|o when stressed, like a when not|о|О о`),
    G('False friends', 'They look like Latin letters but sound different.', `в|v|ва|В в
      н|n|на|Н н
      р|r, rolled|ра|Р р
      с|s|са|С с
      у|oo, as in moon|у|У у
      х|kh, like ch in "loch"|ха|Х х
      е|ye, as in yes|е|Е е`),
    G('New shapes', '', `б|b|ба|Б б
      г|g, as in go|га|Г г
      д|d|да|Д д
      з|z|за|З з
      л|l|ла|Л л
      п|p|па|П п
      ф|f|фа|Ф ф`),
    G('New vowels', '', `и|ee, as in see|и|И и
      й|y, as in boy|ой|Й й
      э|e, as in bed|э|Э э
      ы|a deep i, tongue back|ы|Ы ы`),
    G('Hushing sounds', '', `ж|zh, like s in "measure"|жа|Ж ж
      ц|ts, as in cats|ца|Ц ц
      ч|ch|ча|Ч ч
      ш|sh, hard|ша|Ш ш
      щ|shch, long and soft sh|ща|Щ щ`),
    G('Vowels with y, and the signs', 'Ь softens the letter before it. Ъ separates sounds. Neither has a sound of its own.', `ё|yo|ё|Ё ё
      ю|yu|ю|Ю ю
      я|ya|я|Я я
      ь|soft sign, no sound|-|Ь ь
      ъ|hard sign, no sound|-|Ъ ъ`),
  ],
  ja: [
    ...kanaGroups(0, 'Hiragana'),
    G('Small kana', 'A small っ doubles the next consonant. A small ゃ ゅ ょ joins the sign before it.', `っ|doubles the next consonant|-
      きゃ|kya|きゃ
      きゅ|kyu|きゅ
      きょ|kyo|きょ
      しゃ|sha|しゃ
      ちょ|cho|ちょ`),
    ...kanaGroups(1, 'Katakana'),
    G('Long sounds and small katakana', 'The line ー makes the vowel before it last longer.', `ー|makes the vowel longer|-
      ッ|doubles the next consonant|-
      シャ|sha|シャ
      チョ|cho|チョ`),
  ],
  ar: [
    G('One boat, different dots', 'These share a shape. Count the dots and see where they sit.', `ب|b|بَ
      ت|t|تَ
      ث|th, as in think|ثَ
      ن|n|نَ
      ي|y, or long ee|يَ`),
    G('Short vowels', 'Small marks above or below the letter. Adult texts usually leave them out.', `بَ|short a (fatha)|بَ
      بِ|short i (kasra)|بِ
      بُ|short u (damma)|بُ
      بْ|no vowel (sukun)|-`),
    G('Long vowels', 'These letters make a vowel last longer. ا and و never join the letter after them.', `ا|long a|بَا
      و|w, or long oo|بُو`),
    G('One bowl, one dot', '', `ج|j|جَ
      ح|h, strong, from the throat|حَ
      خ|kh, like ch in "loch"|خَ`),
    G('Letters that do not join forward', 'They join the letter before, never the one after.', `د|d|دَ
      ذ|th, as in this|ذَ
      ر|r, tapped|رَ
      ز|z|زَ`),
    G('Teeth and loops', '', `س|s|سَ
      ش|sh|شَ
      ص|s, heavy|صَ
      ض|d, heavy|ضَ`),
    G('Heavy letters and the throat', '', `ط|t, heavy|طَ
      ظ|th of "this", heavy|ظَ
      ع|a squeeze deep in the throat|عَ
      غ|gh, like a French r|غَ`),
    G('The last shapes', '', `ف|f|فَ
      ق|q, a k far back|قَ
      ك|k|كَ
      ل|l|لَ
      م|m|مَ
      ه|h, soft|هَ`),
    G('Special signs', '', `ء|a catch in the throat (hamza)|أَ
      ة|a ending, t before another word|مَة
      ى|long a at the end of a word|مَى`),
  ],
  hi: [
    G('First vowels', 'Vowels have their own letters when they start a word.', `अ|a, short, as in about|अ
      आ|aa, as in father|आ
      इ|i, short|इ
      ई|ee|ई
      उ|u, short|उ
      ऊ|oo, long|ऊ`),
    G('More vowels', '', `ए|e, like ay in day|ए
      ऐ|ai, like a in cat or e in bed|ऐ
      ओ|o, as in go|ओ
      औ|au, like aw in law|औ`),
    G('K and friends', 'Every consonant carries a short "a" unless a mark changes it.', `क|k, no puff|क
      ख|kh, with a puff|ख
      ग|g|ग
      घ|gh, breathy|घ
      ह|h|ह`),
    G('Ch and friends', '', `च|ch, no puff|च
      छ|chh, with a puff|छ
      ज|j|ज
      झ|jh, breathy|झ`),
    G('Tongue on the teeth', '', `त|t, on the teeth|त
      थ|th, t with a puff|थ
      द|d, on the teeth|द
      ध|dh, breathy|ध
      न|n|न`),
    G('Tongue curled back', 'Curl the tip of your tongue to the roof of your mouth.', `ट|t, curled back|ट
      ठ|th, curled back with a puff|ठ
      ड|d, curled back|ड
      ढ|dh, curled back, breathy|ढ
      ण|n, curled back|ण`),
    G('Lips', '', `प|p, no puff|प
      फ|ph, p with a puff|फ
      ब|b|ब
      भ|bh, breathy|भ
      म|m|म`),
    G('The rest', '', `य|y|य
      र|r, tapped|र
      ल|l|ल
      व|v, between v and w|व
      स|s|स
      श|sh|श
      ष|sh|ष`),
    G('Vowel signs', 'After a consonant, a vowel becomes a sign around it. ि is written before but said after.', `का|kaa|का
      कि|ki, short|कि
      की|kee|की
      कु|ku, short|कु
      कू|koo|कू`),
    G('More vowel signs', '', `के|ke|के
      कै|kai|कै
      को|ko|को
      कौ|kau|कौ
      कं|kan, a nasal dot|कं`),
    G('Dots and joined letters', 'क् has a small stroke that removes its "a", so letters can join.', `ड़|r, a quick flap|ड़
      ढ़|rh, a breathy flap|ढ़
      क्ष|ksh|क्ष
      त्र|tr|त्र
      ज्ञ|gy|ज्ञ
      श्र|shr|श्र`),
  ],
  th: [
    G('Middle class consonants', 'Thai consonants have a class that helps set the tone.', `ก|k, no puff (middle)|กา
      จ|j (middle)|จา
      ด|d (middle)|ดา
      ต|t, no puff (middle)|ตา
      บ|b (middle)|บา
      ป|p, no puff (middle)|ปา
      อ|silent carrier for vowels (middle)|อา`),
    G('Long vowels', 'Vowels are written around the consonant. Here อ holds the place.', `อา|aa|อา
      อี|ee|อี
      อู|oo|อู
      เอ|e, long|เอ
      แอ|ae, long|แอ
      โอ|o, long|โอ
      ออ|aw, long|ออ`),
    G('Short vowels', '', `อะ|a, short|อะ
      อิ|i, short|อิ
      อุ|u, short|อุ
      ไอ|ai|ไอ
      เอา|ao|เอา
      อำ|am|อำ`),
    G('Low class: soft sounds', '', `น|n (low)|นา
      ม|m (low)|มา
      ร|r (low)|รา
      ล|l (low)|ลา
      ว|w (low)|วา
      ย|y (low)|ยา
      ง|ng (low)|งา`),
    G('Low class: puff of air', '', `ค|kh (low)|คา
      ช|ch (low)|ชา
      ท|th, t with a puff (low)|ทา
      พ|ph, p with a puff (low)|พา
      ฟ|f (low)|ฟา
      ซ|s (low)|ซา`),
    G('High class', 'A long vowel after these has a rising tone.', `ข|kh (high)|ขา
      ถ|th, t with a puff (high)|ถา
      ผ|ph, p with a puff (high)|ผา
      ฝ|f (high)|ฝา
      ส|s (high)|สา
      ห|h (high)|หา`),
    G('Tone marks', 'On a middle class consonant each mark has one tone.', `กา|middle tone, no mark|กา
      ก่า|low tone|ก่า
      ก้า|falling tone|ก้า
      ก๊า|high tone|ก๊า
      ก๋า|rising tone|ก๋า`),
    G('Less common letters', 'They sound like letters you know.', `ณ|n (low)|ณา
      ญ|y (low)|ญา
      ธ|th, t with a puff (low)|ธา
      ภ|ph, p with a puff (low)|ภา
      ศ|s (high)|ศา
      ษ|s (high)|ษา`),
  ],
  zh: [
    G('The four tones', 'The tone is part of the word. Same syllable, four different words.', `mā|first tone: high and level|妈|mā 妈
      má|second tone: rising|麻|má 麻
      mǎ|third tone: low, dips|马|mǎ 马
      mà|fourth tone: sharp fall|骂|mà 骂`),
    G('Pinyin: easy starts', 'Pinyin shows the sound. Characters carry the meaning.', `b|b, no puff|爸|b 爸 bà
      p|p, with a puff|怕|p 怕 pà
      m|m|猫|m 猫 māo
      d|d, no puff|大|d 大 dà
      t|t, with a puff|他|t 他 tā
      n|n|你|n 你 nǐ`),
    G('Pinyin: new sounds', '', `zh|j, tongue curled back|这|zh 这 zhè
      ch|ch, tongue curled back|吃|ch 吃 chī
      sh|sh, tongue curled back|是|sh 是 shì
      r|r, tongue curled back|人|r 人 rén
      j|j, tongue forward|家|j 家 jiā
      q|ch, tongue forward|去|q 去 qù
      x|sh, tongue forward|小|x 小 xiǎo`),
    G('Pinyin: z, c, s and ü', '', `z|dz, as in kids|在|z 在 zài
      c|ts, as in cats|菜|c 菜 cài
      s|s|三|s 三 sān
      ü|ee with rounded lips|女|ü 女 nǚ`),
    G('People', 'Characters are signs to recognise in real sentences, a few at a time.', `我|wǒ, I or me|我
      你|nǐ, you|你
      他|tā, he|他
      她|tā, she|她
      们|men, makes people plural|们
      人|rén, person|人`),
    G('Little words', '', `是|shì, is or are|是
      不|bù, not|不
      的|de, links words, like 's|的
      了|le, shows a change or finished action|了
      在|zài, at or in|在
      吗|ma, makes a yes or no question|吗`),
    G('This and that', '', `这|zhè, this|这
      那|nà, that|那
      什|shén, first half of "what"|什
      么|me, second half of "what"|么
      个|gè, counts things|个
      有|yǒu, have|有`),
    G('Doing things', '', `去|qù, go|去
      来|lái, come|来
      吃|chī, eat|吃
      看|kàn, look or read|看
      说|shuō, speak|说
      想|xiǎng, want or think|想`),
    G('Describing', '', `好|hǎo, good|好
      很|hěn, very|很
      大|dà, big|大
      小|xiǎo, small|小
      多|duō, many|多
      天|tiān, day or sky|天`),
  ],
  es: [G('Sounds and marks', 'An accent mark shows where the stress falls.', `ñ|ny, as in canyon|año
    ll|y, in most places|calle
    rr|r, rolled|perro
    j|h, strong|hijo
    ü|w, after g|pingüino
    h|silent|-
    z|th in Spain, s in Latin America|zapato`)],
  fr: [G('Sounds and marks', 'Many final letters are silent.', `é|ay, short|été
    è|e, as in bed|mère
    ç|s|garçon
    œ|like u in "burn"|sœur
    ou|oo|vous
    on|o through the nose|bonjour
    oi|wa|trois`)],
  de: [G('Sounds and marks', 'Two dots change the vowel.', `ä|e, as in bed|Mädchen
    ö|like "er" with rounded lips|schön
    ü|ee with rounded lips|grün
    ß|ss|Straße
    sch|sh|Schule
    ei|eye|mein
    ie|ee|Liebe`)],
  it: [G('Sounds and marks', 'Say double consonants longer than single ones.', `gn|ny, as in canyon|bagno
    gli|ly, as in million|famiglia
    ch|k|anche
    ci|chee|amici
    gi|jee|oggi
    sce|sheh|pesce`)],
  pt: [G('Sounds and marks', 'Brazilian pronunciation.', `ã|a through the nose|manhã
    ç|s|coração
    lh|ly, as in million|filho
    nh|ny, as in canyon|vinho
    ão|ow through the nose|não
    ê|ay, closed|você`)],
  ms: [G('Sounds and marks', 'Malay spelling is regular, with few surprises.', `c|ch|cuci
    ng|ng, as in singer|bunga
    ngg|ng then g, as in finger|tinggal
    ny|ny, as in canyon|nyanyi
    sy|sh|syarikat`)],
  tl: [G('Sounds and marks', 'Stress can change meaning but is usually not written.', `ng|ng, also at the start of a word|ngayon
    mga|said "manga", makes plurals|mga bata
    ñ|ny, in names|Niño
    ts|ch, as in church|tsokolate`)],
  en: [G('Sounds and marks', 'One spelling can have several sounds.', `th|tongue between the teeth|think
    sh|sh, one sound|ship
    ch|ch, one sound|chair
    ph|f|phone
    wh|w|what
    oo|long oo|moon
    igh|long i|night`)],
};

const WRITE = new Set(['ko', 'ru', 'ja', 'ar', 'hi', 'th', 'zh']);

// Japanese has no spaces, so automatic word splitting gives fragments. These
// are used only where they really occur in the course.
const JA_WORDS = 'これ それ あれ どこ ここ そこ いつ だれ なに もう まだ はい いいえ とても きれい いくら おはよう ありがとう すみません ください もちろん たくさん うち ねこ いぬ おいしい かわいい いっしょ ちょっと きょう テレビ コーヒー パン ホテル タクシー バス トイレ レストラン スポーツ カメラ ドア ケーキ ワイン ビール テニス サッカー ピアノ パーティー シャツ メール'.split(' ');
function japaneseWords(course) {
  const cards = course.units.flatMap((u) => u.lessons.flatMap((l) => l.cards));
  return JA_WORDS.flatMap((w) => {
    const c = cards.find((x) => x.t.includes(w));
    return c ? [{ k: w, w, t: c.t, g: c.g }] : [];
  });
}

/** Shortest course words, one sentence each, usable as examples. */
function courseWords(course, code) {
  const seen = new Map();
  for (const u of course.units) for (const l of u.lessons) for (const c of l.cards)
    for (const w of tokenize(c.t, code)) {
      const k = w.toLocaleLowerCase(code).normalize('NFC');
      if (!seen.has(k) && !/\p{N}/u.test(k)) seen.set(k, { w, t: c.t, g: c.g });
    }
  return [...seen.entries()].map(([k, v]) => ({ k, ...v })).sort((a, b) => [...a.k].length - [...b.k].length);
}

const JOIN = new Set([...'بتثنيجحخسشصضطظعغفقكلمه']);
const END = new Set([...'ادذرزو']);
const forms = (l) => (JOIN.has(l) ? [l, `${l}ـ`, `ـ${l}ـ`, `ـ${l}`] : END.has(l) ? [l, `ـ${l}`] : undefined);

export function build(code) {
  const course = JSON.parse(readFileSync(path.join(ROOT, `content/${code}.json`)));
  const words = code === 'ja' ? japaneseWords(course) : courseWords(course, code);
  const latin = !WRITE.has(code);
  const known = new Set();
  const groups = LETTERS[code].map((g, gi) => ({
    id: `${code}_L${gi + 1}`,
    title: g.title,
    ...(g.tip ? { tip: g.tip } : {}),
    items: g.rows.map(([l, r, say, show]) => {
      for (const p of partsOf(l, code)) known.add(p);
      const single = !/^[a-zāáǎàü]/.test(l) || code !== 'zh';
      // Latin spellings are ambiguous (good / moon), so only the word the voice
      // says is used there.
      const ex = latin ? words.find((w) => w.k === say?.toLocaleLowerCase(code)) ?? null : single ? words.find((w) => [...w.k].length > 1 && partsOf(w.k, code).join('').includes(partsOf(l, code).join(''))) ?? null : null;
      return {
        l, r,
        ...(say === '-' ? {} : { say }),
        ...(show ? { show } : {}),
        ...(code === 'ar' && forms(l) ? { forms: forms(l) } : {}),
        ...(ex ? { ex: { w: ex.w, t: ex.t, g: ex.g } } : {}),
      };
    }),
  }));
  // Words spelled only with taught letters, for reading practice.
  const readable = WRITE.has(code) && code !== 'zh'
    ? words.filter((w) => { const p = partsOf(w.k, code); return p.length > 1 && p.length <= 8 && p.every((x) => known.has(x)); }).slice(0, 150).map(({ w, t, g }) => ({ w, t, g }))
    : [];
  return { code, testing: TEST_VERSION.has(code), write: WRITE.has(code), groups, words: readable };
}

function main() {
  mkdirSync(OUT, { recursive: true });
  for (const code of Object.keys(LANGS)) {
    const d = build(code);
    writeFileSync(path.join(OUT, `${code}.json`), JSON.stringify(d));
    const items = d.groups.flatMap((g) => g.items);
    console.log(code.padEnd(3), `${d.groups.length} groups, ${items.length} letters, ${items.filter((i) => i.ex).length} with examples, ${d.words.length} words`, d.testing ? '(test version)' : '');
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
