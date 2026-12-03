#!/usr/bin/env node
// The daily phrase on Explore: content/daily.json. Built only from the course
// files already in content/, so every translation is one a Tatoeba volunteer
// linked directly to the same sentence. Nothing is machine-translated.
// A phrase is kept when one sentence has direct translations in at least
// MIN_LANGS languages (itself included).
// Usage: node scripts/build_daily.mjs

import { readFileSync, readdirSync, writeFileSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import path from 'node:path';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
export const MIN_LANGS = 10;

const words = (s) => s.trim().split(/\s+/).length;

/** Sentences linked directly to many languages, from course files ({ code, native, units }). */
export function phrases(courses, min = MIN_LANGS) {
  const links = new Map(); // "lang\ttext" -> Map(lang -> Set(text))
  const add = (a, at, b, bt) => {
    const k = `${a}\t${at}`;
    if (!links.has(k)) links.set(k, new Map());
    const m = links.get(k);
    if (!m.has(b)) m.set(b, new Set());
    m.get(b).add(bt);
  };
  for (const c of courses) {
    const native = c.native ?? 'en';
    for (const u of c.units) for (const l of u.lessons) for (const card of l.cards) {
      add(c.code, card.t, native, card.g);
      add(native, card.g, c.code, card.t);
    }
  }
  const out = [];
  for (const [k, m] of links) {
    const [lang, text] = k.split('\t');
    if (m.size + 1 < min || words(text) > 8) continue;
    // One translation per language: the shortest, then alphabetical, so builds repeat.
    const t = { [lang]: text };
    for (const [l, set] of m) if (l !== lang) t[l] = [...set].sort((a, b) => a.length - b.length || a.localeCompare(b))[0];
    out.push({ from: lang, t });
  }
  // English hubs first (most links); ties by text so the order is stable.
  out.sort((a, b) => Object.keys(b.t).length - Object.keys(a.t).length || a.t[a.from].localeCompare(b.t[b.from]));
  // The same English sentence must not appear twice through another hub.
  const seen = new Set();
  return out.filter((p) => {
    const key = p.t.en ?? `${p.from}:${p.t[p.from]}`;
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

function main() {
  const dir = path.join(ROOT, 'content');
  const files = [
    ...readdirSync(dir).filter((f) => /^[a-z]{2}\.json$/.test(f)).map((f) => path.join(dir, f)),
    ...readdirSync(path.join(dir, 'pairs')).map((f) => path.join(dir, 'pairs', f)),
  ];
  const courses = files.map((f) => JSON.parse(readFileSync(f, 'utf8'))).filter((c) => Array.isArray(c.units));
  const list = phrases(courses).map((p) => p.t);
  writeFileSync(path.join(dir, 'daily.json'), JSON.stringify({ source: 'Tatoeba (CC BY 2.0 FR), direct translations only', min: MIN_LANGS, phrases: list }));
  console.log(list.length, 'daily phrases');
}

if (process.argv[1] === fileURLToPath(import.meta.url)) main();
