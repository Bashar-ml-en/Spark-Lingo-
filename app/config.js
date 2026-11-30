// Sparky server configuration. Empty by default: the Sparky tab then says it
// is not available in this build. scripts/build_web.sh overwrites the copy in
// build/web from SPARKY_SUPABASE_URL / SPARKY_SUPABASE_ANON_KEY (public values;
// the AI provider keys live only in Supabase Edge Function secrets).
export const SPARKY = Object.freeze({
  url: '',
  anonKey: '',
  signIn: ['email'],
  ai: 'groq',
});

// Letters no native speaker has checked yet (content/letters, "testing": true).
// Only test builds turn these on: SPARK_TEST_LETTERS=1 (scripts/build_web.sh).
export const TEST_LETTERS = false;

export const sparkyConfigured = () => /^https?:\/\//.test(SPARKY.url) && SPARKY.anonKey.length > 20;
