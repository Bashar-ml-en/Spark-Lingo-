import { h, icon, brandMark, unitIcon, announce, toast, modal, confirmDialog, ring, onBack, meaningText, meaningAttrs, setMeaningLang } from './ui.js';
import { accentFor, tint, SCRIPT_NAME } from './theme.js';
import { animate, flipDelta, swap, prefersReducedMotion, writeScript, revealOnView, sweep, DUR, EASE_OUT } from './motion.js';
import { courseKey, parseKey, sentenceCourse, courseUrl, makeCourse, lettersFor } from './pairs.js';
import { createStore, emptyProgress, streak, dayKey } from './store.js';
import { indexCourse, mergeCustomCards, addCustomCard, nextLesson, dueIds, buildSession, SessionRunner, distractors, deckStats, buildTiles, shuffle, rng, reviewType, LATIN_TYPING } from './session.js';
import { tokenize, joinTokens, spokenMatch, UNSPACED } from './text.js';
import { speak, canSpeak, voicesReady, canListen, listen, chime, stopSpeaking } from './speech.js';
import { maturity } from './fsrs.js';
import { buildPractice, activitiesFor, mistakeIds, skillSummary, unavailable, SKILLS, SKILL_LABEL, MIN_TRIES, CHARACTER_TILES } from './practice.js';
import { typed, dictate, gap, spell, speakEx, compose, micReason } from './exercises.js';
import { canRecord } from './recorder.js';
import { preview, match, soundMatch, flash, spot, order, trueFalse, finishIt, fixIt, sayIt, sayThree } from './activities.js';
import { buildWordSession, composeWords, nextWordGroup, wordIndex, WordRunner } from './words.js';
import { wordsSummary, wordsPage, wordIntro, wordMeaning, wordHear, wordGap, wordType } from './words-view.js';
import { buildLetterSession, letterIndex, LetterRunner } from './letters.js';
import { lettersSummary, lettersPage, letterIntro, hearTap, seeSound, readWord, buildWord, writeLetter } from './letters-view.js';
import { sparkyView, sparkySettings } from './sparky.js';
import { TEST_LETTERS } from './config.js';

const store = createStore();
const state = { catalog: null, letters: new Map(), words: new Map(), courses: new Map(), indexes: new Map(), insights: null, voicesLoaded: false };
const $root = document.getElementById('app');

// Fonts for non-Latin scripts come from the device (every current OS ships
// them), so the app never downloads fonts from a third party.
const SCRIPT_FONTS = {
  ar: "'Noto Sans Arabic', 'Geeza Pro', 'Segoe UI', Tahoma",
  ja: "'Hiragino Sans', 'Hiragino Kaku Gothic ProN', 'Noto Sans JP', 'Yu Gothic', Meiryo",
  zh: "'PingFang SC', 'Noto Sans SC', 'Noto Sans CJK SC', 'Microsoft YaHei'",
  ko: "'Apple SD Gothic Neo', 'Noto Sans KR', 'Noto Sans CJK KR', 'Malgun Gothic'",
  th: "Thonburi, 'Noto Sans Thai', 'Leelawadee UI', Tahoma",
  hi: "'Kohinoor Devanagari', 'Noto Sans Devanagari', 'Nirmala UI', Mangal",
};
const SPECIAL_KEYS = {
  es: ['á', 'é', 'í', 'ó', 'ú', 'ñ', 'ü', '¿', '¡'],
  fr: ['é', 'è', 'ê', 'à', 'â', 'ç', 'ù', 'î', 'ô', 'ë', 'œ'],
  de: ['ä', 'ö', 'ü', 'ß'],
  it: ['à', 'è', 'é', 'ì', 'ò', 'ù'],
  pt: ['á', 'â', 'ã', 'à', 'ç', 'é', 'ê', 'í', 'ó', 'ô', 'õ', 'ú'],
};
const GOALS = [
  { xp: 20, label: 'Casual', note: '≈ 3 min a day' },
  { xp: 50, label: 'Regular', note: '≈ 7 min a day' },
  { xp: 100, label: 'Serious', note: '≈ 15 min a day' },
  { xp: 200, label: 'Intense', note: '≈ 30 min a day' },
];
// Tatoeba language codes (ISO 639-3) for the source link on every sentence.
const TATOEBA_LANG = { es: 'spa', fr: 'fra', de: 'deu', it: 'ita', pt: 'por', ar: 'ara', ja: 'jpn', zh: 'cmn', ko: 'kor', ru: 'rus', hi: 'hin', th: 'tha', ms: 'zsm', tl: 'tgl', en: 'eng' };
const tatoebaUrl = (text, code) =>
  `https://tatoeba.org/en/sentences/search?from=${TATOEBA_LANG[code] ?? 'und'}&query=${encodeURIComponent(`="${text}"`)}`;

// ---------- Data ----------
async function getJSON(url) {
  const res = await fetch(url, { cache: 'no-cache' });
  if (!res.ok) throw new Error(`${url}: ${res.status}`);
  return res.json();
}
async function loadCatalog() {
  state.catalog ??= await getJSON('content/catalog.json');
  return state.catalog;
}
// Everything a learner sees belongs to a pair: the language they speak and the
// one they learn. `ck()` is the key of the pair in use.
const ck = (s = store.get()) => courseKey(s.native, s.lang);

// Keep the active course available offline (also covers the first visit,
// before the service worker controls the page).
const keepOffline = (url) => {
  if ('caches' in window && !isNativeApp()) caches.open('runtime-v2').then((c) => c.match(url).then((hit) => hit || c.add(url))).catch(() => {});
};
async function loadCourse(native, target) {
  const key = courseKey(native, target);
  if (!state.courses.has(key)) {
    // A pair without sentence lessons has words (and letters) only.
    const url = sentenceCourse(state.catalog, native, target) ? courseUrl(native, target) : null;
    const course = makeCourse(state.catalog, native, target, url ? await getJSON(url) : null);
    state.courses.set(key, course);
    if (url) keepOffline(url);
    state.indexes.set(key, indexCourse(course));
  }
  return state.courses.get(key);
}
/** Letter course for this language. */
async function loadLetters(native, target) {
  const key = courseKey(native, target);
  if (state.letters.has(key)) return state.letters.get(key);
  const url = `content/letters/${target}.json`;
  const data = await getJSON(url);
  // Unchecked test letters stay hidden unless this is a test build.
  state.letters.set(key, data.testing && !TEST_LETTERS ? null : lettersFor(data, native));
  keepOffline(url);
  return state.letters.get(key);
}
/** The target's words with meanings from the learner's own word list. */
async function loadWords(native, target) {
  const key = courseKey(native, target);
  if (state.words.has(key)) return state.words.get(key);
  const urls = [target, native].map((c) => `content/words/${c}.json`);
  const [course, ...lists] = await Promise.all([loadCourse(native, target), ...urls.map(getJSON)]);
  state.words.set(key, composeWords(lists[0], lists[1], course));
  urls.forEach(keepOffline);
  return state.words.get(key);
}
/** Course, letters and words together, so Learn is drawn once (a later redraw
 * would cut off the script-writing moment). Letters never block the course. */
const loadAll = (native, target) => Promise.all([
  loadCourse(native, target),
  loadLetters(native, target).catch(() => null),
  // Without sentence lessons the words are the course, so they must load.
  loadWords(native, target).catch((err) => { if (!sentenceCourse(state.catalog, native, target)) throw err; return null; }),
]);
/** Load letters in the background and show them when they arrive. */
function wantLetters() {
  const { native, lang } = store.get();
  const key = ck();
  if (!state.letters.has(key)) loadLetters(native, lang).then((d) => (d || route() === 'letters') && !document.querySelector('.session') && ck() === key && ['learn', 'letters'].includes(route()) && render()).catch(() => {});
  return state.letters.get(key) ?? null;
}

async function loadInsights() {
  state.insights ??= await getJSON('content/insights.json');
  return state.insights;
}
const langMeta = (code) => state.catalog.languages.find((l) => l.code === code);
const progressOf = (code) => store.progress(code);
// Course index plus any sentences saved from Sparky for this course.
const indexFor = (key) => mergeCustomCards(state.indexes.get(key), progressOf(key));
/** Progress without sentences that have since been removed from the course. */
const liveProgress = (key) => {
  const p = progressOf(key);
  const { cards } = indexFor(key);
  return { ...p, cards: Object.fromEntries(Object.entries(p.cards).filter(([id]) => cards.has(id))) };
};

// ---------- Theme & fonts ----------
function applyTheme() {
  const pref = store.get().settings.theme;
  const dark = pref === 'dark' || (pref === 'system' && matchMedia('(prefers-color-scheme: dark)').matches);
  document.documentElement.dataset.theme = dark ? 'dark' : 'light';
  document.querySelector('meta[name=theme-color]')?.setAttribute('content', dark ? '#0f1220' : '#f3f5f8');
  applyLanguage(store.get().lang);
  // Android: icons in the status bar must contrast with the app's theme, which
  // can differ from the phone's. 'DARK' means light icons for a dark screen.
  const cap = globalThis.Capacitor;
  if (cap?.isNativePlatform?.()) (cap.Plugins?.SystemBars ?? cap.registerPlugin?.('SystemBars'))?.setStyle?.({ style: dark ? 'DARK' : 'LIGHT' })?.catch?.(() => {});
}
matchMedia('(prefers-color-scheme: dark)').addEventListener('change', applyTheme);

function applyLanguage(code) {
  const from = state.catalog && langMeta(store.get().native);
  if (from) setMeaningLang({ locale: from.locale, dir: from.dir });
  const root = document.documentElement.style;
  const fam = code ? SCRIPT_FONTS[code] : null;
  root.setProperty('--target-font', fam ? `${fam}, var(--font)` : 'var(--font)');
  // Each course carries its own accent (app/theme.js), AA-checked in both themes.
  // Before a course is chosen, the neutral French blue is used.
  const accent = accentFor(code ?? 'fr', document.documentElement.dataset.theme === 'dark');
  root.setProperty('--accent', accent);
  root.setProperty('--accent-soft', tint(accent, 0.12));
  root.setProperty('--accent-line', tint(accent, 0.3));
}

