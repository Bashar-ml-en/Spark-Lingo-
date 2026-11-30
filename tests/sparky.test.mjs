import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { indexCourse, mergeCustomCards, addCustomCard, buildSession, dueIds } from '../app/session.js';
import { knownSentences, toServerMessages, explainError, createSparkyApi, REPORT_REASONS, reportContent, MAX_HISTORY_CHARS } from '../app/sparky-api.js';
import { createAuth, isOAuthReturn } from '../app/auth.js';
import { encodeWav, resample } from '../app/recorder.js';
import { schedule, newCard } from '../app/fsrs.js';

const T0 = Date.UTC(2026, 10, 29, 9);
const course = JSON.parse(readFileSync(new URL('../content/es.json', import.meta.url)));

test('a saved correction becomes a review card due in about 10 minutes', () => {
  const p0 = { cards: {}, customCards: {}, lessonsDone: [] };
  const r = addCustomCard(p0, 'es', { t: 'Quisiera un café, por favor.', g: 'Polite way to order' }, T0);
  assert.equal(r.added, true);
  assert.ok(r.id.startsWith('sp_es_'));
  assert.equal(r.progress.cards[r.id].state, 'learning');
  assert.equal(r.progress.cards[r.id].due, T0 + 10 * 60_000);
  assert.equal(p0.cards[r.id], undefined, 'input not mutated');
  assert.equal(addCustomCard(r.progress, 'es', { t: 'Quisiera un café, por favor.' }, T0).added, false, 'no duplicates');
  assert.equal(addCustomCard(p0, 'es', { t: '   ' }, T0).added, false);
});

test('saved cards join the review queue next to course cards', () => {
  const { progress, id } = addCustomCard({ cards: {}, customCards: {}, lessonsDone: [] }, 'es', { t: 'Quisiera un café.', g: 'polite' }, T0);
  const index = mergeCustomCards(indexCourse(course), progress);
  assert.equal(index.cards.get(id).t, 'Quisiera un café.');
  const later = T0 + 11 * 60_000;
  assert.deepEqual(dueIds(progress, later), [id]);
  const s = buildSession({ course, index, progress, mode: 'review', now: later });
  assert.equal(s.items.length, 1);
  assert.equal(s.items[0].id, id);
});

test('knownSentences sends learned sentences only, newest first, capped', () => {
  const index = indexCourse(course);
  const ids = [...index.cards.keys()].slice(0, 50);
  const cards = Object.fromEntries(ids.map((id, i) => [id, { ...schedule(newCard(), 3, T0 + i), last: T0 + i }]));
  cards[ids[0]] = newCard();
  const out = knownSentences(index, { cards }, 40);
  assert.equal(out.length, 40);
  assert.equal(out[0], index.cards.get(ids[49]).t);
  assert.ok(!out.includes(index.cards.get(ids[0]).t));
});

test('server messages keep only user/assistant turns, last 20, ≤2000 chars', () => {
  const thread = [{ role: 'system', text: 'hi' }, ...Array.from({ length: 25 }, (_, i) => ({ role: i % 2 ? 'assistant' : 'user', text: 'x'.repeat(i === 24 ? 3000 : 5) }))];
  const out = toServerMessages(thread);
  assert.equal(out.length, 20);
  assert.ok(out.every((m) => m.role === 'user' || m.role === 'assistant'));
  assert.equal(out.at(-1).content.length, 2000);
});

test('error codes become honest, human messages', () => {
  assert.match(explainError({ code: 'quota_exceeded' }), /limit is reached for now\. Try again later/);
  assert.match(explainError({ code: 'quota_exceeded', retryAfter: 60 }), /in about 1 minute\./);
  assert.match(explainError({ code: 'quota_exceeded', retryAfter: 5 * 3600 }), /in about 5 hours/);
  assert.match(explainError({ code: 'quota_exceeded', action: 'transcribe', retryAfter: 600 }), /voice limit.*type instead.*10 minutes/);
  assert.doesNotMatch(explainError({ code: 'quota_exceeded', retryAfter: 600 }), /midnight|today/);
  assert.match(explainError({ code: 'consent_required' }), /permission/);
  assert.match(explainError({ code: 'network' }), /connection/);
});

