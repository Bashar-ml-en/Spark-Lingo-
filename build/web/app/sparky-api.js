// Client for the sparky-ai Supabase Edge Function. All AI provider keys stay
// on the server; this only sends the learner's own token.

export class SparkyError extends Error {
  constructor(message, { code = 'error', status = 0, retryAfter = null, action = null } = {}) {
    super(message);
    this.code = code;
    this.status = status;
    this.retryAfter = retryAfter;
    this.action = action;
  }
}

/**
 * "in about 5 minutes", from the server's Retry-After, or "later" when unknown.
 * Limits are per UTC day, per hour or shared, so never promise a local midnight.
 */
function waitText(seconds) {
  if (!seconds) return 'later';
  const minutes = Math.ceil(seconds / 60);
  if (minutes < 60) return `in about ${minutes} minute${minutes === 1 ? '' : 's'}`;
  const hours = Math.ceil(minutes / 60);
  return `in about ${hours} hour${hours === 1 ? '' : 's'}`;
}

/** Friendly, honest messages for the server's error codes. */
export function explainError(err) {
  switch (err?.code) {
    case 'quota_exceeded':
      return err.action === 'transcribe'
        ? `Sparky's voice limit is reached for now. You can type instead, or try again ${waitText(err.retryAfter)}.`
        : `Sparky's limit is reached for now. Try again ${waitText(err.retryAfter)}.`;
    case 'consent_required':
      return 'Sparky needs your permission first.';
    case 'verified_account_required':
    case 'unauthorized':
      return 'Please sign in again to talk with Sparky.';
    case 'auth_unavailable':
      return "Your sign-in couldn't be checked. Please try again in a moment.";
    case 'ai_disabled':
    case 'configuration_error':
      return 'Sparky is resting right now. Please try again later.';
    case 'origin_not_allowed':
      return "Sparky isn't enabled for this website yet.";
    case 'report_limit':
      return `You have sent the most reports allowed in 24 hours. Try again ${waitText(err.retryAfter)}.`;
    case 'report_failed':
      return 'Your report could not be sent. Please try again later, or email us from the AI notice.';
    case 'network':
      return "Can't reach Sparky. Check your connection.";
    default:
      return err?.message || 'Something went wrong. Please try again.';
  }
}

export function createSparkyApi({ url, anonKey, getToken, fetchImpl = globalThis.fetch }) {
  const base = url.replace(/\/+$/, '');

  async function request(path, { body, form, accept = 'application/json' } = {}) {
    let token;
    try {
      token = await getToken();
    } catch (err) {
      // fetch() fails without a status; a server fault has one. Both can be retried.
      throw err.status
        ? new SparkyError('Sign-in refresh failed', { code: 'auth_unavailable', status: err.status })
        : new SparkyError('Network error', { code: 'network' });
    }
    if (!token) throw new SparkyError('Sign in required', { code: 'unauthorized', status: 401 });
    let res;
    try {
      res = await fetchImpl(`${base}${path}`, {
        method: 'POST',
        headers: { apikey: anonKey, authorization: `Bearer ${token}`, accept, ...(form ? {} : { 'content-type': 'application/json' }) },
        body: form ?? JSON.stringify(body ?? {}),
      });
    } catch {
      throw new SparkyError('Network error', { code: 'network' });
    }
    if (!res.ok) {
      const data = await res.json().catch(() => ({}));
      // `error` is the functions' public wording; a database `message` can hold SQL details.
      throw new SparkyError(typeof data.error === 'string' ? data.error : 'Something went wrong. Please try again.', {
        // Every 401 means "sign in again", whichever layer sent it (the function's
        // authentication_required, PostgREST's PGRST301, the gateway).
        code: res.status === 401 ? 'unauthorized' : data.code || 'error',
        status: res.status,
        retryAfter: Number(res.headers.get('retry-after')) || null,
        action: /[?&]action=(\w+)/.exec(path)?.[1] ?? null,
      });
    }
    return res;
  }

  const fn = (action) => `/functions/v1/sparky-ai?action=${action}`;

  return {
    /** One conversation turn: Sparky's structured reply. */
    async converse(payload) {
      const res = await request(fn('converse'), { body: payload });
      return res.json();
    },
    /** The last saved messages of this course's conversation, oldest first. */
    async history(targetLanguage) {
      const res = await request(fn('history'), { body: { targetLanguage } });
      const { messages } = await res.json();
      return (Array.isArray(messages) ? messages : [])
        .filter((m) => (m?.sender === 'user' || m?.sender === 'assistant') && typeof m.text === 'string' && m.text.trim())
        .map((m) => ({ role: m.sender, text: m.text }));
    },
    /** Neural voice for a reply (returns an audio Blob). */
    async speak({ targetLanguage, text, register }) {
      const res = await request(fn('speak'), { body: { targetLanguage, text, register }, accept: 'audio/mpeg' });
      return res.blob();
    },
    /** Speech-to-text for a learner's recording. */
    async transcribe(wavBlob, targetLanguage) {
      const form = new FormData();
      form.append('file', wavBlob, 'speech.wav');
      form.append('targetLanguage', targetLanguage);
      const res = await request(fn('transcribe'), { form });
      return (await res.json()).text ?? '';
    },
    /** Azure pronunciation assessment against a reference sentence. */
    async assess(wavBlob, referenceText, targetLanguage) {
      const form = new FormData();
      form.append('file', wavBlob, 'speech.wav');
      form.append('referenceText', referenceText);
      form.append('targetLanguage', targetLanguage);
      const res = await request(fn('assess'), { form });
      return res.json();
    },
    /** Consent: read the active version, then accept or withdraw it. */
    async consentStatus(documentKey) {
      const res = await request('/rest/v1/rpc/has_active_user_consent', { body: { p_document_key: documentKey } });
      const rows = await res.json();
      return Array.isArray(rows) ? rows[0] ?? null : rows;
    },
    async recordConsent(documentKey, version) {
      await request('/rest/v1/rpc/record_user_consent', { body: { p_document_key: documentKey, p_document_version: version } });
    },
    /** Report one Sparky reply. Resolves to 'recorded' or 'already_reported'. */
    async reportReply({ targetLanguage, reason, content }) {
      let row;
      try {
        const res = await request('/rest/v1/rpc/report_sparky_reply', { body: { p_language_code: targetLanguage, p_reason: reason, p_content: content } });
        const rows = await res.json();
        row = Array.isArray(rows) ? rows[0] : rows;
      } catch (err) {
        if (err.code === 'network' || err.code === 'unauthorized') throw err;
        // Database errors carry SQL codes and wording; never show those.
        throw new SparkyError('Report failed', { code: 'report_failed', status: err.status ?? 0 });
      }
      if (row?.status === 'rate_limited') throw new SparkyError('Report limit', { code: 'report_limit', status: 429, retryAfter: row.retry_after_seconds ?? null });
      // Say "sent" only when the server confirms it.
      if (row?.status !== 'recorded' && row?.status !== 'already_reported') throw new SparkyError('Report failed', { code: 'report_failed' });
      return row.status;
    },
    /** Permanently delete the Sparky account and its server data. */
    async deleteAccount() {
      await request('/functions/v1/delete-account', { body: { confirmation: 'DELETE' } });
    },
    async withdrawConsent(documentKey, version) {
      await request('/rest/v1/rpc/withdraw_user_consent', { body: { p_document_key: documentKey, p_document_version: version } });
    },
  };
}

