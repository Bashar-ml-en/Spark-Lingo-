// Every piece of the app's own text, read from the source: the keys that
// content/ui/<code>.json must translate. Used by tests and translators.
//   node scripts/ui_strings.mjs   prints them as JSON

import { readFileSync, readdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { THEMES, REST_THEME } from './build_content.mjs';
import { GROUPS } from './word_lists.mjs';

const APP = new URL('../app/', import.meta.url);
const STR = String.raw`('(?:[^'\\\n]|\\.)*'|"(?:[^"\\\n]|\\.)*")`;
const value = (lit) => Function(`return ${lit}`)(); // a string literal from our own source

/** Map of English text -> { plural: boolean, files: [] } */
export function uiStrings() {
  const out = new Map();
  const add = (s, f, plural = false) => {
    const e = out.get(s) ?? { plural, files: [] };
    if (!e.files.includes(f)) e.files.push(f);
    out.set(s, e);
  };
  for (const f of readdirSync(APP).filter((x) => x.endsWith('.js') && x !== 'i18n.js')) {
    const src = readFileSync(new URL(f, APP), 'utf8');
    for (const m of src.matchAll(new RegExp(String.raw`\b(?:tr|trx|N)\(${STR}`, 'g'))) add(value(m[1]), f);
    for (const m of src.matchAll(new RegExp(String.raw`\btrn\([^,]+, ${STR}, ${STR}`, 'g'))) add(value(m[2]), f, true);
  }
  for (const t of [...THEMES, REST_THEME, ...GROUPS]) add(t.title, 'content');
  return out;
}

if (process.argv[1] === fileURLToPath(import.meta.url)) console.log(JSON.stringify(Object.fromEntries(uiStrings()), null, 1));
