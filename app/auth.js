// Email one-time-code sign-in against Supabase Auth (GoTrue REST), with no
// dependencies. Only Sparky needs an account; lessons stay local and keep
// working when signed out.

const KEY = 'sparklingo:auth';

export function createAuth({ url, anonKey, storage = globalThis.localStorage, fetchImpl = globalThis.fetch, now = () => Date.now() }) {
  const base = url.replace(/\/+$/, '');
  let session = null;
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

    /** A valid access token, refreshing it when it expires within a minute. */
    async accessToken() {
      if (!session?.refresh_token) return null;
      if (session.expires_at - now() > 60_000) return session.access_token;
      try {
        const d = await call('/auth/v1/token?grant_type=refresh_token', { refresh_token: session.refresh_token });
        save(fromTokenResponse(d));
        return session.access_token;
      } catch (err) {
        if (err.status === 400 || err.status === 401) save(null);
        throw err;
      }
    },

    async signOut() {
      const token = session?.access_token;
      save(null);
      if (token) await call('/auth/v1/logout', {}, token).catch(() => {});
    },
  };
}