/** Reasons the server accepts for a report (migration 020), in picker order. */
export const REPORT_REASONS = [
  { id: 'offensive', label: 'Offensive or hateful' },
  { id: 'sexual', label: 'Sexual content' },
  { id: 'harmful', label: 'Dangerous or harmful' },
  { id: 'incorrect', label: 'Wrong or misleading' },
  { id: 'other', label: 'Something else' },
];

/**
 * Everything Sparky wrote in one turn, as text for a report (≤4000 characters).
 * The learner's own message is left out, including the "You said" line.
 */
export function reportContent({ text, data }) {
  const d = data ?? {};
  const all = [
    text,
    d.correction ? `Correction: ${[d.correction.natural, d.correction.why].filter(Boolean).join(' | ')}` : null,
    d.new_word ? `New word: ${d.new_word.word} | ${d.new_word.gloss}` : null,
    d.suggestions?.length ? `Suggestions: ${d.suggestions.join(' | ')}` : null,
  ].filter(Boolean).join('\n').trim();
  return Array.from(all).slice(0, 4000).join(''); // by code point, like the database
}

/** Learned sentences to ground Sparky's replies (newest first, ≤40). */
export function knownSentences(index, progress, limit = 40) {
  return Object.entries(progress.cards ?? {})
    .filter(([, c]) => c && c.state !== 'new')
    .sort((a, b) => (b[1].last ?? 0) - (a[1].last ?? 0))
    .map(([id]) => index.cards.get(id)?.t ?? progress.customCards?.[id]?.t)
    .filter(Boolean)
    .slice(0, limit)
    .map((t) => t.slice(0, 200));
}

/**
 * Total characters of history sent per turn. The server refuses more than
 * 16,000 characters or 64 KB; 12,000 stays under both, even in scripts that
 * take 3 bytes per character, with room for the known sentences.
 */
export const MAX_HISTORY_CHARS = 12_000;

/** Conversation history in the shape the server accepts: the newest turns that fit. */
export function toServerMessages(thread) {
  const recent = thread
    .filter((m) => m.role === 'user' || m.role === 'assistant')
    .slice(-20)
    .map((m) => ({ role: m.role, content: String(m.text).slice(0, 2000) }));
  let total = 0;
  let start = recent.length;
  while (start > 0 && total + recent[start - 1].content.length <= MAX_HISTORY_CHARS) total += recent[--start].content.length;
  return recent.slice(start);
}