function fakeFetch(routes) {
  const calls = [];
  const fn = async (url, init) => {
    calls.push({ url, init });
    const handler = routes.find(([re]) => re.test(url));
    const [status, body, headers = {}] = handler ? handler[1](url, init) : [404, {}];
    return new Response(typeof body === 'string' || body instanceof Blob ? body : JSON.stringify(body), { status, headers });
  };
  fn.calls = calls;
  return fn;
}

test('email code sign-in stores a session and refreshes it before expiry', async () => {
  const mem = new Map();
  const storage = { getItem: (k) => mem.get(k) ?? null, setItem: (k, v) => mem.set(k, v), removeItem: (k) => mem.delete(k) };
  let clock = T0;
  const fetchImpl = fakeFetch([
    [/\/auth\/v1\/otp$/, () => [200, {}]],
    [/\/auth\/v1\/verify$/, () => [200, { access_token: 'a1', refresh_token: 'r1', expires_in: 3600, user: { id: 'u1', email: 'a@b.co' } }]],
    [/grant_type=refresh_token/, () => [200, { access_token: 'a2', refresh_token: 'r2', expires_in: 3600, user: { id: 'u1', email: 'a@b.co' } }]],
    [/\/auth\/v1\/logout$/, () => [204, '']],
  ]);
  const auth = createAuth({ url: 'https://x.supabase.co/', anonKey: 'anon', storage, fetchImpl, now: () => clock });
  await auth.requestCode('a@b.co');
  await auth.verifyCode('a@b.co', '123456');
  assert.equal(auth.signedIn(), true);
  assert.equal(await auth.accessToken(), 'a1');
  clock += 3600_000;
  assert.equal(await auth.accessToken(), 'a2', 'refreshed');
  assert.ok(fetchImpl.calls.every((c) => c.init.headers.apikey === 'anon'));
  await auth.signOut();
  assert.equal(auth.signedIn(), false);
  assert.equal(mem.size, 0);
});

test('API client sends the bearer token and maps quota errors', async () => {
  const fetchImpl = fakeFetch([
    [/action=converse/, () => [429, { error: 'limit', code: 'quota_exceeded' }, { 'retry-after': '3600' }]],
    [/action=speak/, () => [200, new Blob(['mp3'], { type: 'audio/mpeg' })]],
  ]);
  const api = createSparkyApi({ url: 'https://x.supabase.co', anonKey: 'anon', getToken: async () => 'tok', fetchImpl });
  await assert.rejects(api.converse({ targetLanguage: 'es-ES', messages: [] }), (e) => e.code === 'quota_exceeded' && e.retryAfter === 3600);
  const blob = await api.speak({ targetLanguage: 'es-ES', text: 'Hola' });
  assert.equal(await blob.text(), 'mp3');
  assert.equal(fetchImpl.calls[0].init.headers.authorization, 'Bearer tok');
  const signedOut = createSparkyApi({ url: 'https://x.supabase.co', anonKey: 'anon', getToken: async () => null, fetchImpl });
  await assert.rejects(signedOut.converse({}), (e) => e.code === 'unauthorized');
});

test('recorder produces 16 kHz mono 16-bit WAV', () => {
  const tone = Float32Array.from({ length: 48000 }, (_, i) => Math.sin(i / 10) * 0.5);
  const down = resample(tone, 48000);
  assert.equal(down.length, 16000);
  const wav = new DataView(encodeWav(down));
  const tag = (o) => String.fromCharCode(...[0, 1, 2, 3].map((i) => wav.getUint8(o + i)));
  assert.equal(tag(0), 'RIFF');
  assert.equal(tag(8), 'WAVE');
  assert.equal(wav.getUint16(22, true), 1, 'mono');
  assert.equal(wav.getUint32(24, true), 16000);
  assert.equal(wav.getUint16(34, true), 16);
  assert.equal(wav.byteLength, 44 + 16000 * 2);
});

