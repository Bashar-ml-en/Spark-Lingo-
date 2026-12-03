// Local-first persistence. All learner data stays on this device.

import { N } from './i18n.js';
import { legacyNative } from './pairs.js';

export const STORAGE_KEY = 'sparklingo:v2';
const LEGACY_KEYS = ['spark_user_xp', 'spark_active_lang'];

export const defaultState = () => ({
  v: 2,
  native: null, // the language the learner speaks
  nativeConfirmed: false,
  lang: null, // the language they learn
  onboarded: false,
  settings: { goal: 50, theme: 'system', rate: 0.9, speaking: false, sfx: true, haptics: true, sparkyVoice: true, motion: 'full', weekTarget: 5 },
  cosmetics: { owned: [], worn: null }, // climber outfits from landings
  courses: {},
  activity: {}, // 'YYYY-MM-DD' -> xp earned that day
});

// Words and letters have their own maps so they can never inflate the number
// of sentences a learner is said to know.
export const emptyProgress = () => ({ cards: {}, customCards: {}, words: {}, letters: {}, skills: {}, mistakes: {}, landings: {}, lessonsDone: [], started: Date.now() });

// structuredClone is missing in Android browsers older than version 98.
const clone = (v) => (typeof structuredClone === 'function' ? structuredClone(v) : JSON.parse(JSON.stringify(v)));

const isMap = (v) => !!v && typeof v === 'object' && !Array.isArray(v);

/** Fill in parts that saves from older versions do not have. */
function upgradeProgress(p) {
  const base = emptyProgress();
  const out = { ...base, ...p };
  for (const k of ['cards', 'customCards', 'words', 'letters', 'skills', 'mistakes', 'landings']) if (!isMap(out[k])) out[k] = {};
  if (!Array.isArray(out.lessonsDone)) out.lessonsDone = [];
  return out;
}

export function dayKey(ts = Date.now()) {
  const d = new Date(ts);
  return `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}-${String(d.getDate()).padStart(2, '0')}`;
}

/** Consecutive days with activity, ending today (or yesterday if today has none yet). */
export function streak(activity, now = Date.now()) {
  let n = 0;
  const d = new Date(now);
  if (!activity[dayKey(d)]) d.setDate(d.getDate() - 1);
  while (activity[dayKey(d)] > 0) {
    n += 1;
    d.setDate(d.getDate() - 1);
  }
  return n;
}

export function validate(raw) {
  if (!raw || typeof raw !== 'object' || raw.v !== 2) return null;
  const base = defaultState();
  return {
    ...base,
    ...raw,
    // Saves from before pairs existed: the course told us the native language.
    native: raw.native ?? (raw.lang ? legacyNative(raw.lang) : null),
    nativeConfirmed: raw.nativeConfirmed === true,
    settings: { ...base.settings, ...(raw.settings ?? {}) },
    courses: isMap(raw.courses) ? Object.fromEntries(Object.entries(raw.courses).filter(([, p]) => isMap(p)).map(([code, p]) => [code, upgradeProgress(p)])) : {},
    cosmetics: { owned: Array.isArray(raw.cosmetics?.owned) ? raw.cosmetics.owned.filter((o) => typeof o === 'string') : [], worn: typeof raw.cosmetics?.worn === 'string' ? raw.cosmetics.worn : null },
    activity: typeof raw.activity === 'object' && raw.activity ? raw.activity : {},
  };
}

export function createStore(storage = globalThis.localStorage) {
  let state;
  try {
    state = validate(JSON.parse(storage?.getItem(STORAGE_KEY) ?? 'null')) ?? defaultState();
  } catch {
    state = defaultState();
  }
  // Old builds seeded fake XP and streaks; never carry those over.
  LEGACY_KEYS.forEach((k) => storage?.removeItem?.(k));

  const listeners = new Set();
  const save = () => {
    try {
      storage?.setItem(STORAGE_KEY, JSON.stringify(state));
    } catch {
      /* storage full or blocked: keep working in memory */
    }
    listeners.forEach((fn) => fn(state));
  };

  return {
    get: () => state,
    subscribe: (fn) => (listeners.add(fn), () => listeners.delete(fn)),
    update(fn) {
      state = fn(clone(state)) ?? state;
      save();
    },
    progress(code) {
      return state.courses[code] ?? emptyProgress();
    },
    addXp(xp, now = Date.now()) {
      const k = dayKey(now);
      state.activity[k] = (state.activity[k] ?? 0) + xp;
      save();
    },
    exportJSON: () => JSON.stringify(state, null, 2),
    importJSON(text) {
      const next = validate(JSON.parse(text));
      if (!next) throw new Error(N('This file is not a Spark Lingo backup.'));
      state = next;
      save();
    },
    reset() {
      state = defaultState();
      save();
    },
  };
}
