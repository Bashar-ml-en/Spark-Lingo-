// Honesty gate: fails the build if anything we ship shows a fabricated metric,
// names a feature that does not exist, or loads third-party resources.
// Background: earlier builds displayed fake scores ("96% Intonation",
// "94% Mastery", a constant pronunciation match) and an "AI" that was canned
// text. See docs/FAKES_REMOVED.md.

import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync, readdirSync, statSync, existsSync } from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');

/** Every file that is served to users (web, PWA and Android bundle sources). */
const SHIPPED = ['index.html', 'sw.js', 'app', 'content/insights.json', 'content/catalog.json', 'legal', 'web', 'mobile/android/app/src/main/res/values'];
const TEXT = /\.(html|js|json|css|xml|webmanifest)$/;

function walk(rel) {
  const abs = path.join(ROOT, rel);
  if (!existsSync(abs)) return [];
  if (statSync(abs).isFile()) return [rel];
  return readdirSync(abs).flatMap((n) => walk(path.join(rel, n)));
}
const files = SHIPPED.flatMap(walk).filter((f) => TEXT.test(f));
const read = (f) => readFileSync(path.join(ROOT, f), 'utf8');

// True statements that happen to contain a percentage.
const ALLOWED_PERCENT_CONTEXT = [/90% chance you still remember/];

const SCORE_WORDS = /(mastery|match|natural|accuracy|intonation|fluency|score|retention|retrievab|stability|confidence|pronunciation|native|acoustic|quota|remaining|proficien)/i;

test('the shipped surface is not empty (guards against a broken file list)', () => {
  assert.ok(files.includes('index.html'));
  assert.ok(files.some((f) => f.startsWith('app/')));
  assert.ok(files.some((f) => f.startsWith('legal/')));
});

test('no hardcoded percentages presented as scores or measurements', () => {
  const problems = [];
  for (const f of files) {
    if (f.endsWith('.css')) continue; // colour-mix percentages are not claims
    const src = read(f);
    for (const m of src.matchAll(/\b\d{1,3}(?:\.\d+)?\s?%/g)) {
      const around = src.slice(Math.max(0, m.index - 60), m.index + 60);
      if (ALLOWED_PERCENT_CONTEXT.some((re) => re.test(around))) continue;
      if (SCORE_WORDS.test(around)) problems.push(`${f}: …${around.replace(/\s+/g, ' ')}…`);
    }
  }
  assert.deepEqual(problems, []);
});

// Sparky is a real AI feature only because shipped code calls the server's
// `converse` action. Its name and AI wording may appear only in these files.
const SPARKY_FILES = new Set(['app/sparky.js', 'app/sparky-api.js', 'app/main.js', 'app/auth.js', 'app/config.js', 'app/session.js', 'app/store.js', 'app/styles.css', 'sw.js', 'legal/ai-notice.html', 'legal/privacy.html', 'legal/terms.html', 'legal/voice-notice.html', 'legal/data-export.html', 'legal/account-deletion.html', 'legal/credits.html']);

test('Sparky is real where it is named: the client calls the converse action', () => {
  assert.match(read('app/sparky-api.js'), /fn\('converse'\)/, 'Sparky must call the server converse action');
  assert.match(read('app/sparky.js'), /api\.converse\(/);
});

test('Sparky discloses that it is an AI and labels pronunciation scores', () => {
  const src = read('app/sparky.js');
  assert.match(src, /Sparky is an AI, not a person/);
  assert.match(src, /Estimated by Azure Speech, not an exam score/);
  assert.match(src, /intro\(/, 'the disclosure is shown on every Sparky screen');
});

test('no references to features that do not exist', () => {
  const banned = [
    [/\bGemini\b/],
    [/acoustic|formant|articulation lab/i],
    [/analy[sz]ed\s*\(/i],
    [/\bmock\b/i],
    [/live engine/i],
    [/Crashlytics|Firebase|restore purchases/i],
    [/exam drills?|writing academy|band score/i],
    // Not shipped yet: purchases. Name them only once a real checkout exists.
    [/RevenueCat|subscribe now|upgrade to (plus|premium)/i],
    // AI wording is allowed only where Sparky actually lives.
    [/sparky/i, SPARKY_FILES],
    [/\bAI\s+(tutor|tutoring|coach|response|engine|powered|chat)/i, SPARKY_FILES],
  ];
  const problems = [];
  for (const f of files) {
    const src = read(f);
    for (const [re, allowed] of banned) if (re.test(src) && !allowed?.has(f)) problems.push(`${f}: ${re}`);
  }
  assert.deepEqual(problems, []);
});

test('no invented default stats in the app code', () => {
  const problems = [];
  for (const f of files.filter((f) => f.startsWith('app/') && f.endsWith('.js'))) {
    const src = read(f);
    // Assignments and default parameters only; object keys like goal options ({ xp: 50 }) are fine.
    for (const re of [/streak\w*\s*=\s*[1-9]\d*/i, /\bxp\w*\s*=\s*[1-9]\d{2,}/i, /localStorage\.setItem\([^)]*xp/i]) {
      if (re.test(src)) problems.push(`${f}: ${re}`);
    }
  }
  assert.deepEqual(problems, []);
});

test('no third-party resources are loaded (fonts, CDNs, trackers)', () => {
  const problems = [];
  const thirdParty = /(fonts\.googleapis|fonts\.gstatic|cdn\.tailwindcss|googletagmanager|google-analytics|cdn\.jsdelivr|unpkg\.com)/;
  for (const f of files) if (thirdParty.test(read(f))) problems.push(f);
  assert.deepEqual(problems, []);
});

test('speech practice uses one transcript, never merged alternatives', () => {
  const src = read('app/speech.js');
  assert.match(src, /maxAlternatives = 1/);
  assert.doesNotMatch(src, /results\[0\]\]\.map/);
});

test('privacy claims match what the code and database do', () => {
  const legal = files.filter((f) => f.startsWith('legal/')).map(read).join('\n');
  // Nothing in the repo schedules a purge, so no retention period may be promised for usage counters.
  assert.doesNotMatch(legal, /90 days/);
  assert.doesNotMatch(legal, /short-lived/);
  assert.doesNotMatch(legal, /most recent conversation/);
  // Azure assesses pronunciation; transcription is a separate provider.
  assert.doesNotMatch(read('app/sparky.js') + legal, /Azure Speech (\(transcription|to transcribe)/);
});

test('Android can ask for the microphone and does not back up app data to the cloud', () => {
  const manifest = read('mobile/android/app/src/main/AndroidManifest.xml');
  assert.match(manifest, /android\.permission\.RECORD_AUDIO/);
  assert.match(manifest, /android\.permission\.MODIFY_AUDIO_SETTINGS/);
  assert.match(manifest, /android:allowBackup="false"/);
});

test('the browser may read Retry-After, which the limit messages rely on', () => {
  assert.match(read('supabase/functions/sparky-ai/index.ts'), /"Access-Control-Expose-Headers": "Retry-After"/);
});
