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
    assert.ok(contrast(accentFor(code), '#F4EFE4') >= 4.5, `${code} on the envelope paper`);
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
      // Text sits on every paper; right and wrong only on the ground and the sheets.
      for (const bg of fg.startsWith('ink') ? ['bg', 'bg-2', 'surface', 'surface-2'] : ['bg', 'surface']) {
        assert.ok(contrast(t[fg], t[bg]) >= 4.5, `${fg} on ${bg}: ${contrast(t[fg], t[bg]).toFixed(2)}`);
      }
    }
  }
});

test('motion discipline: no transition: all, no infinite loops on UI', () => {
  assert.doesNotMatch(css, /transition:\s*all/);
  const infinite = [...css.matchAll(/animation:[^;]*infinite/g)].map((m) => m[0]);
  // Allowed loops: the loading skeleton, and Sparky's breathing/thinking, which
  // only run while that state is real (idle on screen / request pending).
  assert.deepEqual(infinite.filter((a) => !/shimmer|sparky-breathe|sparky-think/.test(a)), [], 'unexpected looping animation');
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

// ---------- Rules added by the 2026-11-30 design review ----------
// (docs/DESIGN_REVIEW_2026-11-30.md: Impeccable, frontend-design, Emil Kowalski)

const appJs = ['main.js', 'sparky.js', 'ui.js', 'motion.js']
  .map((f) => readFileSync(new URL(`../app/${f}`, import.meta.url), 'utf8')).join('\n');

test('no kicker or eyebrow labels above headings (Impeccable ban)', () => {
  assert.doesNotMatch(css, /\.eyebrow\b/);
  // The exercise type lives in the session header (an empty span.kind filled
  // by setKind); a span.kind/eyebrow rendered with text inside a stage is a kicker.
  assert.doesNotMatch(appJs, /h\('span\.(eyebrow|kind)',/);
});

test('radius and gap values come from the token scales', () => {
  const radii = [...css.matchAll(/border-radius:\s*([^;}]+)/g)].map((m) => m[1].trim());
  assert.deepEqual(radii.filter((r) => !/^(?:var\(--r[\w-]*\)\s*|50%\s*|0\s*|inherit\s*)+$/.test(r)), [], 'literal border-radius');
  const gaps = [...css.matchAll(/\bgap:\s*([^;}]+)/g)].map((m) => m[1].trim());
  assert.deepEqual(gaps.filter((g) => !/^(?:var\(--space-\d\)\s*|0\s*)+$/.test(g)), [], 'literal gap');
});

test('UI motion stays at or under 300 ms and never eases in', () => {
  // CSS: every ms duration on a transition or animation (tokens included).
  const cssMs = [...css.matchAll(/(?:transition|animation)[^;]*?(\d+)ms/g)].map((m) => Number(m[1]));
  const tokens = [...css.matchAll(/--d-[\w-]+:\s*(\d+)ms/g)].map((m) => Number(m[1]));
  assert.deepEqual([...cssMs, ...tokens].filter((ms) => ms > 300), []);
  // WAAPI calls in the app scripts.
  const jsMs = [...appJs.matchAll(/duration:\s*(\d+)/g)].map((m) => Number(m[1]));
  assert.deepEqual(jsMs.filter((ms) => ms > 300), []);
  // ease-in is never right for UI (ease-in-out is fine).
  assert.doesNotMatch(css + appJs, /ease-in(?!-out)\b/);
  // Second-long loops are only allowed for the named exceptions above.
  const longLoops = [...css.matchAll(/animation:\s*([\w-]+)\s+[\d.]+s/g)].map((m) => m[1]);
  assert.deepEqual(longLoops.filter((n) => !/^(shimmer|sparky-breathe|sparky-think)$/.test(n)), []);
});

test('the one long animation is the script-writing moment', async () => {
  const { DUR } = await import('../app/motion.js');
  assert.ok(DUR.moment <= 800, 'writing moment stays under 0.8 s');
  // Only writeScript may use it.
  const uses = [...appJs.matchAll(/DUR\.moment/g)].length;
  assert.equal(uses, 1);
});

test('the completion screen does not overstate what was learned', () => {
  assert.doesNotMatch(appJs, /You learned \$\{/);
});

test('Airmail paper keeps every text colour at AA in light and dark', () => {
  const vars = (scope) => Object.fromEntries([...scope.matchAll(/--([\w-]+):\s*(#[0-9a-fA-F]{6})/g)].map((m) => [m[1], m[2]]));
  const light = vars(css.slice(css.indexOf(':root {'), css.indexOf('}', css.indexOf(':root {'))));
  const darkStart = css.indexOf(":root[data-theme='dark']");
  const dark = vars(css.slice(darkStart, css.indexOf('}', darkStart)));
  for (const [name, t] of [['light', light], ['dark', dark]]) {
    for (const fg of ['letter-ink', 'letter-ink-2', 'letter-ink-3']) {
      for (const bg of ['envelope', 'envelope-deep', 'letter']) {
        assert.ok(contrast(t[fg], t[bg]) >= 4.5, `${name} ${fg} on ${bg}: ${contrast(t[fg], t[bg]).toFixed(2)}`);
      }
    }
    for (const fg of ['good', 'bad']) for (const bg of ['envelope', 'letter']) {
      assert.ok(contrast(t[fg], t[bg]) >= 4.5, `${name} ${fg} on ${bg}: ${contrast(t[fg], t[bg]).toFixed(2)}`);
    }
  }
  // Every course accent still reads on the paper it sits on.
  for (const code of Object.keys(ACCENTS)) {
    assert.ok(contrast(accentFor(code), light.envelope) >= 4.5, `${code} on envelope`);
    assert.ok(contrast(accentFor(code, true), dark.envelope) >= 4.5, `${code} dark on envelope`);
  }
});

test('the session uses Airmail paper and drops card shadows', () => {
  const block = css.slice(css.indexOf('/* ---------- Airmail: the session layer'), css.indexOf('/* ---------- Explore'));
  assert.match(block, /\.session \{[^}]*--surface: var\(--letter\)/);
  assert.doesNotMatch(block, /var\(--shadow-/);
  // A wrong answer continues with the neutral button, not the course colour.
  assert.match(appJs, /button\.btn\.big\.block\.\$\{good \? 'primary' : 'ink'\}/);
});
