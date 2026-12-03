// Flags, 3D tab icons, the "Reduce motion" switch and the celebration tier.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, existsSync } from 'node:fs';
import { FLAG_FILE, FLAG_BADGE } from '../app/ui.js';
import { DUR, POP, TAB_MOTION, WAVE_STRIPS, waveFrames } from '../app/motion.js';
import { defaultState, validate } from '../app/store.js';

const read = (p) => readFileSync(new URL(`../${p}`, import.meta.url), 'utf8');
const css = read('app/styles.css');
const sw = read('sw.js');
const catalog = JSON.parse(read('content/catalog.json'));
const otherApp = ['main.js', 'ui.js', 'sparky.js', 'stairs.js', 'words-view.js', 'letters-view.js', 'exercises.js', 'activities.js'].map((f) => read(`app/${f}`)).join('\n');

test('every language has self-hosted flag artwork or a script badge', () => {
  for (const l of catalog.languages) {
    assert.ok(FLAG_FILE[l.code] || FLAG_BADGE[l.code], l.code);
    assert.ok(!(FLAG_FILE[l.code] && FLAG_BADGE[l.code]), `${l.code} has both`);
  }
  assert.equal(FLAG_BADGE.ar, 'عربي', 'Arabic is shown by its script, not one country');
});

test('flag files exist, are cached for offline use and load nothing from elsewhere', () => {
  for (const f of Object.values(FLAG_FILE)) {
    const path = `app/flags/${f}.svg`;
    assert.ok(existsSync(new URL(`../${path}`, import.meta.url)), path);
    assert.ok(sw.includes(`'${path}'`), `${path} in sw.js`);
    const svg = read(path);
    assert.doesNotMatch(svg, /<image|<script|href="(?!#)|url\((?!#)/i, path);
    assert.ok(svg.length < 12_000, `${path} stays small (${svg.length} bytes)`);
  }
  assert.ok(existsSync(new URL('../app/flags/LICENSE.txt', import.meta.url)), 'licence shipped');
});

test('the wave and the pop start and end at rest', () => {
  for (let i = 0; i < WAVE_STRIPS; i++) {
    const f = waveFrames(i);
    assert.equal(f[0].transform, f.at(-1).transform);
    assert.ok(f.every((k, j) => j === 0 || k.offset >= f[j - 1].offset), 'offsets in order');
  }
  assert.match(css, new RegExp(`background-size: ${WAVE_STRIPS * 100}% 100%`), 'CSS strip width matches WAVE_STRIPS');
  assert.equal(POP.at(-1).transform, 'scale(1)');
  for (const [name, frames] of Object.entries(TAB_MOTION)) {
    const end = frames.at(-1);
    assert.ok(!end.opacity || end.opacity === 1, name);
  }
});

test('the expressive tier is short and used only by the motion helpers', () => {
  assert.ok(DUR.celebrate <= 1000, 'celebrations stay under a second');
  assert.doesNotMatch(otherApp, /DUR\.celebrate/, 'other files go through celebrate(), jump() or wave()');
});

test('the in-app "Reduce motion" switch mirrors every reduced-motion rule', () => {
  const block = css.slice(css.indexOf('@media (prefers-reduced-motion: reduce) {\n  .btn'));
  const rules = block.slice(0, block.indexOf('\n}\n')).split('\n').slice(1).filter((l) => l.includes('{'));
  assert.ok(rules.length >= 5, `found the reduced-motion rules (${rules.length})`);
  for (const r of rules) {
    for (const sel of r.trim().split('{')[0].split(',').map((x) => x.trim())) {
      assert.ok(css.includes(`:root[data-motion='calm'] ${sel}`), sel);
    }
  }
});

test('old saves and backups load with motion on, unchanged otherwise', () => {
  const old = defaultState();
  delete old.settings.motion;
  old.settings.goal = 20;
  old.activity = { '2026-11-30': 40 };
  const back = validate(JSON.parse(JSON.stringify(old)));
  assert.equal(back.settings.motion, 'full');
  assert.equal(back.settings.goal, 20);
  assert.deepEqual(back.activity, { '2026-11-30': 40 });
});
