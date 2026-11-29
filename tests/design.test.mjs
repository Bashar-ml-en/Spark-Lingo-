// Design-system guardrails: accessible colour, motion discipline and the
// "no stock defaults" rules adopted from the frontend-design, Emil Kowalski and
// taste skills (see the redesign plan).

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { ACCENTS, contrast, accentFor, SURFACE_LIGHT, SURFACE_DARK, SCRIPT_NAME } from '../app/theme.js';
import { reduceKeyframes, flipDelta } from '../app/motion.js';
import { LANGS } from '../scripts/build_content.mjs';

const css = readFileSync(new URL('../app/styles.css', import.meta.url), 'utf8');

test('every course has an accent and a native-script name', () => {
  for (const code of Object.keys(LANGS)) {
    assert.ok(ACCENTS[code], `accent for ${code}`);
    assert.ok(SCRIPT_NAME[code], `script name for ${code}`);
  }
});

test('accents reach WCAG AA (4.5:1) in light and dark themes', () => {
  for (const code of Object.keys(ACCENTS)) {
    assert.ok(contrast(accentFor(code), SURFACE_LIGHT) >= 4.5, `${code} light`);
    assert.ok(contrast(accentFor(code), '#F3F5F8') >= 4.5, `${code} on paper`);
    assert.ok(contrast(accentFor(code, true), SURFACE_DARK) >= 4.5, `${code} dark`);
  }
});

test('core text colours reach AA on their surfaces', () => {
  const vars = (scope) => Object.fromEntries([...scope.matchAll(/--([\w-]+):\s*(#[0-9a-fA-F]{6})/g)].map((m) => [m[1], m[2]]));
  const light = vars(css.slice(css.indexOf(':root {'), css.indexOf('}', css.indexOf(':root {'))));
  const darkStart = css.indexOf(":root[data-theme='dark']");
  const dark = vars(css.slice(darkStart, css.indexOf('}', darkStart)));
  for (const t of [light, dark]) {
    for (const fg of ['ink', 'ink-2', 'ink-3', 'good', 'bad']) {
      for (const bg of ['bg', 'surface']) {
        assert.ok(contrast(t[fg], t[bg]) >= 4.5, `${fg} on ${bg}: ${contrast(t[fg], t[bg]).toFixed(2)}`);
      }
    }
  }
});

test('motion discipline: no transition: all, no infinite loops on UI', () => {
  assert.doesNotMatch(css, /transition:\s*all/);
  const infinite = [...css.matchAll(/animation:[^;]*infinite/g)].map((m) => m[0]);
  assert.deepEqual(infinite.filter((a) => !/shimmer/.test(a)), [], 'only the loading skeleton may loop');
});

test('no stock defaults: no tracked all-caps labels', () => {
  assert.doesNotMatch(css, /text-transform:\s*uppercase/);
});

test('hover styles only apply on devices that hover', () => {
  // Strip the hover media blocks, then no :hover may remain.
  const stripped = css.replace(/@media \(hover: hover\) and \(pointer: fine\) \{[\s\S]*?\n\}/g, '');
  assert.doesNotMatch(stripped, /:hover/);
});

test('text is at least 13px (0.8125rem)', () => {
  const sizes = [...css.matchAll(/font-size:\s*([\d.]+)rem/g)].map((m) => Number(m[1]));
  assert.ok(sizes.length > 0);
  assert.deepEqual(sizes.filter((s) => s < 0.8125), []);
});

test('reduced motion keeps fades and drops movement', () => {
  const frames = reduceKeyframes([{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'none' }]);
  assert.deepEqual(frames, [{ opacity: 0 }, { opacity: 1 }]);
  assert.equal(reduceKeyframes([{ transform: 'scale(0.97)' }, { transform: 'scale(1)' }]), null);
});

test('FLIP delta is the inverse of the move', () => {
  assert.deepEqual(flipDelta({ left: 10, top: 200 }, { left: 40, top: 80 }), { dx: -30, dy: 120 });
});
