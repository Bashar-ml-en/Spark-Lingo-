#!/usr/bin/env node
// LOCAL QA STUB — never deployed. Emulates the Supabase Auth, consent RPCs and
// the sparky-ai Edge Function contract (converse/speak/transcribe/assess) so the
// Sparky UI can be exercised with Playwright before real keys exist. Replies are
// canned test data, not AI output.
//
// Usage: node scripts/mock_sparky.mjs [port=54321]
//        SPARKY_SUPABASE_URL=http://localhost:54321 SPARKY_SUPABASE_ANON_KEY=local-test-anon-key-000000 npm run build

import http from 'node:http';
import { createHash } from 'node:crypto';

const PORT = Number(process.argv[2] ?? 54321);
const LIMIT = Number(process.env.MOCK_LIMIT ?? 15);
const consent = new Map(); // key -> boolean
let used = 0;
let challenge = null; // PKCE
const REPORT_LIMIT = Number(process.env.MOCK_REPORT_LIMIT ?? 20); // same default as migration 020
const REASONS = ['offensive', 'sexual', 'harmful', 'incorrect', 'other'];
let history = []; // [{ lang, sender, text }]: one learner, like the rest of this stub
const reports = new Map(); // content -> {p_language_code, p_reason, p_content}

const REPLIES = {
  es: { reply: '¡Claro! ¿Quieres el café con leche o solo?', correction: { said: 'Yo quiero un cafe', natural: 'Quisiera un café, por favor.', why: '"Quisiera" sounds more polite when ordering, and café has an accent.', error_class: 'register' }, new_word: { word: 'solo', gloss: 'black (coffee)' }, suggestions: ['Con leche, por favor.', 'Solo, gracias.'] },
  ar: { reply: 'أهلاً! كيف حالك اليوم؟', correction: null, new_word: { word: 'اليوم', gloss: 'today' }, suggestions: ['بخير، شكراً.', 'تمام، وأنت؟'] },
  ja: { reply: 'いらっしゃいませ。ご注文はお決まりですか。', correction: { said: 'コーヒーください', natural: 'コーヒーをお願いします。', why: 'お願いします is the polite way to order.', error_class: 'register' }, new_word: null, suggestions: ['コーヒーをお願いします。'] },
};

function wavSilence(seconds = 0.4, rate = 16000) {
  const n = Math.floor(seconds * rate);
  const b = Buffer.alloc(44 + n * 2);
  b.write('RIFF', 0); b.writeUInt32LE(36 + n * 2, 4); b.write('WAVE', 8); b.write('fmt ', 12);
  b.writeUInt32LE(16, 16); b.writeUInt16LE(1, 20); b.writeUInt16LE(1, 22); b.writeUInt32LE(rate, 24);
  b.writeUInt32LE(rate * 2, 28); b.writeUInt16LE(2, 32); b.writeUInt16LE(16, 34); b.write('data', 36); b.writeUInt32LE(n * 2, 40);
  return b;
}

const cors = (req) => ({
  'access-control-allow-origin': req.headers.origin ?? '*',
  'access-control-allow-headers': 'authorization, apikey, content-type, accept, x-client-info',
  'access-control-allow-methods': 'POST, OPTIONS',
  'access-control-expose-headers': 'retry-after',
});

async function body(req) {
  const chunks = [];
  for await (const c of req) chunks.push(c);
  const raw = Buffer.concat(chunks);
  if ((req.headers['content-type'] ?? '').includes('application/json')) return JSON.parse(raw.toString() || '{}');
  return { raw, text: raw.toString('latin1') };
}

