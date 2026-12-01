#!/usr/bin/env node
// Mechanical checks for content/ui/<code>.json. It cannot judge whether a
// translation is good, only whether it is complete, intact and in the right script.
// Usage: node scripts/check_ui.mjs [code ...]

import { existsSync, readFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { uiStrings } from './ui_strings.mjs';
import { LANGS } from './build_content.mjs';
import { TRADITIONAL } from './traditional.mjs';

export const UI_CODES = Object.keys(LANGS).filter((c) => c !== 'en');
const SCRIPT = { ar: /[؀-ۿ]/, ja: /[぀-ヿ一-鿿]/, zh: /[一-鿿]/, ko: /[가-힣]/, ru: /[Ѐ-ӿ]/, hi: /[ऀ-ॿ]/, th: /[฀-๿]/ };
// Names that stay as they are.
const SAME = new Set(['Sparky', '+{xp} XP', '{done} of {total}']);
const KEEP = ['Spark Lingo', 'Sparky', 'FSRS', 'Tatoeba', 'XP', 'Google', 'Apple'];
const TABS = ['Learn', 'Practice', 'Sparky', 'Explore', 'Profile'];
const holes = (s) => [...s.matchAll(/\{\w+\}/g)].map((m) => m[0]).sort().join();

export function checkUi(code) {
  const url = new URL(`../content/ui/${code}.json`, import.meta.url);
  if (!existsSync(url)) return [`${code}: file missing`];
  const bad = [];
  const { code: own, strings } = JSON.parse(readFileSync(url, 'utf8'));
  if (own !== code) bad.push(`code is ${own}`);
  const want = uiStrings();
  const forms = new Intl.PluralRules(code).resolvedOptions().pluralCategories;
  let same = 0;
  for (const key of Object.keys(strings)) if (!want.has(key)) bad.push(`unknown key: ${key}`);
  for (const [key, { plural }] of want) {
    const v = strings[key];
    if (v == null) { bad.push(`missing: ${key}`); continue; }
    if (plural !== (typeof v === 'object')) { bad.push(`${plural ? 'needs plural forms' : 'must be text'}: ${key}`); continue; }
    if (plural) for (const f of forms) if (!v[f]) bad.push(`missing form "${f}": ${key}`);
    if (plural) for (const f of Object.keys(v)) if (!forms.includes(f)) bad.push(`unused form "${f}": ${key}`);
    for (const text of plural ? Object.values(v) : [v]) {
      if (typeof text !== 'string' || !text.trim()) { bad.push(`empty: ${key}`); continue; }
      // A form that names its number in words may leave {n} out.
      if (holes(text) !== holes(key) && !(plural && holes(text) === holes(key.replaceAll('{n}', '')))) bad.push(`placeholders differ: ${key} => ${text}`);
      if (text !== text.trim() || /\s{2,}/.test(text)) bad.push(`spacing: ${key} => "${text}"`);
      if (text !== text.normalize('NFC')) bad.push(`not NFC: ${key}`);
      if (/<\/?[a-z]|&[a-z]+;/i.test(text)) bad.push(`markup: ${key}`);
      for (const k of KEEP) if (new RegExp(`\\b${k}\\b`).test(key) && !text.includes(k)) bad.push(`lost "${k}": ${key} => ${text}`);
      const words = text.replace(/\{\w+\}/g, '');
      if (SCRIPT[code] && !SAME.has(key) && /\p{L}/u.test(words) && !SCRIPT[code].test(words)) bad.push(`script: ${key} => ${text}`);
      if (code === 'zh' && [...words].some((c) => TRADITIONAL.includes(c))) bad.push(`Traditional character: ${text}`);
      if (TABS.includes(key) && [...text].length > 13) bad.push(`tab label too long: ${text}`);
      if ([...text].length > Math.max(24, [...key].length * 2.2)) bad.push(`very long: ${key} => ${text}`);
      if (text === key && !SAME.has(key)) same += 1;
    }
  }
  if (same > 12) bad.push(`${same} texts are the same as English`);
  return bad;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) {
  const codes = process.argv.slice(2).length ? process.argv.slice(2) : UI_CODES;
  let n = 0;
  for (const c of codes) { const b = checkUi(c); n += b.length; console.log(`${c}: ${b.length ? b.length + ' problems' : 'ok'}`); b.forEach((x) => console.log('  ', x)); }
  process.exitCode = n ? 1 : 0;
}
