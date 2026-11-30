// Email one-time-code sign-in against Supabase Auth (GoTrue REST), with no
// dependencies. Only Sparky needs an account; lessons stay local and keep
// working when signed out.

const KEY = 'sparklingo:auth';

export function createAuth({ url, anonKey, storage = globalThis.localStorage, fetchImpl = globalThis.fetch, now = () => Date.now() }) {
  const base = url.replace(/\/+$/, '');
  let session = null;
  let refreshing = null;
  try {
    session = JSON.parse(storage?.getItem(KEY) ?? 'null');
  } catch {
    session = null;
  }
  const save = (s) => {
    session = s;
    if (s) storage?.setItem(KEY, JSON.stringify(s));
    else storage?.removeItem(KEY);
  };

  async function call(path, body, token) {
    const res = await fetchImpl(`${base}${path}`, {
      method: 'POST',
      headers: { 'content-type': 'application/json', apikey: anonKey, ...(token ? { authorization: `Bearer ${token}` } : {}) },
      body: JSON.stringify(body ?? {}),
    });
    const data = await res.json().catch(() => ({}));
    if (!res.ok) {
      const err = new Error(data.msg || data.error_description || data.message || `Sign-in failed (${res.status})`);
      err.status = res.status;
      throw err;
    }
    return data;
  }

  const fromTokenResponse = (d) => ({
    access_token: d.access_token,
    refresh_token: d.refresh_token,
    expires_at: now() + (Number(d.expires_in) || 3600) * 1000,
    email: d.user?.email ?? session?.email ?? null,
    user_id: d.user?.id ?? session?.user_id ?? null,
  });

  async function refresh() {
    const before = session;
    try {
      const d = await call('/auth/v1/token?grant_type=refresh_token', { refresh_token: before.refresh_token });
      // Signed out (or in again) while waiting: keep that choice.
      if (session === before) save(fromTokenResponse(d));
    } catch (err) {
      if (![400, 401, 403].includes(err.status)) throw err;
      if (session === before) save(null);
    }
    return session?.access_token ?? null;
  }

  return {
    get session() {
      return session;
    },
    get email() {
      return session?.email ?? null;
    },
    signedIn: () => !!session?.refresh_token,

    /** Send a 6-digit code to the email address. */
    requestCode: (email) => call('/auth/v1/otp', { email: String(email).trim(), create_user: true }),

    /** Exchange the emailed code for a session. */
    async verifyCode(email, code) {
      const d = await call('/auth/v1/verify', { type: 'email', email: String(email).trim(), token: String(code).trim() });
      save(fromTokenResponse(d));
      return session;
    },

    /**
     * A valid access token, refreshing it when it expires within a minute.
     * Null when signed out, including when the server refuses the refresh; a
     * network or server fault throws and keeps the session.
     */
    async accessToken() {
      if (!session?.refresh_token) return null;
      if (session.expires_at - now() > 60_000) return session.access_token;
      // Refresh tokens are single-use, so parallel callers share one refresh.
      refreshing ??= refresh().finally(() => (refreshing = null));
      return refreshing;
    },

    async signOut() {
      const token = session?.access_token;
      save(null);
      if (token) await call('/auth/v1/logout', {}, token).catch(() => {});
    },
  };
}