const server = http.createServer(async (req, res) => {
  const h = cors(req);
  const send = (status, data, extra = {}) => {
    const isBuf = Buffer.isBuffer(data);
    res.writeHead(status, { ...h, 'content-type': isBuf ? 'audio/wav' : 'application/json', ...extra });
    res.end(isBuf ? data : JSON.stringify(data));
  };
  if (req.method === 'OPTIONS') return res.writeHead(204, h).end();
  const url = new URL(req.url, `http://localhost:${PORT}`);
  const authed = /^Bearer mock-access/.test(req.headers.authorization ?? '');
  const b = await body(req);

  if (url.pathname === '/auth/v1/otp') return send(200, {});
  if (url.pathname === '/auth/v1/verify') {
    if (String(b.token) !== '123456') return send(400, { msg: 'Code is invalid or has expired' });
    return send(200, { access_token: 'mock-access-1', refresh_token: 'mock-refresh', expires_in: 3600, user: { id: 'u-test', email: b.email } });
  }
  // Stand-in for Google: returns at once with a one-time code (or a refusal).
  if (url.pathname === '/auth/v1/authorize') {
    if (!url.searchParams.get('code_challenge') || url.searchParams.get('code_challenge_method') !== 's256') return send(400, { msg: 'PKCE required' });
    challenge = url.searchParams.get('code_challenge');
    const back = new URL(url.searchParams.get('redirect_to'));
    if (process.env.MOCK_GOOGLE === 'deny') back.searchParams.set('error', 'access_denied');
    else back.searchParams.set('code', 'mock-code');
    return send(302, '', { location: back.href });
  }
  if (url.pathname === '/auth/v1/token' && url.searchParams.get('grant_type') === 'pkce') {
    const ok = b.auth_code === 'mock-code' && challenge && createHash('sha256').update(String(b.code_verifier)).digest('base64url') === challenge;
    challenge = null; // single use
    if (!ok) return send(400, { msg: 'invalid flow state' });
    return send(200, { access_token: 'mock-access-3', refresh_token: 'mock-refresh', expires_in: 3600, user: { id: 'u-test', email: 'g@example.com' } });
  }
  if (url.pathname === '/auth/v1/token') return send(200, { access_token: 'mock-access-2', refresh_token: 'mock-refresh', expires_in: 3600, user: { id: 'u-test' } });
  if (url.pathname === '/auth/v1/logout') return send(204, '');
  if (!authed) return send(401, { error: 'Sign in to use AI practice.', code: 'authentication_required' });

  if (url.pathname === '/rest/v1/rpc/has_active_user_consent') {
    return send(200, [{ has_consent: !!consent.get(b.p_document_key), document_version: '3.0', accepted_at: null }]);
  }
  if (url.pathname === '/rest/v1/rpc/record_user_consent') return consent.set(b.p_document_key, true), send(200, [{ recorded: true }]);
  if (url.pathname === '/rest/v1/rpc/withdraw_user_consent') return consent.set(b.p_document_key, false), send(200, [{ recorded: true }]);
  if (url.pathname === '/functions/v1/delete-account') return consent.clear(), reports.clear(), (history = []), send(200, { deleted: true });

  if (url.pathname === '/rest/v1/rpc/report_sparky_reply') {
    const content = String(b.p_content ?? '').trim();
    const length = Array.from(content).length;
    const ok = /^[a-z]{2,3}(-[A-Za-z]{2,4})?$/.test(b.p_language_code ?? '') && REASONS.includes(b.p_reason) && length >= 1 && length <= 4000;
    if (!ok) return send(400, { code: '22023', message: 'Invalid report' });
    if (reports.has(content)) return send(200, [{ status: 'already_reported', retry_after_seconds: null }]);
    if (reports.size >= REPORT_LIMIT) return send(200, [{ status: 'rate_limited', retry_after_seconds: 86400 }]);
    reports.set(content, b);
    console.log('[mock_sparky] report', JSON.stringify(b));
    return send(200, [{ status: 'recorded', retry_after_seconds: null }]);
  }

  if (url.pathname === '/functions/v1/sparky-ai') {
    const action = url.searchParams.get('action');
    if (action === 'history') {
      // No consent gate on the server either: it only reads what is already saved.
      return send(200, { messages: history.filter((m) => m.lang === b.targetLanguage).slice(-40).map(({ sender, text }) => ({ sender, text })) });
    }
    const voice = ['speak', 'transcribe', 'assess'].includes(action);
    if (!consent.get(voice ? 'voice_processing' : 'ai_processing')) return send(403, { error: 'Consent required', code: 'consent_required' });
    if (action === 'converse') {
      const total = (b.messages ?? []).reduce((n, m) => n + m.content.length, 0);
      if (total > 16000) return send(413, { error: 'The conversation is too long.', code: 'request_too_large' });
      if (used >= LIMIT) return send(429, { error: 'Daily allowance used', code: 'quota_exceeded' }, { 'retry-after': '3600' });
      used += 1;
      const lang = String(b.targetLanguage ?? 'es').slice(0, 2);
      const r = REPLIES[lang] ?? REPLIES.es;
      history.push({ lang: b.targetLanguage, sender: 'user', text: b.messages.at(-1).content }, { lang: b.targetLanguage, sender: 'assistant', text: r.reply });
      const midnight = new Date(); midnight.setHours(24, 0, 0, 0);
      return send(200, { ...r, register: b.register === 'formal' ? 'formal' : 'casual', allowance: { used, limit: LIMIT, resets_at: midnight.toISOString() } });
    }
    if (action === 'speak') return send(200, wavSilence());
    if (action === 'transcribe') return send(200, { text: 'Yo quiero un cafe' });
    if (action === 'assess') {
      const lang = /targetLanguage"\r\n\r\n([a-zA-Z-]+)/.exec(b.text ?? '')?.[1] ?? 'es-ES';
      if (lang.startsWith('fil')) return send(200, { supported: false });
      return send(200, { supported: true, source: 'azure-pronunciation-assessment', recognized: 'quisiera un café', accuracy: 86, fluency: 78, completeness: 100, prosody: null, words: [{ word: 'Quisiera', accuracy: 92, error_type: 'None' }, { word: 'un', accuracy: 95, error_type: 'None' }, { word: 'café,', accuracy: 64, error_type: 'None' }, { word: 'por', accuracy: 88, error_type: 'None' }, { word: 'favor.', accuracy: 41, error_type: 'Mispronunciation' }] });
    }
  }
  send(404, { error: 'not found' });
});

server.listen(PORT, () => console.log(`[mock_sparky] local QA stub on http://localhost:${PORT} (limit ${LIMIT}/day, code 123456)`));
