// Sparky server configuration. Empty by default: the Sparky tab then says it
// is not available in this build. scripts/build_web.sh overwrites the copy in
// build/web from SPARKY_SUPABASE_URL / SPARKY_SUPABASE_ANON_KEY (public values;
// the AI provider keys live only in Supabase Edge Function secrets).
export const SPARKY = Object.freeze({
  url: '',
  anonKey: '',
});

export const sparkyConfigured = () => /^https?:\/\//.test(SPARKY.url) && SPARKY.anonKey.length > 20;
