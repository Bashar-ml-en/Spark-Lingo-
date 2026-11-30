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
    case 'ai_disabled':
    case 'configuration_error':
      return 'Sparky is resting right now. Please try again later.';
    case 'origin_not_allowed':
      return "Sparky isn't enabled for this website yet.";
    case 'network':
      return "Can't reach Sparky. Check your connection.";
    default:
      return err?.message || 'Something went wrong. Please try again.';
  }
}

export function createSparkyApi({ url, anonKey, getToken, fetchImpl = globalThis.fetch }) {
  const base = url.replace(/\/+$/, '');

  async function request(path, { body, form, accept = 'application/json' } = {}) {
    const token = await getToken();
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
      throw new SparkyError(data.error || data.message || `Request failed (${res.status})`, {
        code: data.code || (res.status === 401 ? 'unauthorized' : 'error'),
        status: res.status,
        retryAfter: Number(res.headers.get('retry-after')) || null,
        action: /[?&]action=(\w+)/.exec(path)?.[1] ?? null,
      });
    }
    return res;
  }

  const fn = (action) => `/functions/v1/sparky-ai?action=${action}`;

  return {
    /** One conversation turn: Claude's structured reply. */
    async converse(payload) {
      const res = await request(fn('converse'), { body: payload });
      return res.json();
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
    /** Permanently delete the Sparky account and its server data. */
    async deleteAccount() {
      await request('/functions/v1/delete-account', { body: { confirmation: 'DELETE' } });
    },
    async withdrawConsent(documentKey, version) {
      await request('/rest/v1/rpc/withdraw_user_consent', { body: { p_document_key: documentKey, p_document_version: version } });
    },
  };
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

/** Conversation history in the shape the server accepts (last 20 turns, ≤2000 chars). */
export function toServerMessages(thread) {
  return thread
    .filter((m) => m.role === 'user' || m.role === 'assistant')
    .slice(-20)
    .map((m) => ({ role: m.role, content: String(m.text).slice(0, 2000) }));
}
