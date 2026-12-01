#!/usr/bin/env node
// Vocabulary: content/words/<code>.json, from scripts/word_lists.mjs. Meanings
// and example sentences depend on the learner's language, so the app adds them
// (composeWords in app/words.js). Usage: node scripts/build_words.mjs

import { writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { LANGS } from './build_content.mjs';
import { GROUPS, WORDS } from './word_lists.mjs';

const OUT = path.join(path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..'), 'content/words');

export function build(code) {
  return {
    code,
    groups: GROUPS.map((g, gi) => ({
      id: g.id,
      title: g.title,
      items: g.en.split(' ').map((id, i) => {
        const [t, r] = WORDS[code][gi][i].split('/');
        return { id, t, ...(r ? { r } : {}) };
      }),
    })),
  };
}

function main() {
  mkdirSync(OUT, { recursive: true });
  for (const code of Object.keys(LANGS)) {
    const d = build(code);
    writeFileSync(path.join(OUT, `${code}.json`), JSON.stringify(d));
    console.log(code.padEnd(3), d.groups.reduce((n, g) => n + g.items.length, 0), 'words');
  }
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
