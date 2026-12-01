import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync } from 'node:fs';
import { rejectReason, LANGS, LESSON_SIZE } from '../scripts/build_content.mjs';
import { MIN_LESSONS } from '../scripts/build_pairs.mjs';
import { isUnsafe } from '../scripts/unsafe.mjs';
import { courseUrl, isPair } from '../app/pairs.js';

const load = (f) => JSON.parse(readFileSync(new URL(`../content/${f}`, import.meta.url)));
const catalog = load('catalog.json');
const insights = load('insights.json');

test('curation rules reject unsafe, wrong-script and oversized sentences', () => {
  assert.equal(rejectReason('ko', '다 망해라.', 'Fuck everything.'), 'unsafe');
  assert.equal(rejectReason('it', 'Gli sparo.', "I'm gonna shoot him."), 'unsafe');
  assert.equal(rejectReason('ms', 'باو اين.', 'Smell this.'), 'script');
  assert.equal(rejectReason('en', 'Smell this.', 'باو اين.'), 'script');
  assert.equal(rejectReason('zh', '你最近怎樣？', 'How are you?'), 'script');
  for (const t of ['瑪麗懂中文。', '四處都在下雨。', '我很愛妳。']) assert.equal(rejectReason('zh', t, 'x y'), 'script', t);
  for (const t of ['我有一只狗。', '这很有趣。', '这本书很著名。']) assert.equal(rejectReason('zh', t, 'x y'), null, t);
  assert.equal(rejectReason('fr', 'Le sucrier est vide.', 'وعاء السکر فارغ.', 'ar', ['Empty.']), 'script');
  assert.equal(rejectReason('ko', 'ㅋ', 'Ha.'), 'script');
  assert.equal(rejectReason('es', 'Tengo sed.', "I'm thirsty."), null);
  assert.equal(rejectReason('de', 'eins zwei drei vier fünf sechs sieben acht neun zehn elf', 'numbers'), 'length');
});

const CODES = Object.keys(LANGS);
const courseFileOf = (native, target) => load(courseUrl(native, target).replace('content/', ''));
const bytes = (dir) => readdirSync(new URL(`../content/${dir}`, import.meta.url), { recursive: true, withFileTypes: true })
  .filter((f) => f.isFile()).reduce((n, f) => n + statSync(`${f.parentPath}/${f.name}`).size, 0);

test('the catalog is neutral: 15 languages, none a default, English learnable from all others', () => {
  assert.deepEqual(catalog.languages.map((l) => l.code).sort(), [...CODES].sort());
  for (const l of catalog.languages) assert.ok(!('gloss' in l) && !('native' in l), l.code);
  for (const c of CODES) {
    if (c === 'en') continue;
    assert.ok(catalog.courses[`${c}-en`]?.lessons >= 40, `English from ${c}`);
    assert.ok(catalog.courses[`en-${c}`]?.lessons >= 40, `${c} from English`);
  }
  for (const key of Object.keys(catalog.courses)) {
    const [native, target] = key.split('-');
    assert.ok(isPair(native, target, CODES), key);
  }
});

test('every pair in the catalog is a real course, and every pair file is in the catalog', () => {
  for (const [key, c] of Object.entries(catalog.courses)) {
    const [native, target] = key.split('-');
    const course = courseFileOf(native, target);
    assert.equal(course.code, target);
    assert.equal(course.native, native);
    assert.ok(course.source.license.includes('CC BY'), 'attribution present');
    const ids = new Set();
    const targets = new Set();
    let lessons = 0;
    for (const u of course.units)
      for (const l of u.lessons) {
        lessons += 1;
        assert.equal(l.cards.length, LESSON_SIZE);
        for (const card of l.cards) {
          assert.ok(!ids.has(card.id), `${key} duplicate id ${card.id}`);
          assert.ok(!targets.has(card.t), `${key} duplicate sentence ${card.t}`);
          ids.add(card.id);
          targets.add(card.t);
          const english = target === 'en' ? [card.t] : native === 'en' ? [card.g] : [''];
          assert.equal(rejectReason(target, card.t, card.g, native, english), null, `${key}: ${card.t} | ${card.g}`);
        }
      }
    assert.deepEqual(c, { units: course.units.length, lessons, cards: ids.size }, key);
    assert.ok(lessons >= MIN_LESSONS, key);
    if (native !== 'en' && target !== 'en') assert.ok(lessons <= 60, `${key} ${lessons}`);
  }
  const files = readdirSync(new URL('../content/pairs', import.meta.url)).sort();
  const expected = Object.keys(catalog.courses).filter((k) => courseUrl(...k.split('-')).includes('/pairs/')).map((k) => `${k}.json`).sort();
  assert.deepEqual(files, expected);
});

test('a sentence is dropped when any of its English translations is unsafe or missing', () => {
  assert.equal(rejectReason('fr', 'Salut.', 'مرحبا.', 'ar', ['Hello.', 'Hell.']), 'unsafe');
  assert.equal(rejectReason('fr', 'Salut.', 'مرحبا.', 'ar', []), 'unsafe');
  assert.equal(rejectReason('fr', 'Salut.', 'مرحبا.', 'ar', ['Hello.']), null);
  assert.equal(rejectReason('en', 'One more time!', 'Bir kere daha!', 'ms'), 'language');
  assert.equal(rejectReason('ms', 'Bir kere daha!', 'One more time!'), 'language');
});

test('vulgar sentences are caught on either side, even behind a mild translation', () => {
  const bad = [['hi', 'x', 'Suck my dick.', 'en'], ['th', 'x', 'You have lovely breasts.', 'en'], ['zh', '天气真糟糕。', 'Quel temps de merde.', 'fr', ['What awful weather.']],
    ['ar', 'x', 'Ha un cazzo grande.', 'it', ['He is lucky.']], ['de', 'Das ist der Arsch der Welt.', 'x', 'fr', ['It is far away.']], ['es', 'Tom compró una pistola.', 'x', 'ja', ['Tom bought it.']]];
  for (const [code, t, g, native, english = [g]] of bad) assert.equal(rejectReason(code, t, g, native, english), 'unsafe', t + g);
  // Everyday words that merely look similar must survive.
  const good = { es: 'El cultivo necesita agua.', fr: 'Je suis content de te voir.', de: 'Der Marsch war lang.', it: 'Mi piace il calcio.', pt: 'Eu cuido da casa.', ru: 'Небо голубое, хлеб свежий.', en: 'The cocktail party was a class event.', ko: '아직 보지 못했어요.', ja: '近くそばがあります。', ar: 'الكأس على الطاولة.', tl: 'Kumain ako ng tinapay.', ms: 'Saya suka nasi.', th: 'ฉันชอบแกงกะหรี่', hi: 'मैं स्कूल जाता हूँ।', zh: '我妈妈喜欢喝茶。' };
  for (const [c, t] of Object.entries(good)) assert.equal(isUnsafe(c, t), false, `${c} ${t}`);
});

test('all content stays small enough for the Android app', () => {
  const size = bytes('.');
  assert.ok(size < 12e6, `${(size / 1e6).toFixed(1)} MB`);
});

test('every language has editorial insights with distinct registers and a word family', () => {
  for (const code of Object.keys(LANGS)) {
    const i = insights.languages[code];
    assert.ok(i, `insights for ${code}`);
    assert.notEqual(i.registers.formal.text, i.registers.casual.text, `${code} registers differ`);
    assert.ok(i.family.words.length >= 5);
    assert.ok(!JSON.stringify(i).includes('LEXICON'), 'no placeholder text');
  }
});