// ---------- Small pieces ----------
const todayXp = () => store.get().activity[dayKey()] ?? 0;

function speakerBtn(text, locale, { small = false, soft = false, slow = false, label } = {}) {
  const ok = canSpeak(locale);
  const btn = h(`button.speaker${small ? '.small' : ''}${soft || slow ? '.soft' : ''}`, {
    type: 'button',
    'aria-label': label ?? (slow ? 'Play slowly' : 'Play audio'),
    title: ok ? undefined : 'No voice for this language is installed on this device',
    disabled: !ok,
    onclick: () => speak(text, locale, { rate: slow ? 0.6 : store.get().settings.rate }),
  }, icon(slow ? 'slow' : 'sound', small ? 20 : 26));
  return btn;
}

function targetText(text, course, cls = 'text') {
  return h(`div.target.${cls}`, { lang: course.locale, dir: course.dir }, text);
}

/** Own names for both lists: nobody needs to read English to find theirs. */
function langTile(l, { pressed, note, onclick }) {
  return h('button.lang', { type: 'button', 'aria-pressed': String(pressed), onclick },
    h('span.f', { 'aria-hidden': 'true' }, l.flag),
    h('span.grow', {}, h('b', { lang: l.locale, dir: l.dir }, l.nativeName), l.nativeName === l.name ? null : h('small', {}, l.name), note ? h('small', { style: { display: 'block' } }, note) : null));
}
function courseNote(native, target) {
  const c = sentenceCourse(state.catalog, native, target);
  if (!c) return 'Words only';
  // Lessons can disappear when bad sentences are removed.
  const done = Math.min(c.lessons, new Set(store.get().courses[courseKey(native, target)]?.lessonsDone).size);
  return done ? `${done} of ${c.lessons} lessons` : `${c.lessons} lessons`;
}
const targetsFor = (native) => state.catalog.languages.filter((l) => l.code !== native);

/** Change the language you learn, the language you speak, or both. */
function langSheet(mode = 'learn') {
  const s = store.get();
  let native = s.native;
  const body = h('div.sheet-body');
  return modal((close) => {
    const draw = (m) => {
      const from = langMeta(native);
      body.replaceChildren(...(m === 'speak'
        ? [h('h2.sheet-title', {}, 'I speak'),
          h('div.lang-grid', {}, state.catalog.languages.map((l) => langTile(l, { pressed: l.code === native, onclick: () => { native = l.code; draw('learn'); } })))]
        : [h('h2.sheet-title', {}, 'I want to learn'),
          h('div.row.between.wrap', {}, h('span', {}, 'I speak: ', h('b', { lang: from.locale, dir: from.dir }, from.nativeName)),
            h('button.btn.ghost', { type: 'button', onclick: () => draw('speak') }, 'Change')),
          h('div.lang-grid', {}, targetsFor(native).map((l) => langTile(l, {
            pressed: native === s.native && l.code === s.lang,
            note: courseNote(native, l.code),
            onclick: (e) => {
              const dark = document.documentElement.dataset.theme === 'dark';
              sweep(e.currentTarget, tint(accentFor(l.code, dark), 0.18)).then(() => close({ native, lang: l.code }));
            },
          })))]));
      (body.querySelector('[aria-pressed="true"]') ?? body.querySelector('.lang')).focus({ preventScroll: true });
      if (m !== mode) announce(body.querySelector('.sheet-title').textContent);
      mode = m;
      revealOnView([...body.querySelectorAll('.lang b')]);
    };
    draw(mode);
    return body;
  }, { label: 'Choose languages' }).then((pick) => pick && switchCourse(pick.native, pick.lang));
}

// The newest choice wins, however slowly an older one loads.
let choosing = 0;
async function switchCourse(native, lang) {
  const mine = ++choosing;
  try {
    await loadAll(native, lang);
  } catch {
    if (mine !== choosing) return null;
    return toast('This course could not be loaded. Connect once and try again.');
  }
  // Superseded, or a session has started since: never change languages under it.
  if (mine !== choosing || document.querySelector('.session')) return null;
  store.update((s) => {
    Object.assign(s, { native, lang, nativeConfirmed: true });
    s.courses[courseKey(native, lang)] ??= emptyProgress();
    return s;
  });
  applyLanguage(lang);
  state.writeHero = lang;
  render();
}

