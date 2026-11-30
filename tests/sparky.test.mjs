import { test } from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { indexCourse, mergeCustomCards, addCustomCard, buildSession, dueIds } from '../app/session.js';
import { knownSentences, toServerMessages, explainError, createSparkyApi, REPORT_REASONS, reportContent } from '../app/sparky-api.js';
import { createAuth } from '../app/auth.js';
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