// ---------- Reporting a reply ----------
const REPORT_SQL = readFileSync(new URL('../supabase/migrations/020_sparky_reply_reports.sql', import.meta.url), 'utf8');
const REPORT_REPLY = {
  text: '¡Claro!',
  data: { correction: { said: 'yo quiero', natural: 'Quisiera', why: 'More polite.' }, new_word: { word: 'solo', gloss: 'black' }, suggestions: ['Sí.', 'No.'] },
};

test('a report holds everything Sparky wrote, without the learner\'s "You said" line', () => {
  assert.equal(reportContent(REPORT_REPLY), '¡Claro!\nCorrection: Quisiera | More polite.\nNew word: solo | black\nSuggestions: Sí. | No.');
  assert.doesNotMatch(reportContent(REPORT_REPLY), /yo quiero/);
  assert.equal(reportContent({ text: 'Hola' }), 'Hola');
  assert.equal(reportContent({ text: 'Hola', data: { correction: null, new_word: null, suggestions: [] } }), 'Hola');
  const long = reportContent({ text: '😀'.repeat(5000) });
  assert.equal(Array.from(long).length, 4000, 'capped by code point, like char_length in Postgres');
  assert.ok(long.isWellFormed?.() ?? true, 'never cuts a character in half');
});

test('reportReply calls the RPC and says "sent" only when the server confirms', async () => {
  let reply = [200, [{ status: 'recorded', retry_after_seconds: null }]];
  const fetchImpl = fakeFetch([[/\/rest\/v1\/rpc\/report_sparky_reply$/, () => reply]]);
  const api = createSparkyApi({ url: 'https://x.supabase.co', anonKey: 'anon', getToken: async () => 'tok', fetchImpl });
  const send = () => api.reportReply({ targetLanguage: 'es-ES', reason: 'offensive', content: 'Hola' });

  assert.equal(await send(), 'recorded');
  const { init } = fetchImpl.calls[0];
  assert.equal(init.headers.authorization, 'Bearer tok');
  assert.deepEqual(JSON.parse(init.body), { p_language_code: 'es-ES', p_reason: 'offensive', p_content: 'Hola' });

  reply = [200, [{ status: 'already_reported', retry_after_seconds: null }]];
  assert.equal(await send(), 'already_reported');

  reply = [200, [{ status: 'rate_limited', retry_after_seconds: 7200 }]];
  await assert.rejects(send(), (e) => e.code === 'report_limit' && /in about 2 hours/.test(explainError(e)));

  // Migration missing, SQL error, or an empty answer: a plain failure, never SQL wording.
  for (reply of [[404, { code: 'PGRST202', message: 'Could not find the function' }], [400, { code: '22023', message: 'Unsupported' }], [200, []], [200, 'not json']]) {
    await assert.rejects(send(), (e) => e.code === 'report_failed' && /could not be sent/.test(explainError(e)));
  }
  reply = [401, { code: 'PGRST301', message: 'JWT expired' }];
  await assert.rejects(send(), (e) => e.code === 'unauthorized');
});

test('offline reports fail honestly', async () => {
  const api = createSparkyApi({ url: 'https://x.supabase.co', anonKey: 'anon', getToken: async () => 'tok', fetchImpl: async () => { throw new TypeError('offline'); } });
  await assert.rejects(api.reportReply({ targetLanguage: 'es-ES', reason: 'other', content: 'Hola' }), (e) => e.code === 'network');
});

test('the picker, the database and the stub accept the same reasons', () => {
  const ids = REPORT_REASONS.map((r) => r.id);
  const list = ids.map((id) => `'${id}'`).join(', ');
  assert.equal(REPORT_SQL.split(`(${list})`).length - 1, 2, 'table check and RPC check');
  assert.ok(readFileSync(new URL('../scripts/mock_sparky.mjs', import.meta.url), 'utf8').includes(`[${list}]`));
});