// ---------- Shell ----------
const TABS = [
  { id: 'learn', label: 'Learn', icon: 'learn' },
  { id: 'review', label: 'Practice', icon: 'review' },
  { id: 'sparky', label: 'Sparky', icon: 'bolt' },
  { id: 'explore', label: 'Explore', icon: 'explore' },
  { id: 'me', label: 'Profile', icon: 'me' },
];
const route = () => (location.hash.replace(/^#\/?/, '') || 'learn').split('?')[0];

function shell(active, content) {
  const s = store.get();
  const meta = langMeta(s.lang);
  const st = streak(s.activity);
  const due = dueIds(liveProgress(ck())).length;
  const goal = s.settings.goal;
  const xp = todayXp();
  return h('div.app', {},
    h('header.topbar', {},
      h('a.brand', { href: '#/learn', 'aria-label': 'Spark Lingo home' }, h('span.brand-mark', {}, brandMark(30)), h('span', {}, 'Spark Lingo')),
      h('div.grow'),
      h('button.pill', { type: 'button', onclick: () => langSheet(), 'aria-label': `Learning ${meta.name}, speaking ${langMeta(s.native).name}. Change languages` },
        h('span', { 'aria-hidden': 'true' }, meta.flag), h('span', {}, meta.code.toUpperCase())),
      h(`span.pill.island${xp ? '' : '.cold'}`, { id: 'streak-pill', title: 'Day streak', 'aria-label': `${st} day streak` },
        h('span.flame', {}, icon('flame', 18)), h('span.num', {}, String(st)), h('span.island-note', { 'aria-hidden': 'true' })),
      h('span.pill', { title: "Today's goal", 'aria-label': `${xp} of ${goal} XP today` }, ring(xp / goal, 22, 4, ''), h('span.num', {}, `${xp}`)),
    ),
    h('main.view', { id: 'main', tabindex: '-1' }, content),
    h('nav.tabbar', { 'aria-label': 'Main' },
      TABS.map((t) => h('a.tab', { href: `#/${t.id}`, 'aria-current': t.id === active ? 'page' : null },
        icon(t.icon, 24), h('span', {}, t.label),
        t.id === 'review' && due ? h('span.badge', { 'aria-label': `${due} due` }, String(due > 99 ? '99+' : due)) : null)),
    ),
  );
}

// ---------- Learn ----------
function learnView() {
  const s = store.get();
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const progress = progressOf(ck());
  const meta = langMeta(s.lang);
  const next = nextLesson(index, progress);
  const due = dueIds(liveProgress(ck())).length;
  const learned = Object.values(progress.cards).filter((c) => c.state !== 'new').length;
  const done = new Set(progress.lessonsDone);
  const xp = todayXp();

  const nextUnit = next ? course.units[next.unitIndex] : null;
  // Play the writing moment once, after a course change, when Learn is visible.
  const writing = state.writeHero === s.lang && !document.querySelector('.session');
  if (writing) {
    state.writeHero = null;
    requestAnimationFrame(() => {
      const svg = document.querySelector('.hero-ink.writing');
      if (svg) (document.fonts?.ready ?? Promise.resolve()).then(() => writeScript(svg));
    });
  }
  const preview = next ? index.cards.get(next.cards[0]) : null;
  const hero = h('section.hero.stack', { 'aria-labelledby': 'hero-title' },
    h('div.stack-sm', {},
      h('div.hero-head', {}, heroInk(SCRIPT_NAME[meta.code] ?? meta.nativeName, meta, writing), h('h1', { id: 'hero-title' }, meta.name)),
      h('p.lede', { style: { margin: 0 } }, !course.units.length
        ? ['Words only for now. There are too few direct translations between ', h('span', meaningAttrs(), langMeta(s.native).nativeName), ` and ${meta.name} for sentence lessons.`]
        : next ? `Next up in ${nextUnit.title}, lesson ${next.index + 1} of ${nextUnit.lessons.length}:` : 'Every lesson finished. Reviews keep it fresh.'),
    ),
    preview
      ? h('div.next-up', {},
          targetText(preview.t, course),
          meaningText('span.gloss', preview.g),
        )
      : null,
    todayLine(streak(s.activity), learned, xp, s.settings.goal),
    !course.units.length ? wordsCta() : next
      ? h('div.stack-sm', {},
          h('button.btn.primary.big.block', { type: 'button', onclick: () => startLesson() }, progress.lessonsDone.length ? 'Continue learning' : 'Start your first lesson'),
          due ? h('button.btn.ghost.block', { type: 'button', onclick: () => startReview() }, `Review ${due} due ${due === 1 ? 'sentence' : 'sentences'} first`) : null,
        )
      : h('button.btn.primary.big.block', { type: 'button', disabled: !due, onclick: () => startReview() }, due ? `Review ${due} sentences` : 'Nothing due right now'),
  );

  const units = course.units.map((u, ui) => {
    const lessons = index.lessons.filter((l) => l.unitIndex === ui);
    const doneN = lessons.filter((l) => done.has(l.id)).length;
    return h('section.card.unit', { 'aria-labelledby': `u-${u.id}` },
      h('div.unit-head', {},
        h('div.unit-icon', { 'aria-hidden': 'true' }, icon(unitIcon(u.id), 24)),
        h('div.grow.stack-sm', {},
          h('h2.card-title', { id: `u-${u.id}` }, u.title),
          h('div.unit-bar', { role: 'progressbar', 'aria-valuemin': 0, 'aria-valuemax': lessons.length, 'aria-valuenow': doneN, 'aria-label': `${doneN} of ${lessons.length} lessons done` },
            h('i', { style: { transform: `scaleX(${doneN / lessons.length})` } })),
        ),
        h('span.tiny.faint.num', {}, `${doneN}/${lessons.length}`),
      ),
      h('div.lessons', {},
        lessons.map((l) => {
          const isCur = next && next.id === l.id;
          const isDone = done.has(l.id) && !isCur;
          const label = `Lesson ${l.index + 1}${isDone ? ', completed. Practise again' : isCur ? ', start' : ', locked'}`;
          return h(`button.node${isDone ? '.done' : isCur ? '.current' : '.locked'}`, {
            type: 'button',
            'aria-label': label,
            'aria-disabled': !isDone && !isCur ? 'true' : null,
            onclick: () => (isCur ? startLesson() : isDone ? startPractice(l) : toast('Finish the lessons before this one first.')),
          }, isDone ? icon('check', 22) : isCur ? icon('star', 22) : icon('lockclosed', 16));
        }),
      ),
    );
  });

  return [
    h('div.stack', {}, confirmNative(), hero, wordsCard(), lettersCard(), ...(course.units.length ? [h('h2.section-title', {}, 'Your path'), ...units, sourceNote(course)] : [])),
  ];
}

/** Words-only pairs start with vocabulary. */
function wordsCta() {
  const words = state.words.get(ck());
  const group = words && nextWordGroup(words, progressOf(ck()));
  return h('button.btn.primary.big.block', { type: 'button', disabled: !words, onclick: () => (group ? startWords(group) : (location.hash = '#/words')) }, group ? `Learn words: ${group.title}` : 'See all words');
}

/** Learners from before pairs existed never told us what they speak. */
function confirmNative() {
  const s = store.get();
  if (s.nativeConfirmed) return null;
  const from = langMeta(s.native);
  return h('section.card.stack', { 'aria-labelledby': 'native-title' },
    h('h2.card-title', { id: 'native-title' }, 'Which language do you speak?'),
    h('p.muted', { style: { margin: 0 } }, 'Until now this course used ', h('b', { lang: from.locale, dir: from.dir }, from.nativeName), '. You can learn from your own language instead. Your progress is kept.'),
    h('div.row.wrap', {},
      h('button.btn.ghost', { type: 'button', onclick: () => { store.update((x) => ((x.nativeConfirmed = true), x)); render(); } }, 'Keep', h('span', { lang: from.locale }, from.nativeName)),
      h('button.btn.ghost', { type: 'button', onclick: () => langSheet('speak') }, 'Choose another')));
}

// ---------- Vocabulary ----------
function wordsCard() {
  const s = store.get();
  const words = state.words.get(ck());
  if (!words) return null;
  return wordsSummary({ words, progress: progressOf(ck()), onOpen: () => (location.hash = '#/words'), onContinue: startWords, onReview: () => startWords(null) });
}

function wordsView() {
  const s = store.get();
  const course = state.courses.get(ck());
  const words = state.words.get(ck());
  if (!words) return h('section.card.stack', {}, h('h1.card-title', {}, 'Vocabulary'), h('p.muted', {}, 'The word list could not be loaded. Connect once and try again.'), h('a.btn.ghost', { href: '#/learn' }, 'Back to Learn'));
  return wordsPage({ words, course, progress: progressOf(ck()), canSpeak: canSpeak(course.locale), speak: (t) => speak(t, course.locale, { rate: s.settings.rate }), onGroup: startWords, onReview: () => startWords(null) });
}

function startWords(group) {
  const s = store.get();
  const course = state.courses.get(ck());
  const words = state.words.get(ck());
  const session = buildWordSession({ words, progress: progressOf(ck()), group, caps: caps(course) });
  if (!session) return toast('No words are due.');
  runSession({ ...session, words }, course, wordIndex(words));
}

// ---------- Letters ----------
function lettersCard() {
  const s = store.get();
  const letters = wantLetters();
  if (!letters) return null;
  return lettersSummary({ letters, progress: progressOf(ck()), onOpen: () => (location.hash = '#/letters'), onContinue: startLetters, onReview: () => startLetters(null) });
}

function lettersView() {
  const s = store.get();
  const course = state.courses.get(ck());
  const letters = wantLetters();
  if (!letters) return h('section.card.stack', {}, h('h1.card-title', {}, 'Letters'), h('p.muted', {}, state.letters.has(ck()) ? 'These letters are waiting for a native speaker to check them.' : 'Loading…'), h('a.btn.ghost', { href: '#/learn' }, 'Back to Learn'));
  return lettersPage({ letters, course, progress: progressOf(ck()), canSpeak: canSpeak(course.locale), speak: (t) => speak(t, course.locale, { rate: s.settings.rate }), onGroup: startLetters, onReview: () => startLetters(null) });
}

function startLetters(group) {
  const s = store.get();
  const course = state.courses.get(ck());
  const letters = state.letters.get(ck());
  const session = buildLetterSession({ letters, progress: progressOf(ck()), group, caps: caps(course) });
  if (!session) return toast('No letters are due.');
  runSession({ ...session, letters, newLetters: group ? group.items.map((i) => i.l) : [] }, course, letterIndex(letters));
}

// Generous size of a script's letters, in em, until the real font is measured.
const INK = { asc: 1, desc: 0.25, width: 5 };

/**
 * Place the script by its real letters. Scripts differ a lot (Thai and Hindi
 * stack marks above), and so do device fonts, so this measures instead of
 * guessing. It sets em values, so they hold at any size.
 */
function fitInk(svg) {
  requestAnimationFrame(() => (document.fonts?.ready ?? Promise.resolve()).then(() => {
    const head = svg.closest('.hero-head');
    const texts = [...svg.querySelectorAll('text')];
    const cs = head && getComputedStyle(texts[0]);
    const c = cs && document.createElement('canvas').getContext('2d');
    if (!c) return;
    c.font = `${cs.fontWeight} 100px ${cs.fontFamily}`;
    c.direction = texts[0].getAttribute('direction');
    const m = c.measureText(texts[0].textContent);
    if (!m.width || m.actualBoundingBoxAscent == null) return;
    const asc = m.actualBoundingBoxAscent / 100 + 0.02;
    texts.forEach((t) => t.setAttribute('y', `${asc}em`));
    head.style.setProperty('--ink-h', String(asc + Math.max(0, m.actualBoundingBoxDescent / 100) + 0.02));
    head.style.setProperty('--ink-w', String(m.width / 100 + 0.1));
  }));
}

/** The course name in its own script, drawn as SVG so it can write itself. */
function heroInk(text, meta, writing) {
  const NS = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(NS, 'svg');
  svg.setAttribute('class', `hero-ink${writing ? ' writing' : ''}`);
  svg.setAttribute('aria-hidden', 'true');
  svg.setAttribute('width', '1');
  svg.setAttribute('height', '1');
  svg.setAttribute('overflow', 'visible');
  for (const cls of ['ink-fill', 'ink-stroke']) {
    const t = document.createElementNS(NS, 'text');
    t.setAttribute('class', cls);
    t.setAttribute('x', '1');
    t.setAttribute('y', `${INK.asc}em`);
    // Anchor at the hero's right edge in either reading direction.
    t.setAttribute('text-anchor', meta.dir === 'rtl' ? 'start' : 'end');
    t.setAttribute('direction', meta.dir === 'rtl' ? 'rtl' : 'ltr');
    t.setAttribute('lang', meta.locale);
    t.textContent = text;
    svg.append(t);
  }
  fitInk(svg);
  return h('div.hero-script', {}, svg);
}

/**
 * One quiet line of real progress in the hero. Nothing is shown to a brand-new
 * learner: three zeros are not information.
 */
function todayLine(days, learned, xp, goal) {
  if (!days && !learned && !xp) return null;
  const parts = [`Today: ${xp} of ${goal} XP.`];
  if (learned) parts.push(`${learned} ${learned === 1 ? 'sentence' : 'sentences'} learned.`);
  if (days) parts.push(`${days}\u2011day streak.`); // non-breaking hyphen
  return h('p.today.small', {}, parts.join(' '));
}

function sourceNote(course) {
  return h('p.tiny.faint', {},
    'Sentences: ', h('a', { href: course.source.url, target: '_blank', rel: 'noopener' }, course.source.name),
    ' contributors, ', h('a', { href: course.source.licenseUrl, target: '_blank', rel: 'noopener' }, course.source.license),
    '. Filtered for beginners and ordered by difficulty by Spark Lingo.');
}

// ---------- Sparky ----------
function sparkyTab() {
  const s = store.get();
  const course = state.courses.get(ck());
  return sparkyView({
    store,
    course,
    index: indexFor(ck()),
    progress: () => progressOf(ck()),
    speakDevice: (text) => speak(text, course.locale, { rate: store.get().settings.rate }),
    onSaveCard: (card) => {
      let added = false;
      store.update((st) => {
        const r = addCustomCard(st.courses[ck()] ?? emptyProgress(), s.lang, card);
        added = r.added;
        st.courses[ck()] = r.progress;
        return st;
      });
      if (!added) toast('Already in your reviews.');
      else updateReviewBadge();
      return added;
    },
  });
}

/** Refresh the Review tab's due badge without re-rendering the page. */
function updateReviewBadge() {
  const tab = document.querySelector('.tab[href="#/review"]');
  if (!tab) return;
  const due = dueIds(liveProgress(ck())).length;
  tab.querySelector('.badge')?.remove();
  if (due) tab.append(h('span.badge', { 'aria-label': `${due} due` }, String(due > 99 ? '99+' : due)));
}

// ---------- Review ----------
function reviewView() {
  const s = store.get();
  const progress = progressOf(ck());
  const due = dueIds(liveProgress(ck())).length;
  const { counts, forecast } = deckStats(liveProgress(ck()));
  const max = Math.max(1, ...forecast);
  const days = forecast.map((n, i) => {
    const d = new Date();
    d.setDate(d.getDate() + i);
    return { n, today: i === 0, label: d.toLocaleDateString('en', { weekday: 'short' }), date: d.getDate(), full: d.toLocaleDateString('en', { weekday: 'long', day: 'numeric', month: 'long' }) };
  });
  return h('div.stack', {},
    due
      ? h('section.hero.stack', {},
        h('h1', {}, `${due} ${due === 1 ? 'sentence is' : 'sentences are'} ready`),
        h('p.muted', {}, 'These are the sentences you are most likely to forget right now. Reviewing them today locks them in for longer.'),
        h('button.btn.primary.big.block', { type: 'button', onclick: () => startReview() }, 'Start review'))
      : h('h1.sr-only', {}, 'Practice'),
    practiceCard(progress),
    due ? null : h('p.small.muted', { style: { margin: 0 } }, counts.learning + counts.young + counts.mature ? 'No reviews are due today.' : 'Reviews of sentences from your lessons will appear here when they are due.'),
    h('section.card.stack', { 'aria-labelledby': 'mem-title' },
      h('h2.card-title', { id: 'mem-title' }, 'Your memory'),
      h('div.legend', {},
        [['learning', 'Learning'], ['young', 'Young'], ['mature', 'Mature'], ['new', 'Not started']].map(([k, label]) =>
          h('div', {}, h('b', {}, String(k === 'new' ? Math.max(0, indexFor(ck()).cards.size - (counts.learning + counts.young + counts.mature)) : counts[k])), h('span.tiny.faint', {}, label))),
      ),
      h('p.tiny.faint', {}, 'Young: remembered for under 3 weeks. Mature: stable for 3 weeks or more.'),
    ),
    h('section.card.stack', { 'aria-labelledby': 'fc-title' },
      h('h2.card-title', { id: 'fc-title' }, 'Reviews in the next 7 days'),
      h('p.small.muted', { style: { margin: 0 } }, `Today is ${days[0].full}.`),
      h('div.bars', { role: 'list' },
        days.map((d) => h(`div.bar${d.today ? '.today' : ''}`, { role: 'listitem', 'aria-label': `${d.today ? 'Today, ' : ''}${d.full}: ${d.n} reviews` },
          h('b', {}, String(d.n)), h('i', { style: { height: `${(d.n / max) * 80}px` } }), h('small', {}, d.label, h('br'), h('span.num', {}, String(d.date)))))),
    ),
    h('section.notice', {}, icon('info', 18),
      h('span', {}, 'Spark schedules reviews with FSRS, an open-source memory model. It aims for a 90% chance you still remember each sentence when it comes back. Every number here comes from your own answers on this device.')),
  );
}

const SKILL_ICON = { read: 'book', listen: 'sound', write: 'pencil', speak: 'mic' };
const deviceCaps = (course) => ({ tts: canSpeak(course.locale), recorder: canRecord() });

/** Practise one skill, or the sentences missed before. */
function practiceCard(progress) {
  const s = store.get();
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const missed = mistakeIds(progress, index).length;
  const dev = deviceCaps(course);
  const pairWhy = course.units.length ? null : 'No sentences for this pair yet';
  return h('section.card.stack', { 'aria-labelledby': 'skill-title' },
    h('h2.card-title', { id: 'skill-title' }, 'Practise a skill'),
    h('p.muted', { style: { margin: 0 } }, 'Separate from lessons. Start any skill whenever you like.'),
    h('div.skill-grid', {},
      SKILLS.map((k) => {
        const why = pairWhy ?? unavailable(k, dev);
        return h('button.lang.skill', { type: 'button', disabled: !!why, onclick: () => pickActivity(k) },
          h('span.skill-icon', {}, icon(SKILL_ICON[k], 24)),
          h('span', {}, h('b', {}, SKILL_LABEL[k]), h('small', {}, why ?? activitiesFor(k, course.code).map((a) => a.title).join(', '))));
      })),
    missed ? h('button.btn.ghost.block', { type: 'button', onclick: () => startSkill('mistakes') }, `Try ${missed} missed ${missed === 1 ? 'sentence' : 'sentences'} again`) : null,
    h('div.setting', {}, h('span.lbl', {}, 'Session length'),
      seg([{ value: 'short', label: 'Short' }, { value: 'normal', label: 'Normal' }], s.settings.practiceLength ?? 'short', (v) => setSetting('practiceLength', v), 'Session length')),
    h('p.tiny.faint', { style: { margin: 0 } }, 'Uses your weakest sentences first, and new ones when you have few. Review dates and learned sentences never change.'),
  );
}

/** Choose what to do in a skill. */
function pickActivity(skill) {
  const code = store.get().lang;
  modal((close) => h('div.sheet-body', {},
    h('h2.sheet-title', {}, SKILL_LABEL[skill]),
    h('div.stack-sm', {}, activitiesFor(skill, code).map((a) => h('button.choice', { type: 'button', onclick: () => close(a.id) }, h('span.skill-icon', {}, icon(SKILL_ICON[skill], 22)), h('span', {}, h('b', {}, a.title), h('span.small.muted', {}, a.note))))),
    h('button.btn.primary.big.block', { type: 'button', onclick: () => close('mix') }, 'Mix them all')), { label: `${SKILL_LABEL[skill]} practice` })
    .then((a) => a && startSkill(skill, a));
}

function startSkill(skill, activity = 'mix') {
  const s = store.get();
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const session = buildPractice({ course, index, progress: progressOf(ck()), skill, activity, length: s.settings.practiceLength ?? 'short', caps: { ...caps(course), ...deviceCaps(course) } });
  if (!session) return toast('Nothing to practise here yet.');
  runSession(session, course, index);
}

/** First tries per skill for the current course: counts first, no invented level. */
function skillCard(progress, course) {
  return h('section.card.stack', { 'aria-labelledby': 'skills-title' },
    h('h2.card-title', { id: 'skills-title' }, `Your skills in ${course.name}`),
    h('div.stack-sm', {},
      SKILLS.map((k) => {
        const { n, ok, last, percent } = skillSummary(progress.skills?.[k]);
        const tries = `${n} first ${n === 1 ? 'try' : 'tries'}`;
        const right = k === 'speak' ? 'you rated close' : 'right';
        return h('div.skill-row', {},
          h('b', {}, SKILL_LABEL[k]),
          h('span.small.muted.num', {}, !n ? 'Not practised yet' : percent == null ? `${tries} so far` : `${ok} of ${tries} ${right} (${percent}%)`),
          last ? h('span.tiny.faint', {}, `Last: ${new Date(last).toLocaleDateString(undefined, { day: 'numeric', month: 'short' })}`) : null);
      })),
    h('p.tiny.faint', { style: { margin: 0 } }, `Counts first tries in Practice. Lessons no longer add to these numbers. Percentages appear after ${MIN_TRIES} tries. Speaking is your own rating.`),
  );
}

// ---------- Explore ----------
function exploreView() {
  const s = store.get();
  const course = state.courses.get(ck());
  const meta = langMeta(s.lang);
  const data = state.insights?.languages?.[s.lang];
  if (!data) return h('div.skeleton');
  const reg = (r) => h('div.register', {},
    h('div.row', {}, h('div.grow.stack-sm', {}, targetText(r.text, course), r.roman ? h('span.roman', {}, r.roman) : null), speakerBtn(r.text, course.locale, { small: true })),
    h('span.muted', {}, r.meaning),
    h('span.label', {}, r.label),
  );
  return h('div.stack', {},
    h('section.hero.stack', {},
      h('h1', {}, `How ${meta.name} really works`),
      h('p.muted', {}, 'Short, hand-written guides to the parts textbooks skip: how people actually talk, how words are built, and the habits behind the language.'),
    ),
    h('section.card.stack', { 'aria-labelledby': 'reg-title' },
      h('h2.card-title', { id: 'reg-title' }, 'Two ways to say it'),
      reg(data.registers.formal), reg(data.registers.casual),
      h('p.muted', {}, data.registers.note),
    ),
    h('section.card.stack', { 'aria-labelledby': 'fam-title' },
      h('h2.card-title', { id: 'fam-title' }, `One root, many words: “${data.family.gloss}”`),
      h('div', {}, h('span.root-chip.target', { lang: course.locale, dir: course.dir }, data.family.root, data.family.roman ? h('small', { style: { fontSize: '0.9rem', fontWeight: 600 } }, data.family.roman) : null)),
      h('div.family', {},
        data.family.words.map((w) => h('button.w', { type: 'button', onclick: () => speak(w.w, course.locale, { rate: store.get().settings.rate }), 'aria-label': `${w.w}, ${w.m}. Play` },
          h('b', { lang: course.locale, dir: course.dir }, w.w), w.r ? h('span.tiny.faint', {}, w.r) : null, h('span.small.muted', {}, w.m)))),
      h('p.muted', {}, data.family.note),
    ),
    h('section.card.stack', { 'aria-labelledby': 'cul-title' },
      h('h2.card-title', { id: 'cul-title' }, 'Good to know'),
      h('ul.stack-sm', { style: { margin: 0, paddingLeft: '20px' } }, data.culture.map((c) => h('li', {}, c))),
    ),
    h('section.notice', {}, icon('info', 18), h('span', {}, state.insights.statusNote)),
  );
}

// ---------- Profile & settings ----------
function seg(options, value, onPick, label) {
  return h('div.seg', { role: 'group', 'aria-label': label },
    options.map((o) => h('button', { type: 'button', 'aria-pressed': String(o.value === value), onclick: () => onPick(o.value) }, o.label)));
}
function setSetting(k, v) {
  store.update((s) => ((s.settings[k] = v), s));
  if (k === 'theme') applyTheme();
  render();
}

function meView() {
  const s = store.get();
  const started = Object.entries(s.courses)
    .filter(([, p]) => p.lessonsDone.length || Object.keys(p.words).length)
    .map(([key, p]) => ({ key, p, ...parseKey(key) }))
    .filter((c) => langMeta(c.target) && langMeta(c.native));
  const totalXp = Object.values(s.activity).reduce((a, b) => a + b, 0);
  const activeDays = Object.keys(s.activity).length;
  const fileInput = h('input', { type: 'file', accept: 'application/json', hidden: true, onchange: async (e) => {
    const f = e.target.files[0];
    if (!f) return;
    try {
      store.importJSON(await f.text());
      toast('Progress restored.');
      boot();
    } catch (err) {
      toast(err.message);
    }
  } });

  return h('div.stack', {},
    h('section.hero.stack', {},
      h('h1', {}, 'Your learning'),
      h('div.stats', {},
        h('div.stat', {}, h('b', {}, String(totalXp)), h('span', {}, 'total XP')),
        h('div.stat', {}, h('b', {}, String(activeDays)), h('span', {}, 'days practised')),
        h('div.stat', {}, h('b', {}, String(streak(s.activity))), h('span', {}, 'day streak')),
      ),
      h('p.tiny.faint', {}, 'Lessons need no account: your progress is stored only on this device. Export a backup to move it. Only Sparky, the optional AI partner, uses an account.'),
    ),
    skillCard(progressOf(ck()), state.courses.get(ck())),
    started.some((c) => c.key !== ck()) ? h('section.card.stack', {},
      h('h2.card-title', {}, 'Your courses'),
      h('div.lang-grid', {}, started.map((c) => langTile(langMeta(c.target), {
        pressed: c.key === ck(), note: `from ${langMeta(c.native).nativeName}, ${courseNote(c.native, c.target)}`, onclick: () => switchCourse(c.native, c.target),
      }))),
    ) : null,
    sparkySettings(render),
    h('section.card', { 'aria-labelledby': 'set-title' },
      h('h2.card-title', { id: 'set-title' }, 'Settings'),
      h('div.setting', {}, h('div', {}, h('span.lbl', {}, 'I speak'), h('small', { lang: langMeta(s.native).locale }, langMeta(s.native).nativeName)),
        h('button.btn.ghost', { type: 'button', onclick: () => langSheet('speak') }, 'Change')),
      h('div.setting', {}, h('div', {}, h('span.lbl', {}, 'Daily goal'), h('small', {}, GOALS.find((g) => g.xp === s.settings.goal)?.note ?? '')),
        seg(GOALS.map((g) => ({ value: g.xp, label: g.label })), s.settings.goal, (v) => setSetting('goal', v), 'Daily goal')),
      h('div.setting', {}, h('span.lbl', {}, 'Appearance'),
        seg([{ value: 'system', label: 'Auto' }, { value: 'light', label: 'Light' }, { value: 'dark', label: 'Dark' }], s.settings.theme, (v) => setSetting('theme', v), 'Appearance')),
      h('div.setting', {}, h('label', { for: 'rate' }, 'Speech speed', h('small', {}, `${Math.round(s.settings.rate * 100)}% of normal`)),
        h('input', { id: 'rate', type: 'range', min: '0.5', max: '1.2', step: '0.05', value: String(s.settings.rate), onchange: (e) => setSetting('rate', Number(e.target.value)) })),
      h('div.setting', {}, h('label', { for: 'hap' }, 'Vibration', h('small', {}, 'A short tap on the microphone and on correct answers, where the device supports it.')),
        h('input.switch', { id: 'hap', type: 'checkbox', role: 'switch', checked: s.settings.haptics !== false, onchange: (e) => setSetting('haptics', e.target.checked) })),
      h('div.setting', {}, h('label', { for: 'spv' }, "Read Sparky's replies aloud"),
        h('input.switch', { id: 'spv', type: 'checkbox', role: 'switch', checked: s.settings.sparkyVoice !== false, onchange: (e) => setSetting('sparkyVoice', e.target.checked) })),
      h('div.setting', {}, h('label', { for: 'sfx' }, 'Sound effects'),
        h('input.switch', { id: 'sfx', type: 'checkbox', role: 'switch', checked: s.settings.sfx, onchange: (e) => setSetting('sfx', e.target.checked) })),
      h('div.setting', {}, h('label', { for: 'spk' }, 'Speaking practice',
        h('small', {}, canListen() ? "Adds a 'Say it' button after new sentences. Your browser's speech service (e.g. Google or Apple) processes the audio." : 'Not supported in this browser.')),
        h('input.switch', { id: 'spk', type: 'checkbox', role: 'switch', checked: s.settings.speaking && canListen(), disabled: !canListen(), onchange: (e) => setSetting('speaking', e.target.checked) })),
    ),
    h('section.card.stack', { 'aria-labelledby': 'data-title' },
      h('h2.card-title', { id: 'data-title' }, 'Your data'),
      h('div.row.wrap', {},
        h('button.btn.ghost', { type: 'button', onclick: exportData }, 'Export backup'),
        h('button.btn.ghost', { type: 'button', onclick: () => (isNativeApp() ? restoreFromPaste(fileInput) : fileInput.click()) }, 'Restore backup'),
        h('button.btn.ghost', { type: 'button', style: { color: 'var(--bad)' }, onclick: resetData }, 'Erase everything'),
        fileInput,
      ),
      (s.flags?.length ?? 0) ? h('p.tiny.faint', {}, `${s.flags.length} sentence${s.flags.length === 1 ? '' : 's'} flagged for review. Flags are included in your backup file.`) : null,
    ),
    h('section.card.stack', { 'aria-labelledby': 'about-title' },
      h('h2.card-title', { id: 'about-title' }, 'About & sources'),
      h('p.small.muted', {}, 'Course sentences come from ', h('a', { href: 'https://tatoeba.org', target: '_blank', rel: 'noopener' }, 'Tatoeba'),
        ', a collection of sentences and translations written by volunteers, licensed ', h('a', { href: 'https://creativecommons.org/licenses/by/2.0/fr/', target: '_blank', rel: 'noopener' }, 'CC BY 2.0 FR'),
        '. Spark Lingo removes unsafe or wrong-script sentences, removes duplicates and orders the rest by difficulty. Audio uses the voices installed on your device. The Explore guides are written by our editors and are still awaiting native-speaker review.'),
      h('nav.footer-links', { 'aria-label': 'Legal' },
        h('a', { href: 'legal/privacy.html' }, 'Privacy'), h('a', { href: 'legal/terms.html' }, 'Terms'),
        h('a', { href: 'legal/ai-notice.html' }, 'Sparky AI notice'), h('a', { href: 'legal/voice-notice.html' }, 'Voice & speech'), h('a', { href: 'legal/data-export.html' }, 'Your data'), h('a', { href: 'legal/credits.html' }, 'Credits & licences'), h('a', { href: 'legal/account-deletion.html' }, 'Deletion')),
    ),
  );
}

const isNativeApp = () => !!window.Capacitor?.isNativePlatform?.();

async function exportData() {
  if (isNativeApp()) {
    // The Android WebView cannot save downloads; hand the backup over via the clipboard.
    try {
      await navigator.clipboard.writeText(store.exportJSON());
      toast('Backup copied. Paste it into a note or email to keep it safe.', 4000);
    } catch {
      toast('Could not copy the backup on this device.');
    }
    return;
  }
  const blob = new Blob([store.exportJSON()], { type: 'application/json' });
  const a = h('a', { href: URL.createObjectURL(blob), download: `spark-lingo-backup-${dayKey()}.json` });
  document.body.append(a);
  a.click();
  setTimeout(() => (URL.revokeObjectURL(a.href), a.remove()), 1000);
}
function restoreFromPaste(fileInput) {
  const area = h('textarea.type-input', { 'aria-label': 'Backup text', placeholder: 'Paste your Spark Lingo backup here', spellcheck: 'false' });
  modal((close) =>
    h('div.sheet-body', {},
      h('h2.sheet-title', { text: 'Restore backup' }),
      area,
      h('div.row.end.wrap', {},
        h('button.btn.ghost', { type: 'button', onclick: () => (close(), fileInput.click()) }, 'Choose file'),
        h('button.btn.primary', { type: 'button', onclick: () => {
          try {
            store.importJSON(area.value);
            close();
            toast('Progress restored.');
            boot();
          } catch (err) {
            toast(err instanceof SyntaxError ? 'That text is not a Spark Lingo backup.' : err.message);
          }
        } }, 'Restore'),
      ),
    ), { label: 'Restore backup' });
}

async function resetData() {
  if (await confirmDialog('Erase all progress?', 'This deletes every course, streak and setting stored in this browser. It cannot be undone unless you have a backup.', 'Erase', true)) {
    choosing += 1; // a course still loading must not write into the erased save
    store.reset();
    location.hash = '';
    boot();
  }
}

// ---------- Onboarding ----------
function onboarding(step = 0, picked = { native: null, lang: null, goal: 50 }) {
  const steps = h('div.steps', { 'aria-hidden': 'true' }, [0, 1, 2, 3].map((i) => h(`i${i <= step ? '.on' : ''}`)));
  let body;
  if (step === 0) {
    body = [
      h('div.brand', {}, h('span.brand-mark', {}, brandMark(30)), 'Spark Lingo'),
      h('div.script-strip', { 'aria-hidden': 'true' }, state.catalog.languages.map((l) => h('span', { lang: l.locale }, SCRIPT_NAME[l.code] ?? l.nativeName))),
      h('h1', {}, 'Learn a language from the way people really speak.'),
      h('p.lead', {}, 'Short daily lessons built from real sentences, and a memory model that brings each one back just before you forget it.'),
      h('div.promise', {},
        [['conversation', 'Real sentences, not robot phrases', 'Thousands of everyday sentences from the Tatoeba community, filtered and ordered for beginners.'],
          ['memory', 'Remember what you learn', 'Spark uses FSRS, the modern spaced-repetition model, to time every review.'],
          ['explore', 'See how it really works', 'Formal vs. casual speech, word families and culture notes for each language.'],
          ['lockclosed', 'Private by default', 'No sign-up. Your progress stays on your device.']].map(([ic, t, d]) =>
          h('div', {}, h('span.dot', { 'aria-hidden': 'true' }, icon(ic, 20)), h('span', {}, h('b', {}, t), h('br'), h('span.muted.small', {}, d))))),
      h('div.sticky-cta', {}, h('button.btn.primary.big.block', { type: 'button', onclick: () => mount(onboarding(1, picked)) }, 'Get started')),
    ];
  } else if (step === 1) {
    body = [
      h('h1', {}, 'I speak'),
      h('p.lead', {}, 'Meanings are shown in this language.'),
      h('div.lang-grid', {}, state.catalog.languages.map((l) => langTile(l, { pressed: picked.native === l.code, onclick: () => mount(onboarding(2, { ...picked, native: l.code })) }))),
    ];
  } else if (step === 2) {
    body = [
      h('h1', {}, 'I want to learn'),
      h('div.lang-grid', {}, targetsFor(picked.native).map((l) => langTile(l, { pressed: picked.lang === l.code, note: courseNote(picked.native, l.code), onclick: () => mount(onboarding(3, { ...picked, lang: l.code })) }))),
      h('button.btn.ghost.block', { type: 'button', onclick: () => mount(onboarding(1, picked)) }, 'Back'),
    ];
  } else {
    const meta = langMeta(picked.lang);
    body = [
      h('h1', {}, 'Pick a daily goal'),
      h('p.lead', {}, `Little and often beats cramming. You can change this any time.`),
      h('div.choice-grid', { role: 'radiogroup', 'aria-label': 'Daily goal' },
        GOALS.map((g) => h('button.choice', { type: 'button', role: 'radio', 'aria-checked': String(picked.goal === g.xp), 'aria-pressed': String(picked.goal === g.xp), onclick: () => mount(onboarding(3, { ...picked, goal: g.xp })) },
          h('span.grow', {}, h('b', {}, g.label), h('span.small.muted', {}, g.note)), h('span.faint.small', {}, `${g.xp} XP`)))),
      h('div.sticky-cta.stack-sm', {},
        h('button.btn.primary.big.block', { type: 'button', onclick: () => finishOnboarding(picked) }, `Start learning ${meta.name}`),
        h('button.btn.ghost.block', { type: 'button', onclick: () => mount(onboarding(2, picked)) }, 'Back'),
      ),
    ];
  }
  const view = h('div.onboard', {}, step ? steps : null, ...body);
  if (step === 1 || step === 2) requestAnimationFrame(() => revealOnView([...view.querySelectorAll('.lang b')]));
  return view;
}

async function finishOnboarding({ native, lang, goal }) {
  const mine = ++choosing;
  try {
    await loadAll(native, lang);
  } catch {
    if (mine !== choosing) return null;
    return toast('This course could not be loaded. Check your connection and try again.');
  }
  if (mine !== choosing || store.get().onboarded) return null;
  store.update((s) => {
    Object.assign(s, { onboarded: true, native, nativeConfirmed: true, lang });
    s.settings.goal = goal;
    s.courses[courseKey(native, lang)] ??= emptyProgress();
    return s;
  });
  applyLanguage(lang);
  location.hash = '#/learn';
  render();
  const words = state.words.get(ck());
  if (state.courses.get(ck()).units.length) startLesson();
  else if (words) startWords(nextWordGroup(words, progressOf(ck())));
  // The course name writes itself the first time the learner lands on Learn.
  state.writeHero = lang;
}

// ---------- Sessions ----------
function caps(course) {
  return { tts: canSpeak(course.locale), typing: LATIN_TYPING.has(course.code) };
}

function startLesson() {
  const s = store.get();
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const session = buildSession({ course, index, progress: progressOf(ck()), mode: 'lesson', caps: caps(course) });
  if (!session) return toast('Course complete. Try a review!');
  runSession(session, course, index);
}

function startReview() {
  const s = store.get();
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const session = buildSession({ course, index, progress: progressOf(ck()), mode: 'review', caps: caps(course) });
  if (!session) return toast('Nothing to review right now.');
  runSession(session, course, index);
}

function startPractice(lesson) {
  const s = store.get();
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const progress = progressOf(ck());
  const rand = rng(Date.now());
  const c = caps(course);
  const ids = shuffle(lesson.cards, rand);
  const session = { mode: 'practice', lessonId: null, code: course.code, items: ids.map((id) => ({ type: reviewType(progress.cards[id], { ...c, typing: c.typing }, rand), id, review: true })), newIds: [], reviewIds: ids, caps: c };
  runSession(session, course, index);
}

function runSession(session, course, index) {
  const runner = session.letters ? new LetterRunner(session) : session.words ? new WordRunner(session) : new SessionRunner(session);
  const pool = [...index.cards.values()];
  const settings = store.get().settings;
  const rate = settings.rate;
  const play = (text, slow, onend) => speak(text, course.locale, { rate: slow ? 0.6 : rate, onend });
  const sfx = (k) => settings.sfx && chime(k);

  const bar = h('i');
  const progressEl = h('div.progress', { role: 'progressbar', 'aria-label': 'Lesson progress', 'aria-valuemin': 0, 'aria-valuemax': 100 }, bar);
  const body = h('div.session-body', { 'aria-live': 'polite' });
  // The exercise type sits in the header beside the progress bar, not as a
  // label above the question.
  // It updates when the new exercise lands, so it never names the next
  // exercise while the previous one is still on screen.
  const kindEl = h('span.kind');
  const setKind = (text, retry = false) => {
    stage.dataset.kind = text;
    stage.dataset.retry = retry ? '1' : '';
  };
  const showKind = (el) => {
    kindEl.textContent = el.dataset.kind ?? '';
    kindEl.classList.toggle('retry', el.dataset.retry === '1');
  };
  const foot = h('div.session-foot');
  const root = h('div.session', { role: 'dialog', 'aria-modal': 'true', 'aria-label': session.mode === 'lesson' ? 'Lesson' : session.mode === 'review' ? 'Review' : 'Practice' },
    h('div.session-top', {},
      h('button.icon-btn.plain', { type: 'button', 'aria-label': 'Quit', onclick: quit }, icon('close', 24)),
      progressEl,
      kindEl,
    ),
    body, foot);
  document.body.append(root);
  document.body.style.overflow = 'hidden';

  let onKey = null;
  const keyHandler = (e) => onKey?.(e);
  window.addEventListener('keydown', keyHandler);
  let quitting = false;
  const releaseBack = onBack(() => quit());

  // Things the current exercise must stop when it goes away (recordings, timers).
  let leaving = [];
  const leaveStage = () => {
    leaving.forEach((fn) => fn());
    leaving = [];
  };

  function close() {
    leaveStage();
    releaseBack();
    stopSpeaking();
    window.removeEventListener('keydown', keyHandler);
    root.remove();
    document.body.style.overflow = '';
    render();
  }
  async function quit() {
    if (quitting) return;
    if (runner.done) return close();
    quitting = true;
    const ok = runner.answered === 0 || (await confirmDialog('Quit this session?', 'Your answers in this session will not be saved.', 'Quit'));
    quitting = false;
    if (ok) close();
  }

  // Each exercise renders into a fresh "stage" that swaps in with a short
  // transition (instant on first render and for keyboard-driven changes).
  let stage = null;
  let mounted = [];
  const put = (...nodes) => stage.append(...nodes.filter((n) => n != null && n !== false));
  const afterMount = (fn) => mounted.push(fn);
  // Guards against double taps: each button action runs once, and if two
  // transitions overlap the screen always settles on the newest exercise.
  const once = (fn) => { let used = false; return (...args) => { if (used) return; used = true; fn(...args); }; };
  let latest = null;
  // Transitions run one at a time; each shows whatever exercise is newest.
  let queue = Promise.resolve();
  // The header label changes in the same frame as the content it describes.
  const transition = (instant) => (queue = queue.then(() => (body.firstElementChild === latest ? null : swap(body, () => (showKind(latest), latest), { instant }))));
  const setFoot = (cls, ...children) => {
    foot.className = `session-foot ${cls}`;
    foot.replaceChildren(h('div.inner', {}, ...children));
  };

  function setProgress(p) {
    bar.style.transform = `scaleX(${p})`;
    progressEl.setAttribute('aria-valuenow', String(Math.round(p * 100)));
  }

  async function next(viaKey = false) {
    leaveStage();
    setProgress(runner.progress);
    if (runner.done) return finish(viaKey);
    const item = runner.current;
    const card = index.cards.get(item.id);
    const renderers = {
      intro, meaning, recall, listen: listenEx, build,
      type: (i, c) => typeEx(ctx, i, c),
      gap: (i, c) => gap(ctx, i, c),
      hearGap: (i, c) => gap(ctx, i, c, { heard: true }),
      dictate: (i, c) => dictate(ctx, i, c),
      spell: (i, c) => spell(ctx, i, c),
      speak: (i, c) => speakEx(ctx, i, c),
      compose: (i, c) => compose(ctx, i, c),
      ...Object.fromEntries(Object.entries({ preview, match, soundMatch, flash, spot, order, trueFalse, finishIt, fixIt, sayIt, sayThree, wordIntro, wordMeaning, wordHear, wordGap, wordType }).map(([k, fn]) => [k, (i, c) => fn(ctx, i, c)])),
      letterIntro: (i, c) => letterIntro(ctx, i, c),
      hearTap: (i, c) => hearTap(ctx, i, c),
      seeSound: (i, c) => seeSound(ctx, i, c),
      readWord: (i, c) => readWord(ctx, i, c),
      buildWord: (i, c) => buildWord(ctx, i, c),
      writeLetter: (i, c) => writeLetter(ctx, i, c),
    };
    // The item remembers what was really shown, so the right skill is recorded.
    if (item.type === 'listen' && !session.caps.tts) item.type = 'meaning';
    if (item.type === 'build' && tokenize(card.t, course.locale, course.code).length < 2) item.type = 'recall';
    const ctx = {
      course, pool, put, setKind, setFoot, afterMount, feedback, choice, speakerBtn, targetText,
      words: session.words, tts: session.caps.tts, play, optionSet, stage: () => stage, foot: () => foot,
      card: (id) => index.cards.get(id),
      typed: (i, c, o) => typed(ctx, i, c, o), spell: (i, c) => spell(ctx, i, c),
      letters: session.letters, newLetters: session.newLetters, progress: progressOf(course.key),
      specialKeys: SPECIAL_KEYS[course.code],
      spellCourse: CHARACTER_TILES.has(course.code),
      setKey: (fn) => (onKey = fn),
      onLeave: (fn) => leaving.push(fn),
      stopAudio: stopSpeaking,
      playLater: (text) => {
        const t = setTimeout(() => play(text), 250);
        leaving.push(() => clearTimeout(t));
      },
      fallback: (type, i, c) => ((i.type = type), renderers[type](i, c)),
      advance: once((result, viaKey, tally) => (runner.answer(result, tally), next(viaKey === true))),
      skip: once((viaKey) => (runner.skip(), next(viaKey === true))),
      askMic: async () => {
        if (store.get().settings.micExplained) return true;
        const ok = await micReason();
        if (ok) store.update((st) => ((st.settings.micExplained = true), st));
        return ok;
      },
    };
    stage = h('div.stage');
    mounted = [];
    const run = mounted;
    renderers[item.type](item, card);
    latest = stage;
    const mine = stage;
    await transition(viaKey);
    body.scrollTop = 0;
    if (latest === mine) run.forEach((fn) => fn());
  }

  // Slide the footer up when it changes into a verdict (not for keyboard input).
  const revealFoot = (viaKey) => {
    if (viaKey) return;
    animate(foot, [{ opacity: 0, transform: 'translateY(16px)' }, { opacity: 1, transform: 'translateY(0)' }], { duration: DUR.panel });
    const mark = foot.querySelector('.mark');
    if (mark) animate(mark, [{ transform: 'scale(0.9)' }, { transform: 'scale(1)' }], { duration: DUR.panel });
  };

  function speakTry(card) {
    if (!(settings.speaking && canListen())) return null;
    const out = h('span.small.muted', { 'aria-live': 'polite' });
    const btn = h('button.btn.ghost', { type: 'button', onclick: async () => {
      btn.disabled = true;
      out.textContent = 'Listening…';
      try {
        const heard = await listen(course.locale);
        const m = spokenMatch(heard, card.t, course.locale, course.code);
        out.textContent = `Heard “${heard}”. ${m.hit} of ${m.total} words matched, in order.`;
      } catch (e) {
        out.textContent = e.message === 'not-allowed' ? 'Microphone permission was denied.' : 'Didn’t catch that. Try again.';
      }
      btn.disabled = false;
    } }, icon('mic', 20), 'Say it');
    return h('div.row.wrap', {}, btn, out);
  }

  // --- Exercise: introduce a new sentence ---
  function intro(item, card) {
    setKind('New sentence');
    put(
      h('div.intro-card', {},
        targetText(card.t, course),
        h('div.row', {}, speakerBtn(card.t, course.locale), speakerBtn(card.t, course.locale, { slow: true })),
        meaningText('div.gloss', card.g),
      ),
      speakTry(card),
    );
    play(card.t);
    const go = once((viaKey) => (runner.answer('seen'), next(viaKey)));
    setFoot('', h('button.btn.primary.big.block', { type: 'button', onclick: () => go(false) }, 'Continue'));
    foot.querySelector('button').focus({ preventScroll: true });
    onKey = (e) => e.key === 'Enter' && (e.preventDefault(), go(true));
  }

  // --- Multiple choice (shared) ---
  function choice(item, card, { kind, instruction, prompt, answer, options, optionLang, optionMeaning }) {
    let picked = null;
    const buttons = options.map((text, i) =>
      h('button.option', { type: 'button', 'aria-pressed': 'false', onclick: () => pick(i) },
        h('span.key', { 'aria-hidden': 'true' }, String(i + 1)),
        h('span.grow', optionLang ? { lang: course.locale, dir: course.dir, class: 'target' } : optionMeaning ? meaningAttrs() : {}, text)));
    const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade(false) }, 'Check');
    function pick(i) {
      picked = i;
      buttons.forEach((b, j) => b.setAttribute('aria-pressed', String(i === j)));
      check.disabled = false;
    }
    function grade(viaKey) {
      if (picked == null || check.disabled) return;
      check.disabled = true;
      const ok = options[picked] === answer;
      buttons.forEach((b, j) => {
        b.disabled = true;
        if (options[j] === answer) b.classList.add('right');
        else if (j === picked) b.classList.add('wrong');
      });
      feedback(item, card, ok ? 'correct' : 'wrong', null, null, viaKey);
    }
    setKind(kind, kind === 'Try again');
    put(h('h2.instruction', {}, instruction), prompt, h('div.options', { role: 'group', 'aria-label': 'Answers' }, buttons));
    setFoot('', check);
    onKey = (e) => {
      if (/^[1-4]$/.test(e.key) && options[Number(e.key) - 1] != null) pick(Number(e.key) - 1);
      else if (e.key === 'Enter') (e.preventDefault(), grade(true));
    };
  }

  const optionSet = (card, field) => {
    const sameUnit = pool.filter((c) => c.unitId === card.unitId && c.id !== card.id);
    const wrong = distractors(card, sameUnit.length >= 6 ? sameUnit : pool, 3, field, field === 'g' ? course.native : course.code);
    return shuffle([card[field], ...wrong]);
  };

  function meaning(item, card) {
    choice(item, card, {
      kind: item.retry ? 'Try again' : 'Meaning',
      instruction: 'What does this mean?',
      prompt: h('div.prompt', {}, item.silent ? null : speakerBtn(card.t, course.locale, { small: true }), targetText(card.t, course)),
      answer: card.g,
      options: optionSet(card, 'g'),
      optionMeaning: true,
    });
    if (session.caps.tts && !item.silent) play(card.t);
  }

  function recall(item, card) {
    choice(item, card, {
      kind: 'Recall',
      instruction: `How do you say this in ${course.name}?`,
      prompt: h('div.prompt', {}, meaningText('div.gloss', card.g)),
      answer: card.t,
      options: optionSet(card, 't'),
      optionLang: true,
    });
  }

  function listenEx(item, card) {
    choice(item, card, {
      kind: 'Listening',
      instruction: 'What did you hear?',
      prompt: h('div.listen-big', {}, speakerBtn(card.t, course.locale, { label: 'Play again' }), speakerBtn(card.t, course.locale, { slow: true })),
      answer: card.t,
      options: optionSet(card, 't'),
      optionLang: true,
    });
    setTimeout(() => play(card.t), 250);
  }

  // --- Build the sentence from tiles ---
  function build(item, card) {
    const tokens = tokenize(card.t, course.locale, course.code);
    const decoyPool = [...new Set(pool.filter((c) => c.unitId === card.unitId && c.id !== card.id).flatMap((c) => tokenize(c.t, course.locale, course.code)))];
    const tiles = buildTiles(tokens, decoyPool, Math.random, tokens.length > 6 ? 1 : 2);
    const chosen = [];
    const rtl = course.dir === 'rtl' ? '.rtl' : '';
    const line = h(`div.answer-line${rtl}`, { 'aria-label': 'Your answer', role: 'list' });
    const bank = h(`div.tiles${rtl}`, { role: 'group', 'aria-label': 'Word tiles' });
    const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade(false) }, 'Check');
    const tileBtns = tiles.map((t) => h('button.tile', { type: 'button', lang: course.locale, onclick: () => add(t) }, t.text));
    function draw() {
      line.replaceChildren(...chosen.map((t, i) => h('button.tile', { type: 'button', role: 'listitem', lang: course.locale, 'aria-label': `${t.text}, remove`, onclick: () => remove(i) }, t.text)));
      tileBtns.forEach((b, i) => b.classList.toggle('used', chosen.includes(tiles[i])));
      check.disabled = !chosen.length;
    }
    // FLIP: a tile travels from where it was to where it lands; tiles already in
    // the answer line glide to their new places.
    const glide = (el, from) => {
      if (!el || !from) return;
      const { dx, dy } = flipDelta(from, el.getBoundingClientRect());
      if (dx || dy) animate(el, [{ transform: `translate(${dx}px, ${dy}px)` }, { transform: 'translate(0, 0)' }], { duration: 220 });
    };
    const lineRects = () => new Map(chosen.map((t, i) => [t, line.children[i]?.getBoundingClientRect()]));
    function add(t) {
      if (chosen.includes(t)) return;
      const from = tileBtns[tiles.indexOf(t)].getBoundingClientRect();
      chosen.push(t);
      draw();
      glide(line.lastElementChild, from);
    }
    function remove(i) {
      const before = lineRects();
      const t = chosen[i];
      chosen.splice(i, 1);
      draw();
      glide(tileBtns[tiles.indexOf(t)], before.get(t));
      chosen.forEach((c, j) => glide(line.children[j], before.get(c)));
    }
    function grade(viaKey) {
      if (check.disabled) return;
      check.disabled = true;
      const ok = chosen.map((t) => t.text).join('\u0000') === tokens.join('\u0000');
      [...line.children, ...tileBtns].forEach((b) => (b.disabled = true));
      feedback(item, card, ok ? 'correct' : 'wrong', ok ? null : joinTokens(chosen.map((t) => t.text), course.code), null, viaKey);
    }
    bank.append(...tileBtns);
    setKind(item.retry ? 'Try again' : 'Build it', !!item.retry);
    put(h('h2.instruction', {}, 'Put the words in order'), h('div.prompt', {}, meaningText('div.gloss', card.g)), line, bank);
    setFoot('', check);
    onKey = (e) => {
      if (e.key === 'Enter' && chosen.length) (e.preventDefault(), grade(true));
      else if (e.key === 'Backspace' && chosen.length) remove(chosen.length - 1);
    };
  }

  // --- Type the sentence (Latin scripts) ---
  function typeEx(ctx, item, card) {
    typed(ctx, item, card, {
      kind: item.retry ? 'Try again' : 'Write it',
      instruction: `Write this in ${course.name}`,
      prompt: h('div.prompt', {}, meaningText('div.gloss', card.g)),
      specialKeys: SPECIAL_KEYS[course.code],
    });
  }

  // --- Feedback after an answer ---
  function feedback(item, card, result, yours = null, note = null, viaKey = false) {
    const good = result !== 'wrong';
    sfx(good ? 'good' : 'bad');
    if (good && settings.haptics !== false) navigator.vibrate?.(8);
    if (!good && !prefersReducedMotion()) body.querySelector('.options, .answer-line, .type-input')?.classList.add('shake');
    const title = result === 'correct' ? pick(['Nice!', 'Correct!', 'Great job!', 'Spot on!']) : result === 'almost' ? 'Almost!' : 'Not quite';
    announce(`${title}. ${good ? '' : `Correct answer: ${card.t}, ${card.g}`}`);
    const flag = h('button.link-btn.tiny', { type: 'button', onclick: () => {
      store.update((s) => ((s.flags = [...(s.flags ?? []), { id: card.id, t: card.t, g: card.g, at: Date.now() }]), s));
      flag.replaceWith(h('span.tiny.faint', {}, 'Thanks, flagged for review.'));
    } }, 'Report a problem with this sentence');
    const source = h('a.tiny', { href: tatoebaUrl(card.t, course.code), target: '_blank', rel: 'noopener noreferrer' }, 'View on Tatoeba');
    const advance = once((key) => (runner.answer(result), next(key)));
    const cont = h('button.btn.big.block.primary', { type: 'button', onclick: () => advance(false) }, 'Continue');
    setFoot(good ? 'good' : 'bad',
      h('div.verdict', {},
        h('span.mark', { 'aria-hidden': 'true' }, icon(good ? 'check' : 'cross', 22)),
        h('div.grow.stack-sm', {},
          h('h3', {}, title),
          note ? h('span.small', {}, note) : null,
          h('div.row', {}, h('div.grow', {}, targetText(card.letter?.show ?? card.t, course, 'answer'), meaningText('div.small.muted', card.g)), session.letters && !card.say ? null : speakerBtn(card.say ?? card.t, course.locale, { small: true, soft: true })),
          yours && !good ? h('div.small.muted', {}, 'You wrote: ', h('span', { lang: course.locale, dir: course.dir }, yours)) : null,
          session.letters || session.words ? null : speakTry(card),
          session.letters || session.words ? null : h('details.more', {}, h('summary.tiny', {}, 'More about this sentence'), h('div.row.wrap', {}, flag, source)),
        ),
      ),
      cont,
    );
    revealFoot(viaKey);
    cont.focus({ preventScroll: true });
    // Keep what you answered and the right answer in view above the panel.
    requestAnimationFrame(() => (body.querySelector('.option.right, .tile.right') ?? body.querySelector('.answer-line, .type-input, .build-word'))?.scrollIntoView({ block: 'nearest' }));
    if (session.caps.tts && !(session.letters && !card.say)) play(card.say ?? card.t);
    // Ignore the same Enter press that submitted the answer.
    let armed = false;
    setTimeout(() => (armed = true), 0);
    onKey = (e) => armed && e.key === 'Enter' && (e.preventDefault(), advance(true));
  }

  function finish(viaKey = false) {
    onKey = null;
    const now = Date.now();
    const before = streak(store.get().activity, now);
    store.update((st) => {
      st.courses[course.key] = runner.commit(st.courses[course.key] ?? emptyProgress(), now);
      return st;
    });
    store.addXp(runner.xp, now);
    const after = streak(store.get().activity, now);
    sfx('done');
    const acc = Math.round(runner.accuracy * 100);
    const learnedIds = (session.newIds.length ? session.newIds : session.reviewIds.length ? session.reviewIds : [...new Set(session.items.map((i) => i.id))]).slice(0, 3);
    const deck = h('div.deck', { 'aria-hidden': 'true' },
      learnedIds.map((id, i) => {
        const c = index.cards.get(id);
        return h('div.deck-card', { style: { transform: `translateY(${-i * 18}px) translateZ(${-i * 70}px)`, zIndex: String(10 - i), opacity: String(1 - i * 0.18) } },
          targetText(c.t, course), meaningText('span.gloss', c.g));
      }).reverse(),
    );
    const xpEl = h('b.num', {}, `+${runner.xp}`);
    const accEl = h('b.num', {}, session.skill === 'speak' ? `${runner.correct} of ${runner.answered}` : `${acc}%`);
    const met = session.newIds.length;
    const lessonNote = `You met ${met} new ${met === 1 ? 'sentence' : 'sentences'}. ${acc >= 60
      ? "Spark will bring each one back just before you're likely to forget it."
      : 'The ones you missed come back sooner, so they stick.'}`;
    stage = h('div.complete', {},
      deck,
      h('h1', {}, session.mode === 'lesson' ? 'Lesson complete' : session.letters ? 'Letters practised' : session.words ? 'Words practised' : session.mode === 'skill' ? 'Practice complete' : 'Review complete'),
      h('p.muted', { style: { margin: 0, maxWidth: '40ch' } }, session.mode === 'lesson'
        ? lessonNote
        : session.words
          ? 'Words you met come back for review on the Learn page.'
        : session.letters
          ? 'Letters you met come back for review on the Learn page.'
          : session.mode === 'skill'
          ? 'Your review dates stay as they were.'
          : 'Each sentence was rescheduled from how well you remembered it.'),
      h('div.stats', {},
        h('div.stat', {}, xpEl, h('span', {}, 'XP earned')),
        h('div.stat', {}, accEl, h('span', {}, session.skill === 'speak' ? 'you rated close' : 'accuracy')),
        h('div.stat', {}, h('b.num', {}, String(after)), h('span', {}, 'day streak')),
      ),
    );
    latest = stage;
    transition(viaKey).then(() => {
      // One orchestrated moment: the session's sentences settle into a deck.
      [...deck.children].reverse().forEach((card, i) => {
        const rest = card.style.transform;
        animate(card, [
          { opacity: 0, transform: `translateY(16px) ${rest}` },
          { opacity: 1, transform: rest },
        ], { duration: 280, delay: i * 60, easing: EASE_OUT, fill: 'backwards' });
      });
    });
    setProgress(1);
    const note = after > before ? '+1 day' : `+${runner.xp} XP`;
    const leave = once(() => (close(), showIsland(note)));
    const done = h('button.btn.primary.big.block', { type: 'button', onclick: leave }, 'Continue');
    setFoot('', done);
    done.focus();
    let armed = false;
    setTimeout(() => (armed = true), 0);
    onKey = (e) => armed && e.key === 'Enter' && (e.preventDefault(), leave());
  }

  next();
}

