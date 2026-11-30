import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { rejectReason, LANGS, LESSON_SIZE } from '../scripts/build_content.mjs';

const load = (f) => JSON.parse(readFileSync(new URL(`../content/${f}`, import.meta.url)));
const catalog = load('catalog.json');
const insights = load('insights.json');

test('curation rules reject unsafe, wrong-script and oversized sentences', () => {
  assert.equal(rejectReason('ko', '다 망해라.', 'Fuck everything.'), 'unsafe');
  assert.equal(rejectReason('it', 'Gli sparo.', "I'm gonna shoot him."), 'unsafe');
  assert.equal(rejectReason('ms', 'باو اين.', 'Smell this.'), 'script');
  assert.equal(rejectReason('en', 'Smell this.', 'باو اين.'), 'script');
  assert.equal(rejectReason('zh', '你最近怎樣？', 'How are you?'), 'script');
  assert.equal(rejectReason('es', 'Tengo sed.', "I'm thirsty."), null);
  assert.equal(rejectReason('de', 'eins zwei drei vier fünf sechs sieben acht neun zehn elf', 'numbers'), 'length');
});

test('catalog lists all 15 languages with real course files', () => {
  assert.equal(catalog.languages.length, 15);
  for (const lang of catalog.languages) {
    const course = load(`${lang.code}.json`);
    assert.equal(course.code, lang.code);
    assert.ok(course.source.license.includes('CC BY'), 'attribution present');
    assert.ok(lang.lessons >= 40, `${lang.code} has ${lang.lessons} lessons`);
    const ids = new Set();
    const targets = new Set();
    for (const u of course.units)
      for (const l of u.lessons) {
        assert.equal(l.cards.length, LESSON_SIZE);
        for (const c of l.cards) {
          assert.ok(!ids.has(c.id), `duplicate id ${c.id}`);
          assert.ok(!targets.has(c.t), `duplicate sentence ${c.t}`);
          ids.add(c.id);
          targets.add(c.t);
          assert.equal(rejectReason(lang.code, c.t, c.g), null, `${lang.code}: ${c.t}`);
        }
      }
  }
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