test('report storage: RLS on, RPC only, deleted with the account, rate limited', () => {
  assert.match(REPORT_SQL, /alter table public\.sparky_reply_reports enable row level security/);
  assert.doesNotMatch(REPORT_SQL, /create policy/);
  assert.match(REPORT_SQL, /revoke all on table public\.sparky_reply_reports from public, anon, authenticated/);
  assert.match(REPORT_SQL, /user_id uuid not null references auth\.users\(id\) on delete cascade/);
  assert.match(REPORT_SQL, /v_user_id uuid := auth\.uid\(\)/);
  assert.match(REPORT_SQL, /is_anonymous/);
  assert.match(REPORT_SQL, /security definer\s+set search_path/);
  assert.match(REPORT_SQL, /pg_advisory_xact_lock/);
  assert.match(REPORT_SQL, /revoke all on function public\.report_sparky_reply\(text, text, text\)\s+from public, anon/);
  assert.match(REPORT_SQL, /grant execute on function public\.report_sparky_reply\(text, text, text\) to authenticated/);
  // The limit printed in the AI notice is the limit the database enforces.
  const limit = /c_daily_limit constant integer := (\d+)/.exec(REPORT_SQL)[1];
  const notice = readFileSync(new URL('../legal/ai-notice.html', import.meta.url), 'utf8');
  assert.ok(notice.includes(`up to ${limit} reports in 24 hours`));
});

