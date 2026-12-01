import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync } from 'node:fs';
import { deviceLang, isRtl, langName, setUi, tr, trn, trx, uiLang } from '../app/i18n.js';
import { defaultState, validate } from '../app/store.js';
import { uiStrings } from '../scripts/ui_strings.mjs';
import { checkUi, UI_CODES } from '../scripts/check_ui.mjs';

const dict = (c) => JSON.parse(readFileSync(new URL(`../content/ui/${c}.json`, import.meta.url)));
const use = (c, dir = 'ltr') => setUi({ code: c, dir, strings: dict(c).strings });

test('every text is translated, intact and in the right script, in all 14 languages', () => {
  assert.equal(UI_CODES.length, 14);
  for (const c of UI_CODES) assert.deepEqual(checkUi(c), [], c);
});

test('the list of texts is really read from the app', () => {
  const s = uiStrings();
  assert.ok(s.size > 400, String(s.size));
  for (const k of ['Continue', 'I want to learn', 'First words', 'Can write it', 'Match']) assert.ok(s.has(k), k);
  assert.ok(s.get('{n} lessons').plural);
});

test('no visible text escapes translation', () => {
  const problems = [];
  for (const f of ['main', 'ui', 'exercises', 'activities', 'words-view', 'letters-view']) {
    const src = readFileSync(new URL(`../app/${f}.js`, import.meta.url), 'utf8');
    src.split('\n').forEach((line, i) => {
      if (/^\s*(import|\/\/|\*|\/\*)/.test(line)) return;
      // A bare capitalised phrase as an element's text, a toast or a label.
      for (const m of line.matchAll(/(?:\}, |\{\}, |toast\(|announce\(|textContent = |'aria-label': |placeholder: |title: |label: |kind: |instruction: |replaceChildren\()(['"`])([A-Z][a-z]+(?:(?!\1).)*)\1/g)) {
        if (!['Spark Lingo', 'Tatoeba', 'CC BY 2.0 FR', 'English'].includes(m[2])) problems.push(`${f}.js:${i + 1} ${m[2]}`);
      }
      for (const m of line.matchAll(/(?:\}, |\{\}, )`([^`]*[a-z]{4,} [a-z]{2,}[^`]*)`/g)) problems.push(`${f}.js:${i + 1} ${m[1]}`);
    });
  }
  assert.deepEqual(problems, []);
});

test('missing text falls back to English, never to nothing', () => {
  setUi(null);
  assert.equal(tr('Continue'), 'Continue');
  assert.equal(trn(1, '{n} lesson', '{n} lessons'), '1 lesson');
  assert.equal(trn(4, '{n} lesson', '{n} lessons'), '4 lessons');
  setUi({ code: 'fr', dir: 'ltr', strings: {} });
  assert.equal(tr('Review {n}', { n: 3 }), 'Review 3');
  assert.equal(trn(2, '{n} lesson', '{n} lessons'), '2 lessons');
  assert.deepEqual(trx('Keep {language}', { language: 'X' }), ['Keep ', 'X', '']);
  setUi(null);
});

test('counted text uses the grammar of the language', () => {
  use('ru');
  const ru = [1, 2, 5, 21].map((n) => trn(n, '{n} lesson', '{n} lessons'));
  assert.equal(new Set(ru.map((s) => s.replace(/\d+/, ''))).size, 3, ru.join());
  use('ar', 'rtl');
  assert.ok(isRtl());
  assert.equal(new Set([1, 2, 3, 11].map((n) => trn(n, '{n} lesson', '{n} lessons').replace(/[\d⁨⁩]/g, ''))).size, 4);
  assert.match(tr('Review {n}', { n: 3 }), /⁨.*3.*⁩/, 'numbers keep their direction');
  setUi(null);
  assert.equal(uiLang(), 'en');
});

test('language names come from the platform, not from us', () => {
  const es = { code: 'es', name: 'Spanish', nativeName: 'Español' };
  assert.equal(langName(es), 'Spanish');
  use('de');
  assert.equal(langName(es), 'Spanisch');
  setUi(null);
});

test('before a choice the app uses the device language, and English only as a last resort', () => {
  const codes = [...UI_CODES, 'en'];
  assert.equal(deviceLang(codes, ['pt-BR', 'en']), 'pt');
  assert.equal(deviceLang(codes, ['sv', 'ja-JP']), 'ja');
  assert.equal(deviceLang(codes, ['fil-PH']), 'tl');
  assert.equal(deviceLang(codes, ['sv']), 'en');
  assert.equal(defaultState().settings.ui, undefined);
  assert.equal(validate({ v: 2, settings: { ui: 'en' } }).settings.ui, 'en');
});

test('course content is never sent through the translator', () => {
  for (const f of readdirSync(new URL('../app/', import.meta.url)).filter((x) => x.endsWith('.js') && x !== 'i18n.js')) {
    const src = readFileSync(new URL(`../app/${f}`, import.meta.url), 'utf8');
    assert.doesNotMatch(src, /\btrx?\((?:card|c|w|x|i|preview|item|l)\.(?:t|g|r|w)\b/, f);
  }
});