const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];

/** The streak pill briefly expands to say what just changed, then settles. */
function showIsland(note) {
  const pill = document.getElementById('streak-pill');
  const label = pill?.querySelector('.island-note');
  if (!pill || !label) return;
  label.textContent = note;
  pill.setAttribute('aria-label', `${pill.getAttribute('aria-label')}. ${note}`);
  announce(note);
  requestAnimationFrame(() => pill.classList.add('open'));
  setTimeout(() => pill.classList.remove('open'), 2200);
}

// ---------- Render ----------
function mount(node) {
  $root.replaceChildren(node);
}

function render() {
  const s = store.get();
  if (!s.onboarded || !s.lang || !s.native || !state.courses.has(ck())) {
    mount(onboarding());
    return;
  }
  const r = route();
  const views = { learn: learnView, letters: lettersView, words: wordsView, review: reviewView, sparky: sparkyTab, explore: exploreView, me: meView };
  const view = views[r] ?? learnView;
  mount(shell(views[r] && r !== 'letters' && r !== 'words' ? r : 'learn', view()));
  document.title = `${{ learn: 'Learn', letters: 'Letters', words: 'Vocabulary', review: 'Practice', sparky: 'Sparky', explore: 'Explore', me: 'Profile' }[r] ?? 'Learn'} · Spark Lingo`;
}