test('every Sparky reply has a Report control and the legal pages describe it', () => {
  const read = (p) => readFileSync(new URL(p, import.meta.url), 'utf8');
  const src = read('../app/sparky.js');
  assert.match(src, /msg\.reported \? reportedTag\(\) : report/);
  assert.match(src, /api\.reportReply\(/);
  for (const page of ['privacy', 'account-deletion', 'data-export', 'ai-notice']) assert.match(read(`../legal/${page}.html`), /reports/i, page);
});

// ---------- Staying connected to the server ----------
function authWith(tokenRoute, { expiresAt = T0 } = {}) {
  const saved = { access_token: 'a1', refresh_token: 'r1', expires_at: expiresAt, email: 'a@b.co', user_id: 'u1' };
  const mem = new Map([['sparklingo:auth', JSON.stringify(saved)]]);
  const storage = { getItem: (k) => mem.get(k) ?? null, setItem: (k, v) => mem.set(k, v), removeItem: (k) => mem.delete(k) };
  const fetchImpl = fakeFetch([[/grant_type=refresh_token/, tokenRoute], [/\/auth\/v1\/logout$/, () => [200, {}]], [/action=converse/, () => [200, { reply: 'Hola' }]]]);
  const auth = createAuth({ url: 'https://x.supabase.co', anonKey: 'anon', storage, fetchImpl, now: () => T0 });
  const api = createSparkyApi({ url: 'https://x.supabase.co', anonKey: 'anon', getToken: () => auth.accessToken(), fetchImpl });
  return { auth, api, fetchImpl };
}

test('every 401 means "sign in again", whichever server layer sent it', async () => {
  for (const code of ['authentication_required', 'PGRST301', undefined]) {
    const fetchImpl = fakeFetch([[/./, () => [401, { error: 'Sign in to use AI practice.', code }]]]);
    const api = createSparkyApi({ url: 'https://x.supabase.co', anonKey: 'anon', getToken: async () => 'old', fetchImpl });
    await assert.rejects(api.converse({}), (e) => e.code === 'unauthorized' && /sign in again/.test(explainError(e)), String(code));
    await assert.rejects(api.consentStatus('ai_processing'), (e) => e.code === 'unauthorized');
    await assert.rejects(api.reportReply({}), (e) => e.code === 'unauthorized');
  }
  // The code this depends on really is the one the function sends with 401.
  assert.match(readFileSync(new URL('../supabase/functions/sparky-ai/index.ts', import.meta.url), 'utf8'), /HttpError\(401, "authentication_required"/);
});

test('a refused refresh signs out without showing server wording', async () => {
  for (const status of [400, 401, 403]) {
    const { auth, api } = authWith(() => [status, { msg: 'Invalid Refresh Token: Already Used' }]);
    await assert.rejects(api.converse({}), (e) => e.code === 'unauthorized' && !/Refresh Token/.test(explainError(e)));
    assert.equal(auth.signedIn(), false);
  }
});

test('a network drop or server fault during refresh keeps you signed in', async () => {
  const offline = authWith(() => { throw new TypeError('Failed to fetch'); });
  await assert.rejects(offline.api.converse({}), (e) => e.code === 'network');
  assert.equal(offline.auth.signedIn(), true);
  const fault = authWith(() => [503, { msg: 'upstream error' }]);
  await assert.rejects(fault.api.converse({}), (e) => e.code === 'auth_unavailable' && !/upstream/.test(explainError(e)));
  assert.equal(fault.auth.signedIn(), true);
});

test('parallel requests share one refresh, because refresh tokens are single-use', async () => {
  const { api, fetchImpl } = authWith(() => [200, { access_token: 'a2', refresh_token: 'r2', expires_in: 3600, user: { id: 'u1' } }]);
  await Promise.all([api.converse({}), api.converse({}), api.converse({})]);
  assert.equal(fetchImpl.calls.filter((c) => /refresh_token/.test(c.url)).length, 1);
  assert.ok(fetchImpl.calls.filter((c) => /converse/.test(c.url)).every((c) => c.init.headers.authorization === 'Bearer a2'));
});

test('signing out during a refresh stays signed out', async () => {
  const { auth } = authWith(() => [200, { access_token: 'a2', refresh_token: 'r2', expires_in: 3600, user: { id: 'u1' } }]);
  const token = auth.accessToken();
  await auth.signOut();
  assert.equal(await token, null);
  assert.equal(auth.signedIn(), false);
});

test('a long chat stays inside the server limits and keeps the newest turns', () => {
  const server = readFileSync(new URL('../supabase/functions/sparky-ai/index.ts', import.meta.url), 'utf8');
  const limit = Number(/MAX_HISTORY_CHARACTERS = ([\d_]+)/.exec(server)[1].replace(/_/g, ''));
  assert.match(server, /MAX_JSON_BODY_BYTES = 64 \* 1024/);
  assert.ok(MAX_HISTORY_CHARS <= limit);
  const thread = Array.from({ length: 30 }, (_, i) => ({ role: i % 2 ? 'assistant' : 'user', text: `${i} ${'ก'.repeat(3000)}` }));
  thread.pop(); // end on a learner turn, as every request does
  const out = toServerMessages(thread);
  assert.ok(out.reduce((n, m) => n + m.content.length, 0) <= MAX_HISTORY_CHARS);
  assert.match(out.at(-1).content, /^28 /);
  assert.equal(out.length, MAX_HISTORY_CHARS / 2000);
  // Worst realistic body: 3-byte script, 40 known sentences of 80 characters.
  const body = JSON.stringify({ messages: out, knownSentences: Array(40).fill('ก'.repeat(80)) });
  assert.ok(Buffer.byteLength(body) < 64 * 1024);
});

test('the saved conversation is loaded, so conversations really follow the account', async () => {
  const fetchImpl = fakeFetch([[/action=history$/, () => [200, { messages: [{ sender: 'user', text: 'Hola' }, { sender: 'assistant', text: '¡Hola!' }, { sender: 'system', text: 'x' }, { sender: 'user', text: ' ' }, null] }]]]);
  const api = createSparkyApi({ url: 'https://x.supabase.co', anonKey: 'anon', getToken: async () => 'tok', fetchImpl });
  assert.deepEqual(await api.history('es-ES'), [{ role: 'user', text: 'Hola' }, { role: 'assistant', text: '¡Hola!' }]);
  assert.deepEqual(JSON.parse(fetchImpl.calls[0].init.body), { targetLanguage: 'es-ES' });
  const src = readFileSync(new URL('../app/sparky.js', import.meta.url), 'utf8');
  assert.match(src, /conversations and daily allowance follow you/);
  assert.match(src, /api\.history\(course\.locale\)/);
  assert.match(src, /targetLanguage: course\.locale,\n\s+messages:/, 'saved and loaded under the same language key');
});

test('every Sparky path that can get a 401 ends at the sign-in form and keeps the draft', () => {
  const src = readFileSync(new URL('../app/sparky.js', import.meta.url), 'utf8');
  const body = (name) => src.slice(src.indexOf(`function ${name}(`)).split(/\n {0,2}}\n/)[0];
  for (const name of ['reportReply', 'playReply', 'send', 'stopMic']) assert.match(body(name), /signedOut\(/, name);
  assert.match(body('pronunciationDrill'), /'unauthorized'\) return close\('signed_out'\)/);
  assert.match(src, /pronunciationDrill\(api, ctx, thread\)\) === 'signed_out' && signedOut\(\)/);
  assert.match(body('consentScreen'), /signInAgain\(/);
  assert.equal(body('sparkySettings').match(/signInAgain\(svc\.auth, rerender\)/g).length, 2, 'withdraw and delete');
  assert.match(src, /signedOut = \(text = input\.value\)[\s\S]{0,80}drafts\.set/);
});

test('voice practice is opt-in: the consent switch is never pre-checked', () => {
  const src = readFileSync(new URL('../app/sparky.js', import.meta.url), 'utf8');
  const box = /h\('input\.switch', (\{[^}]*id: 'consent-voice'[^}]*\})/.exec(src)[1];
  assert.doesNotMatch(box, /checked/);
  assert.match(src, /if \(voiceBox\.checked && /, 'voice consent is recorded only when switched on');
});

test('the server setup files allow the Android app origin', () => {
  const cap = JSON.parse(readFileSync(new URL('../capacitor.config.json', import.meta.url), 'utf8'));
  assert.equal(cap.server, undefined, 'a custom hostname or scheme would change the origin');
  for (const f of ['README.md', '.env.example']) {
    const origins = /ALLOWED_ORIGINS=(\S+)/.exec(readFileSync(new URL(`../supabase/${f}`, import.meta.url), 'utf8'))[1].split(',');
    assert.ok(origins.includes('https://localhost'), f);
  }
});

test('voice can be switched on or off later, on its own, and only with Sparky permission', () => {
  const src = readFileSync(new URL('../app/sparky.js', import.meta.url), 'utf8');
  const fn = src.slice(src.indexOf('function voiceSetting('), src.indexOf('export function sparkySettings('));
  assert.match(fn, /recordConsent\(VOICE, version\)/);
  assert.match(fn, /withdrawConsent\(VOICE, version\)/);
  assert.match(fn, /!ai\?\.has_consent && !box\.checked/);
  assert.match(fn, /box\.checked = !!voice\?\.has_consent/, 'shows what the server holds');
  assert.match(fn, /disabled: true/, 'off until the server answers');
  // The same disclosure is shown wherever voice consent is given.
  assert.equal(src.match(/h\('small', \{\}, VOICE_CONSENT_TEXT\)/g).length, 2);
  assert.match(src.slice(src.indexOf('export function sparkySettings(')), /voice\.el/);
});

test('database error wording never reaches the learner', async () => {
  const fetchImpl = fakeFetch([[/./, () => [500, { code: '22023', message: 'Consent document is not active', details: 'SQL' }]]]);
  const api = createSparkyApi({ url: 'https://x.supabase.co', anonKey: 'anon', getToken: async () => 'tok', fetchImpl });
  await assert.rejects(api.recordConsent('voice_processing', '1'), (e) => explainError(e) === 'Something went wrong. Please try again.');
});

// ---------- Google sign-in ----------
function googleAuth({ status = 200, clock = { t: 1_000_000 } } = {}) {
  const mem = new Map();
  const storage = { getItem: (k) => mem.get(k) ?? null, setItem: (k, v) => mem.set(k, v), removeItem: (k) => mem.delete(k) };
  const fetchImpl = fakeFetch([[/grant_type=pkce$/, () => [status, status === 200 ? { access_token: 'g1', refresh_token: 'gr', expires_in: 3600, user: { id: 'u9', email: 'g@b.co' } } : { error_description: 'SERVER DETAIL' }]]]);
  return { mem, fetchImpl, clock, auth: createAuth({ url: 'https://x.supabase.co', anonKey: 'anon', storage, fetchImpl, now: () => clock.t }) };
}

test('Google sign-in uses PKCE and the secret never leaves in the address', async () => {
  const { auth, mem, fetchImpl } = googleAuth();
  const u = new URL(await auth.googleUrl('https://spark-lingo.vercel.app/'));
  assert.equal(u.pathname, '/auth/v1/authorize');
  assert.equal(u.searchParams.get('provider'), 'google');
  assert.equal(u.searchParams.get('redirect_to'), 'https://spark-lingo.vercel.app/');
  assert.equal(u.searchParams.get('code_challenge_method'), 's256');
  const { verifier } = JSON.parse(mem.get('sparklingo:pkce'));
  assert.ok(verifier.length >= 43 && /^[\w-]+$/.test(verifier));
  assert.ok(!u.href.includes(verifier));
  const { createHash } = await import('node:crypto');
  assert.equal(u.searchParams.get('code_challenge'), createHash('sha256').update(verifier).digest('base64url'));

  assert.equal(await auth.finishOAuth('?code=abc'), 'ok');
  assert.deepEqual(JSON.parse(fetchImpl.calls[0].init.body), { auth_code: 'abc', code_verifier: verifier });
  assert.equal(auth.email, 'g@b.co');
  assert.equal(mem.has('sparklingo:pkce'), false, 'single use');
  assert.equal(await auth.finishOAuth('?code=abc'), 'failed', 'a replayed code is refused');
  assert.equal(fetchImpl.calls.length, 1);
});

test('a Google code this device did not ask for, or an old one, is refused unsent', async () => {
  const a = googleAuth();
  assert.equal(await a.auth.finishOAuth('?code=stranger'), 'failed');
  const b = googleAuth();
  await b.auth.googleUrl('https://x/');
  b.clock.t += 11 * 60_000;
  assert.equal(await b.auth.finishOAuth('?code=late'), 'failed');
  assert.equal(a.fetchImpl.calls.length + b.fetchImpl.calls.length, 0);
  assert.equal(a.auth.signedIn() || b.auth.signedIn(), false);
});

test('cancelled and failed Google sign-ins leave you signed out, with no server wording', async () => {
  const a = googleAuth();
  await a.auth.googleUrl('https://x/');
  assert.equal(await a.auth.finishOAuth('?error=access_denied&error_description=x'), 'cancelled');
  const b = googleAuth({ status: 400 });
  await b.auth.googleUrl('https://x/');
  assert.equal(await b.auth.finishOAuth('?code=abc'), 'failed');
  assert.equal(a.auth.signedIn() || b.auth.signedIn(), false);
  assert.equal(isOAuthReturn('?code=1') && isOAuthReturn('?error=x') && !isOAuthReturn('?utm=1') && !isOAuthReturn(''), true);
});

test('the sign-in code is removed from the address and never cached; Android hides Google', () => {
  const read = (p) => readFileSync(new URL(p, import.meta.url), 'utf8');
  const src = read('../app/sparky.js');
  const fin = src.slice(src.indexOf('export async function finishSignIn'));
  assert.ok(fin.indexOf('history.replaceState') > 0 && fin.indexOf('history.replaceState') < fin.indexOf('finishOAuth'));
  assert.match(src, /m !== 'google' \|\| !isNative\(\)/);
  assert.match(read('../sw.js'), /!new URL\(request\.url\)\.search\) cache\.put/);
  assert.match(read('../legal/privacy.html'), /sign in with Google/);
});

test('the consent text and legal pages name the same AI company', () => {
  const read = (p) => readFileSync(new URL(p, import.meta.url), 'utf8');
  const ai = /ai: '(\w+)'/.exec(read('../app/config.js'))[1];
  const company = { groq: 'Groq', anthropic: 'Anthropic' }[ai];
  const other = ai === 'groq' ? 'Anthropic' : 'Groq';
  for (const page of ['privacy', 'ai-notice']) {
    assert.match(read(`../legal/${page}.html`), new RegExp(company), page);
    assert.doesNotMatch(read(`../legal/${page}.html`), new RegExp(`(to|sends|by) ${other}`), page);
  }
  assert.match(read('../app/sparky.js'), new RegExp(`${ai}: '${company}`));
  assert.match(read('../scripts/build_web.sh'), /does not name/);
});
