#!/usr/bin/env node
// Mirrors Flutter's web fallback fonts into a built app, so learners' browsers
// only ever ask our own site for fonts (web/flutter_bootstrap.js points there).
// The build machine downloads each file once into a cache; fonts never go into git.
//
//   node scripts/fetch_fallback_fonts.mjs <build dir> [--flutter-root DIR] [--cache DIR]
import { createHash } from 'node:crypto';
import { cpSync, existsSync, mkdirSync, readFileSync, statSync, writeFileSync } from 'node:fs';
import { homedir } from 'node:os';
import { dirname, join, resolve } from 'node:path';
import { execFileSync } from 'node:child_process';
import { FONT_SOURCE, fallbackFontPaths } from './fallback_fonts.mjs';

const args = process.argv.slice(2);
const opt = (name, fallback) => {
  const i = args.indexOf(name);
  return i >= 0 ? args.splice(i, 2)[1] : fallback;
};
const flutterRoot = resolve(opt('--flutter-root', dirname(dirname(execFileSync('which', ['flutter']).toString().trim()))));
const flutterVersion = JSON.parse(readFileSync(join(flutterRoot, 'bin/cache/flutter.version.json'), 'utf8')).frameworkVersion;
const cache = resolve(opt('--cache', join(homedir(), '.cache/spark-lingo/fallback-fonts', flutterVersion)));
const build = args[0] && resolve(args[0]);
if (!build || !existsSync(join(build, 'flutter_bootstrap.js'))) {
  console.error('usage: node scripts/fetch_fallback_fonts.mjs <flutter web build dir>');
  process.exit(2);
}

// The fonts are all under the SIL Open Font License 1.1; their licence files come from google/fonts.
const LICENCES = {
  'Noto fonts': 'https://raw.githubusercontent.com/google/fonts/main/ofl/notosans/OFL.txt',
  'Noto Color Emoji': 'https://raw.githubusercontent.com/google/fonts/main/ofl/notocoloremoji/OFL.txt',
  Roboto: 'https://raw.githubusercontent.com/google/fonts/main/ofl/roboto/OFL.txt',
};

async function download(url, file, check) {
  if (existsSync(file) && statSync(file).size > 0) return false;
  for (let attempt = 1; ; attempt++) {
    try {
      const res = await fetch(url);
      if (!res.ok) throw new Error(`HTTP ${res.status}`);
      const bytes = Buffer.from(await res.arrayBuffer());
      check?.(bytes);
      mkdirSync(dirname(file), { recursive: true });
      writeFileSync(file, bytes);
      return true;
    } catch (e) {
      if (attempt >= 3) throw new Error(`${url}: ${e.message}`);
      await new Promise((r) => setTimeout(r, 1000 * attempt));
    }
  }
}

const isFont = (bytes) => {
  const magic = bytes.subarray(0, 4).toString('latin1');
  if (magic !== 'wOF2' && magic !== '\0\x01\0\0') throw new Error('not a font file');
};

const paths = fallbackFontPaths(flutterRoot);
let fetched = 0;
const queue = [...paths];
await Promise.all(
  Array.from({ length: 8 }, async () => {
    while (queue.length) {
      const p = queue.shift();
      if (await download(FONT_SOURCE + p, join(cache, p), isFont)) fetched++;
    }
  }),
);
const licences = [];
for (const [name, url] of Object.entries(LICENCES)) {
  const file = join(cache, 'licences', `${name.replaceAll(' ', '_')}.OFL.txt`);
  await download(url, file);
  licences.push([name, file]);
}

const out = join(build, 'fonts/fallback');
let bytes = 0;
for (const p of paths) {
  cpSync(join(cache, p), join(out, p));
  bytes += statSync(join(out, p)).size;
}
const notice = [
  '# Fallback fonts',
  '',
  `Flutter ${flutterVersion} draws text it has no font for with these files, served from this site.`,
  'They are Roboto, Noto and Noto Color Emoji from Google Fonts, under the SIL Open Font License 1.1:',
  '',
  ...licences.map(([name, file]) => `## ${name}\n\n${readFileSync(file, 'utf8').trim()}\n`),
].join('\n');
writeFileSync(join(out, 'LICENSES.md'), notice);
const list = createHash('sha256').update(paths.join('\n')).digest('hex').slice(0, 12);
console.log(
  `fallback fonts: ${paths.length} files, ${(bytes / 1e6).toFixed(1)} MB in ${out} ` +
    `(${fetched} downloaded, list ${list}, cache ${cache})`,
);
