#!/usr/bin/env node
// Download the Tatoeba exports used by scripts/build_pairs.mjs and record what
// was downloaded. Raw files stay outside the repository.
// Usage: node scripts/fetch_tatoeba.mjs <folder>

import { execFile } from 'node:child_process';
import { createHash } from 'node:crypto';
import { existsSync, mkdirSync, readFileSync, renameSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';
import { promisify } from 'node:util';

const run = promisify(execFile);

export const BASE = 'https://downloads.tatoeba.org/exports/per_language';
// Tatoeba uses ISO 639-3 codes.
export const ISO = { es: 'spa', fr: 'fra', de: 'deu', it: 'ita', pt: 'por', ar: 'ara', ja: 'jpn', zh: 'cmn', ko: 'kor', ru: 'rus', hi: 'hin', th: 'tha', ms: 'zsm', tl: 'tgl', en: 'eng' };
const CODES = Object.keys(ISO);

export const sentenceFile = (c) => `${ISO[c]}_sentences.tsv.bz2`;
export const linkFile = (a, b) => `${ISO[a]}-${ISO[b]}_links.tsv.bz2`;
/** Every unordered pair once; English always second. */
export const PAIRS = CODES.flatMap((a, i) => CODES.slice(i + 1).map((b) => [a, b]));

async function main() {
  const dir = process.argv[2];
  if (!dir) throw new Error('Give a download folder outside the repository.');
  mkdirSync(dir, { recursive: true });
  const files = [...CODES.map((c) => [`${ISO[c]}/${sentenceFile(c)}`, sentenceFile(c)]), ...PAIRS.map(([a, b]) => [`${ISO[a]}/${linkFile(a, b)}`, linkFile(a, b)])];
  const record = [];
  const missing = [];
  const work = [...files];
  await Promise.all(Array.from({ length: 4 }, async () => {
    for (let job = work.shift(); job; job = work.shift()) {
      const [url, name] = job;
      const out = path.join(dir, name);
      if (!existsSync(out)) {
        // The server is slow and drops connections: curl resumes where it stopped.
        const part = `${out}.part`;
        const head = await fetch(`${BASE}/${url}`, { method: 'HEAD' });
        if (head.status === 404) { missing.push(name); continue; }
        if (!head.ok) throw new Error(`${url}: ${head.status}`);
        for (let tries = 0; ; tries++) {
          const ok = await run('curl', ['-fsS', '-C', '-', '--speed-limit', '1000', '--speed-time', '40', '-o', part, `${BASE}/${url}`]).then(() => true, () => false);
          if (ok) break;
          if (tries > 40) throw new Error(`${url}: too many dropped connections`);
        }
        await run('bunzip2', ['-t', part]); // a damaged file must never reach the courses
        renameSync(part, out);
      }
      const bytes = readFileSync(out);
      record.push({ file: name, bytes: bytes.length, sha256: createHash('sha256').update(bytes).digest('hex') });
    }
  }));
  record.sort((a, b) => a.file.localeCompare(b.file));
  writeFileSync(path.join(dir, 'SOURCES.json'), JSON.stringify({ source: BASE, license: 'CC BY 2.0 FR', downloaded: new Date().toISOString().slice(0, 10), missing: missing.sort(), files: record }, null, 1) + '\n');
  console.log(record.length, 'files', (record.reduce((n, r) => n + r.bytes, 0) / 1e6).toFixed(1), 'MB; missing:', missing.join(', ') || 'none');
}

if (process.argv[1] === fileURLToPath(import.meta.url)) await main();