window.addEventListener('hashchange', () => {
  if (!state.catalog) return; // still starting: boot() renders this route
  render();
  document.getElementById('main')?.focus({ preventScroll: true });
  scrollTo(0, 0);
});

async function boot() {
  applyTheme();
  try {
    await loadCatalog();
    const s = store.get();
    if (langMeta(s.lang) && langMeta(s.native) && s.lang !== s.native) {
      applyLanguage(s.lang);
      await loadAll(s.native, s.lang);
    }
    render();
    loadInsights().then(() => route() === 'explore' && render()).catch(() => {});
    voicesReady().then(() => {
      state.voicesLoaded = true;
      if (!document.querySelector('.session')) render();
    });
  } catch (err) {
    console.error(err);
    mount(h('div.onboard', {}, h('h1', {}, 'Could not load Spark Lingo'), h('p.lead', {}, 'Check your connection and try again.'), h('button.btn.primary', { onclick: () => location.reload() }, 'Retry')));
  }
}

boot();

// Offline support and "Install app" on Android/desktop browsers. The native
// Android build (Capacitor) already ships every file, so it skips this.
if ('serviceWorker' in navigator && !window.Capacitor && location.protocol !== 'file:') {
  window.addEventListener('load', () => navigator.serviceWorker.register('sw.js').catch(() => {}));
}
