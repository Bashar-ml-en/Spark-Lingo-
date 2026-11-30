#!/usr/bin/env node
// Vocabulary: content/words/<code>.json, from scripts/word_lists.mjs, with
// real example sentences found in the course. Usage: node scripts/build_words.mjs

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { LANGS, tokenize } from './build_content.mjs';
import { GROUPS, WORDS } from './word_lists.mjs';
import { bareWord } from '../app/words.js';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const OUT = path.join(ROOT, 'content/words');

export function build(code) {
  const course = JSON.parse(readFileSync(path.join(ROOT, `content/${code}.json`)));
  const cards = course.units.flatMap((u) => u.lessons.flatMap((l) => l.cards)).map((c) => ({ ...c, toks: tokenize(c.t.toLocaleLowerCase(code), code) }));
  const groups = GROUPS.map((g, gi) => ({
    id: g.id,
    title: g.title,
    items: g.en.split(' ').map((en, i) => {
      const [t, r] = WORDS[code][gi][i].split('/');
      const key = bareWord(t, code);
      const parts = tokenize(key, code);
      // The word must appear whole, so "sea" is never found inside "season".
      const hit = (c) => c.toks.some((_, k) => parts.every((p, n) => c.toks[k + n] === p));
      const ex = cards.filter((c) => parts.length && hit(c)).sort((a, b) => a.toks.length - b.toks.length).slice(0, 3).map(({ t: x, g: y }) => ({ t: x, g: y }));
      return { id: en, t, ...(r ? { r } : {}), g: code === 'en' ? WORDS.ms[gi][i] : en, ...(ex.length ? { ex } : {}) };
    }),
  }));
  return { code, groups };
}

function main() {
  mkdirSync(OUT, { recursive: true });
  for (const code of Object.keys(LANGS)) {
    const d = build(code);
    writeFileSync(path.join(OUT, `${code}.json`), JSON.stringify(d));
    const items = d.groups.flatMap((g) => g.items);
    console.log(code.padEnd(3), `${items.length} words, ${items.filter((i) => i.ex).length} with example sentences`);
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
