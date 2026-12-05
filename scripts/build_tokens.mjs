// Word tokens for the languages written without spaces (ja, zh, th), for the
// Flutter app, which has no Intl.Segmenter. Writes assets/tokens/<code>.json:
// every text the engine cuts into words, with the words Intl.Segmenter finds.
//
//   node scripts/build_tokens.mjs
//
// The texts: course sentences (content/<code>.json and content/pairs/*-<code>.json),
// the same sentences in lower case (words.js looks for words in those), and the
// word-list entries (content/words/<code>.json). Sentences are never changed.
//
// Intl.Segmenter's cut comes from Node's ICU data, so another Node version can
// cut a few words differently; the file records which one was used. Run it again
// whenever the content changes; test/engine/tokens_test.dart fails until you do.

import { readFileSync, readdirSync, writeFileSync, mkdirSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import { dirname, join } from 'node:path';

import { tokenize, UNSPACED } from '../app/text.js';
import { bareWord } from '../app/words.js';

const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const catalog = JSON.parse(readFileSync(join(root, 'content/catalog.json'), 'utf8'));
const read = (path) => JSON.parse(readFileSync(join(root, path), 'utf8'));

const sentencesOf = (file) => (file.units ?? []).flatMap((u) => (u.lessons ?? []).flatMap((l) => (l.cards ?? []).map((c) => c.t).filter(Boolean)));

mkdirSync(join(root, 'assets/tokens'), { recursive: true });
for (const code of [...UNSPACED].sort()) {
  const { locale } = catalog.languages.find((l) => l.code === code);
  const texts = new Set();
  const own = read(`content/${code}.json`);
  for (const t of sentencesOf(own)) texts.add(t);
  for (const f of readdirSync(join(root, 'content/pairs')).filter((f) => f.endsWith(`-${code}.json`))) {
    for (const t of sentencesOf(read(`content/pairs/${f}`))) texts.add(t);
  }
  for (const t of [...texts]) texts.add(t.toLocaleLowerCase(code));
  for (const g of read(`content/words/${code}.json`).groups) for (const i of g.items) texts.add(bareWord(i.t, code));

  const tokens = {};
  for (const t of [...texts].sort()) tokens[t] = tokenize(t, locale, code);
  const out = { code, segmenter: `Intl.Segmenter, Node ${process.version}, ICU ${process.versions.icu}`, tokens };
  writeFileSync(join(root, `assets/tokens/${code}.json`), JSON.stringify(out) + '\n');
  console.log(`${code}: ${Object.keys(tokens).length} texts, ${JSON.stringify(out).length} bytes`);
}
