import { h, icon, tabIcon, flag, buzz, brandMark, unitIcon, announce, toast, modal, confirmDialog, ring, onBack, meaningText, meaningAttrs, setMeaningLang } from './ui.js';
import { accentFor, tint, SCRIPT_NAME } from './theme.js';
import { animate, flipDelta, swap, prefersReducedMotion, writeScript, revealOnView, sweep, wave, tabTap, pop, celebrate, jump, DUR, EASE_OUT } from './motion.js';
import { courseKey, parseKey, sentenceCourse, courseUrl, makeCourse, lettersFor } from './pairs.js';
import { N, deviceLang, isRtl, langName, setUi, tr, trn, trx, uiLang } from './i18n.js';
import { climb, climberSpot, quickButtons, stairs } from './stairs.js';
import { createStore, emptyProgress, streak, dayKey } from './store.js';
import { indexCourse, mergeCustomCards, addCustomCard, nextLesson, dueIds, buildSession, SessionRunner, distractors, deckStats, buildTiles, shuffle, rng, reviewType, LATIN_TYPING, RESUME_KEY, resumePoint, resumable } from './session.js';
import { tokenize, joinTokens, spokenMatch, UNSPACED } from './text.js';
import { speak, canSpeak, voicesReady, canListen, listen, chime, stopSpeaking } from './speech.js';
import { maturity } from './fsrs.js';
import { buildPractice, activitiesFor, mistakeIds, skillSummary, unavailable, SKILLS, SKILL_LABEL, MIN_TRIES, CHARACTER_TILES } from './practice.js';
import { typed, dictate, gap, spell, speakEx, compose, micReason } from './exercises.js';
import { canRecord } from './recorder.js';
import { preview, match, soundMatch, flash, spot, order, trueFalse, finishIt, fixIt, sayIt, sayThree } from './activities.js';
import { allWords, understood, buildWordSession, composeWords, nextWordGroup, wordIndex, WordRunner } from './words.js';
import { wordsPage, wordsStairs, wordIntro, wordMeaning, wordHear, wordGap, wordType } from './words-view.js';
import { allItems, isMet, buildLetterSession, letterIndex, LetterRunner } from './letters.js';
import { lettersPage, letterIntro, hearTap, seeSound, readWord, buildWord, writeLetter } from './letters-view.js';
import { sparkyView, sparkySettings } from './sparky.js';
import { TEST_LETTERS } from './config.js';
import { FLIGHT, flightsOf, landingKey, landingOpen, landingSession, landingPassed, outfitFor, cleanCosmetics, markGuess, weekView, WEEK_TARGETS, DEFAULT_WEEK_TARGET, dailyPhrase, phraseQuiz, sameScript, meaningQuiz, sitting, sittingEnd, breakDue, dueByTomorrow, duelCards, funnySet } from './fun.js';
import { runDuel } from './duel.js';

const store = createStore();
const state = { catalog: null, letters: new Map(), words: new Map(), courses: new Map(), indexes: new Map(), insights: null, topic: null, ui: new Map(), voicesLoaded: false, daily: null, funny: null, sitting: null };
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
  { xp: 20, label: N('Casual'), note: N('≈ 3 min a day') },
  { xp: 50, label: N('Regular'), note: N('≈ 7 min a day') },
  { xp: 100, label: N('Serious'), note: N('≈ 15 min a day') },
  { xp: 200, label: N('Intense'), note: N('≈ 30 min a day') },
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

// ---------- The app's own text ----------
/** The language the app speaks: the learner's, unless they chose English. */
const uiCode = (native) => (store.get().settings.ui === 'en' ? 'en' : native ?? deviceLang(state.catalog?.languages.map((l) => l.code) ?? []));
/** Load the text for a language. Without it the app stays usable, in English. */
async function loadUi(native = store.get().native) {
  const code = uiCode(native);
  if (code !== 'en' && !state.ui.has(code)) {
    const url = `content/ui/${code}.json`;
    try {
      const { strings } = await getJSON(url);
      state.ui.set(code, { code, dir: langMeta(code).dir, strings });
      keepOffline(url);
    } catch { /* English until it can be loaded */ }
  }
  return state.ui.get(code) ?? null;
}
function applyUi(dict) {
  setUi(dict);
  document.documentElement.lang = uiLang();
  document.documentElement.dir = isRtl() ? 'rtl' : 'ltr';
  const skip = document.querySelector('a.sr-only[href="#main"]');
  if (skip) skip.textContent = tr('Skip to content');
}

const loadDaily = async () => (state.daily ??= (await getJSON('content/daily.json')).phrases);
const loadFunny = async () => (state.funny ??= await getJSON('content/funny.json'));
const worn = () => cleanCosmetics(store.get().cosmetics).worn;
const OUTFIT_NAME = {
  party: N('Party hat'), crown: N('Crown'), headphones: N('Headphones'), glasses: N('Glasses'), bow: N('Bow tie'),
  flower: N('Flower'), cap: N('Cap'), wizard: N('Wizard hat'), scarf: N('Scarf'), star: N('Star'),
};
/** The first day of the week where the learner lives: 1 = Monday … 7 = Sunday. */
function firstDay() {
  try {
    // The device's own locale carries the region (en-GB starts on Monday, en-US on Sunday).
    const l = new Intl.Locale(navigator.language || uiLang());
    return (l.getWeekInfo?.() ?? l.weekInfo)?.firstDay ?? 1;
  } catch {
    return 1;
  }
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
  document.documentElement.dataset.motion = store.get().settings.motion === 'calm' ? 'calm' : 'full';
  document.querySelector('meta[name=theme-color]')?.setAttribute('content', dark ? '#15171d' : '#f4efe4');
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
    'aria-label': label ?? (slow ? tr('Play slowly') : tr('Play audio')),
    title: ok ? undefined : tr('No voice for this language is installed on this device'),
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
    flag(l, '.f'),
    h('span.grow', {}, h('b', { lang: l.locale, dir: l.dir }, l.nativeName), l.nativeName.toLowerCase() === langName(l).toLowerCase() ? null : h('small', {}, langName(l)), note ? h('small', { style: { display: 'block' } }, note) : null));
}
function courseNote(native, target) {
  const c = sentenceCourse(state.catalog, native, target);
  if (!c) return tr('Words only');
  // Lessons can disappear when bad sentences are removed.
  const done = Math.min(c.lessons, new Set(store.get().courses[courseKey(native, target)]?.lessonsDone).size);
  return done ? tr('{done} of {total} lessons', { done, total: c.lessons }) : trn(c.lessons, '{n} lesson', '{n} lessons');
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
        ? [h('h2.sheet-title', {}, tr('I speak')),
          h('div.lang-grid', {}, state.catalog.languages.map((l) => langTile(l, { pressed: l.code === native, onclick: () => { native = l.code; draw('learn'); } })))]
        : [h('h2.sheet-title', {}, tr('I want to learn')),
          h('div.row.between.wrap', {}, h('span', {}, trx('I speak: {language}', { language: h('b', { lang: from.locale, dir: from.dir }, from.nativeName) })),
            h('button.btn.ghost', { type: 'button', onclick: () => draw('speak') }, tr('Change'))),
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
  }, { label: tr('Choose languages') }).then((pick) => pick && switchCourse(pick.native, pick.lang));
}

// The newest choice wins, however slowly an older one loads.
let choosing = 0;
async function switchCourse(native, lang) {
  const mine = ++choosing;
  let text;
  try {
    [text] = await Promise.all([loadUi(native), loadAll(native, lang)]);
  } catch {
    if (mine !== choosing) return null;
    return toast(tr('This course could not be loaded. Connect once and try again.'));
  }
  // Superseded, or a session has started since: never change languages under it.
  if (mine !== choosing || document.querySelector('.session')) return null;
  store.update((s) => {
    Object.assign(s, { native, lang, nativeConfirmed: true });
    s.courses[courseKey(native, lang)] ??= emptyProgress();
    return s;
  });
  applyUi(text);
  applyLanguage(lang);
  state.writeHero = lang;
  state.waveFlag = true;
  render();
}

// ---------- Shell ----------
const TABS = [
  { id: 'learn', label: N('Learn'), icon: 'learn' },
  { id: 'review', label: N('Practice'), icon: 'review' },
  { id: 'sparky', label: N('Sparky'), icon: 'bolt' },
  { id: 'explore', label: N('Explore'), icon: 'explore' },
  { id: 'me', label: N('Profile'), icon: 'me' },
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
      h('a.brand', { href: '#/learn', 'aria-label': tr('Spark Lingo home') }, h('span.brand-mark', {}, brandMark(30)), h('span', {}, 'Spark Lingo')),
      h('div.grow'),
      h('button.pill', { type: 'button', onclick: () => langSheet(), 'aria-label': tr('Learning: {target}. You speak: {native}. Change languages', { target: langName(meta), native: langName(langMeta(s.native)) }) },
        flag(meta), h('span', {}, meta.code.toUpperCase())),
      h(`span.pill.island${xp ? '' : '.cold'}`, { id: 'streak-pill', title: tr('Day streak'), 'aria-label': trn(st, '{n} day streak', '{n} day streak') },
        h('span.flame', {}, icon('flame', 18)), h('span.num', {}, String(st)), h('span.island-note', { 'aria-hidden': 'true' })),
      h('span.pill', { title: tr("Today's goal"), 'aria-label': tr('{xp} of {goal} XP today', { xp, goal }) }, ring(xp / goal, 22, 4, ''), h('span.num', {}, `${xp}`)),
    ),
    h('main.view', { id: 'main', tabindex: '-1' }, content),
    h('nav.tabbar', { 'aria-label': tr('Main') },
      TABS.map((t) => h('a.tab', {
        href: `#/${t.id}`, 'aria-current': t.id === active ? 'page' : null,
        // Pointer taps only (detail > 0): keyboard navigation stays still.
        onclick: (e) => {
          if (!e.detail) return;
          if (t.id === active) tabTap(e.currentTarget.querySelector('svg'));
          else state.tabTap = { id: t.id, at: Date.now() };
        },
      },
        tabIcon(t.icon, 24), h('span', {}, tr(t.label)),
        t.id === 'review' && due ? h('span.badge', { 'aria-label': tr('{n} due', { n: due }) }, String(due > 99 ? '99+' : due)) : null)),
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
  // A lesson left half way, if it can still be picked up (see resumeIfSaved).
  const saved = next ? resumable(savedPlace('lesson'), ck(), 'lesson', progress, Date.now(), (id) => index.cards.has(id)) : null;
  const lessonNo = (id) => (index.lessons.find((l) => l.id === id)?.index ?? 0) + 1;
  // The envelope: the course in its own script, the stamp, and the one main action.
  const action = !course.units.length ? null
    : next ? h('div.hero-actions', {},
      h('button.btn.primary.big.block', { type: 'button', onclick: () => startLesson() },
        saved ? tr('Carry on lesson {i}', { i: lessonNo(saved.session.lessonId) }) : tr('Start lesson {i}', { i: next.index + 1 })),
      saved ? h('button.link-btn', { type: 'button', onclick: () => { keepPlace('lesson', null); startLesson(); } }, tr('Start over')) : null)
    : h('button.btn.primary.big.block', { type: 'button', disabled: !due, onclick: () => startReview() }, due ? trn(due, 'Review {n} sentence', 'Review {n} sentences') : tr('Nothing due right now'));
  const hero = h('section.hero.envelope', { 'aria-labelledby': 'hero-title' },
    h('div.hero-head', {}, heroInk(SCRIPT_NAME[meta.code] ?? meta.nativeName, meta, writing), h('h1', { id: 'hero-title' }, langName(meta))),
    h('span.stamp', { 'aria-hidden': 'true' }, meta.code.toUpperCase()),
    h('p.lede', {}, !course.units.length
      ? tr('Words only for now. There are too few direct translations between these two languages for sentence lessons: {native}, {target}.', { native: langName(langMeta(s.native)), target: langName(meta) })
      : next ? tr('Next: {unit}, lesson {i} of {total}', { unit: tr(nextUnit.title), i: next.index + 1, total: nextUnit.lessons.length }) : tr('Every lesson finished. Reviews keep it fresh.')),
    action,
  );

  return [
    h('div.stack', {}, confirmNative(), hero, quickCard(due), course.units.length ? [pathView(course, index, progress, next), sourceNote(course)] : wordStairs()),
  ];
}

/** Vocabulary, letters and due reviews: one tap each. */
function quickCard(due) {
  const progress = progressOf(ck());
  const words = state.words.get(ck());
  const letters = wantLetters();
  const items = [];
  if (words) {
    const list = allWords(words);
    items.push({ icon: 'book', label: tr('Vocabulary'), note: tr('{done} of {total}', { done: list.filter((w) => understood(progress, w)).length, total: list.length }), onTap: () => (location.hash = '#/words') });
  }
  if (letters) {
    const list = allItems(letters);
    items.push({ icon: letters.write ? 'basics' : 'sound', label: letters.write ? tr('Letters') : tr('Sounds'), note: tr('{done} of {total}', { done: list.filter((l) => isMet(progress, l.l)).length, total: list.length }), onTap: () => (location.hash = '#/letters') });
  }
  if (due) items.push({ icon: 'memory', label: tr('Review'), note: tr('{n} due', { n: due }), due: true, onTap: () => startReview() });
  return items.length ? quickButtons(items) : null;
}

/** The topics as a row of buttons, and the stairs of the chosen one. */
function pathView(course, index, progress, next) {
  const done = new Set(progress.lessonsDone);
  const cur = next ? next.unitIndex : course.units.length - 1;
  // Looking at another topic lasts until you climb on.
  const seen = state.topic?.key === ck() && state.topic.cur === cur ? state.topic.at : cur;
  const root = h('section.path.stack', { 'aria-labelledby': 'topic-title' });
  const lessonsOf = (u) => index.lessons.filter((l) => l.unitIndex === u);
  const doneOf = (u) => lessonsOf(u).filter((l) => done.has(l.id) && l.id !== next?.id).length;
  const draw = (at, focus) => {
    state.topic = { key: ck(), cur, at };
    const unit = course.units[at];
    const lessons = lessonsOf(at);
    const rail = h('div.rail', { role: 'group', 'aria-label': tr('Topics') }, course.units.map((u, i) => {
      const n = doneOf(i);
      const total = lessonsOf(i).length;
      return h(`button.topic${n ? '' : '.none'}${n === total ? '.done' : i > cur ? '.ahead' : ''}`, {
        type: 'button', 'aria-pressed': String(i === at), 'aria-label': `${tr(u.title)}. ${tr('{done} of {total} lessons done', { done: n, total })}`,
        onclick: () => draw(i, true),
      }, h('span.topic-dial', { 'aria-hidden': 'true' }, ring(total ? n / total : 0, 56, 4, ''), h('span.topic-icon', {}, icon(unitIcon(u.id), 24))),
      h('span.topic-name', { 'aria-hidden': 'true' }, tr(u.title)));
    }));
    const steps = lessons.map((l) => {
      const isCur = next?.id === l.id;
      const isDone = done.has(l.id) && !isCur;
      const first = index.cards.get(l.cards[0]);
      return {
        id: l.id, state: isCur ? 'current' : isDone ? 'done' : 'locked', title: tr('Lesson {i}', { i: l.index + 1 }),
        // What is ahead stays a surprise; what you met, and what is next, is shown.
        ...(isCur || isDone ? { text: first.t, textAttrs: { lang: course.locale, dir: course.dir, class: 'target' } } : {}),
        label: isDone ? tr('Lesson {i}, completed. Practise again', { i: l.index + 1 }) : isCur ? tr('Lesson {i}, start', { i: l.index + 1 }) : tr('Lesson {i}, locked', { i: l.index + 1 }),
        onTap: () => (isCur ? startLesson() : isDone ? startPractice(l) : toast(tr('Finish the lessons before this one first.'))),
      };
    });
    root.replaceChildren(rail,
      h('div.row.between.topic-head', {}, h('h2.section-title', { id: 'topic-title' }, tr(unit.title)), h('span.small.muted.num', {}, tr('{done} of {total}', { done: doneOf(at), total: lessons.length }))),
      stairs({ key: `${ck()}:${unit.id}`, label: tr(unit.title), steps, outfit: worn(), landings: landingsFor(unit, lessons, progress) }),
      at !== cur ? h('button.btn.ghost.block', { type: 'button', onclick: () => draw(cur, true) }, tr('Continue learning')) : '');
    requestAnimationFrame(() => {
      const b = rail.children[at];
      rail.scrollTo?.({ left: b.offsetLeft - (rail.clientWidth - b.offsetWidth) / 2 });
      if (focus) b.focus({ preventScroll: true });
    });
  };
  draw(seen);
  return root;
}

/** A landing on top of each whole flight: open once its lessons are done, never a gate. */
function landingsFor(unit, lessons, progress) {
  return flightsOf(lessons).map((flight, f) => {
    if (flight.length < 3) return null;
    const key = landingKey(unit.id, f);
    const passed = !!progress.landings?.[key];
    const open = landingOpen(flight, progress.lessonsDone);
    return {
      state: passed ? 'done' : open ? 'open' : 'locked',
      title: tr('Landing'),
      text: passed ? tr('Passed. Try it again any time') : open ? tr('Test this flight, no choices given') : tr('Opens when this flight is done'),
      label: passed ? tr('Landing, passed. Try again') : open ? tr('Landing, open. Start') : tr('Landing, locked'),
      onTap: () => (passed || open ? startLanding(unit.id, f) : toast(tr('Finish the lessons in this flight first.'))),
    };
  });
}

function startLanding(unitId, f) {
  if (resumeIfSaved('landing', (saved) => saved.landing === landingKey(unitId, f))) return;
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const flight = flightsOf(index.lessons.filter((l) => l.unitId === unitId))[f];
  const session = flight && landingSession({ course, flight, progress: progressOf(ck()), key: landingKey(unitId, f), caps: caps(course), rand: rng(Date.now()) });
  if (!session) return toast(tr('Nothing to practise here yet.'));
  runSession(session, course, index);
}

/** Vocabulary topics as stairs. Any topic may be taken; the next one is marked. */
function wordStairs() {
  const words = state.words.get(ck());
  return words ? wordsStairs({ words, progress: progressOf(ck()), climb: ck(), onGroup: startWords }) : null;
}

/** Learners from before pairs existed never told us what they speak. */
function confirmNative() {
  const s = store.get();
  if (s.nativeConfirmed) return null;
  const from = langMeta(s.native);
  return h('section.card.stack', { 'aria-labelledby': 'native-title' },
    h('h2.card-title', { id: 'native-title' }, tr('Which language do you speak?')),
    h('p.muted', { style: { margin: 0 } }, trx('Until now this course used {language}. You can learn from your own language instead. Your progress is kept.', { language: h('b', { lang: from.locale, dir: from.dir }, from.nativeName) })),
    h('div.row.wrap', {},
      h('button.btn.ghost', { type: 'button', onclick: () => { store.update((x) => ((x.nativeConfirmed = true), x)); render(); } }, trx('Keep {language}', { language: h('span', { lang: from.locale, dir: from.dir }, from.nativeName) })),
      h('button.btn.ghost', { type: 'button', onclick: () => langSheet('speak') }, tr('Choose another'))));
}

// ---------- Vocabulary ----------
function wordsView() {
  const s = store.get();
  const course = state.courses.get(ck());
  const words = state.words.get(ck());
  if (!words) return h('section.card.stack', {}, h('h1.card-title', {}, tr('Vocabulary')), h('p.muted', {}, tr('The word list could not be loaded. Connect once and try again.')), h('a.btn.ghost', { href: '#/learn' }, tr('Back to Learn')));
  return wordsPage({ words, course, progress: progressOf(ck()), climb: ck(), canSpeak: canSpeak(course.locale), speak: (t) => speak(t, course.locale, { rate: s.settings.rate }), onGroup: startWords, onReview: () => startWords(null) });
}

function startWords(group) {
  const s = store.get();
  const course = state.courses.get(ck());
  const words = state.words.get(ck());
  const session = buildWordSession({ words, progress: progressOf(ck()), group, caps: caps(course) });
  if (!session) return toast(tr('No words are due.'));
  runSession({ ...session, words }, course, wordIndex(words));
}

// ---------- Letters ----------
function lettersView() {
  const s = store.get();
  const course = state.courses.get(ck());
  const letters = wantLetters();
  if (!letters) return h('section.card.stack', {}, h('h1.card-title', {}, tr('Letters')), h('p.muted', {}, state.letters.has(ck()) ? tr('These letters are waiting for a native speaker to check them.') : tr('Loading…')), h('a.btn.ghost', { href: '#/learn' }, tr('Back to Learn')));
  return lettersPage({ letters, course, progress: progressOf(ck()), climb: ck(), canSpeak: canSpeak(course.locale), speak: (t) => speak(t, course.locale, { rate: s.settings.rate }), onGroup: startLetters, onReview: () => startLetters(null) });
}

function startLetters(group) {
  const s = store.get();
  const course = state.courses.get(ck());
  const letters = state.letters.get(ck());
  const session = buildLetterSession({ letters, progress: progressOf(ck()), group, caps: caps(course) });
  if (!session) return toast(tr('No letters are due.'));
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
    t.setAttribute('x', isRtl() ? '0' : '1');
    t.setAttribute('y', `${INK.asc}em`);
    // Anchor at the hero's far edge: right, or left in a right-to-left app.
    t.setAttribute('text-anchor', (meta.dir === 'rtl') === isRtl() ? 'end' : 'start');
    t.setAttribute('direction', meta.dir === 'rtl' ? 'rtl' : 'ltr');
    t.setAttribute('lang', meta.locale);
    t.textContent = text;
    svg.append(t);
  }
  fitInk(svg);
  return h('div.hero-script', {}, svg);
}

function sourceNote(course) {
  return h('p.tiny.faint', {}, trx('Sentences: {source} contributors, {license}. Filtered for beginners and ordered by difficulty by Spark Lingo.', {
    source: h('a', { href: course.source.url, target: '_blank', rel: 'noopener' }, course.source.name),
    license: h('a', { href: course.source.licenseUrl, target: '_blank', rel: 'noopener' }, course.source.license),
  }));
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
      if (!added) toast(tr('Already in your reviews.'));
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
  if (due) tab.append(h('span.badge', { 'aria-label': tr('{n} due', { n: due }) }, String(due > 99 ? '99+' : due)));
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
    return { n, today: i === 0, label: d.toLocaleDateString(uiLang(), { weekday: 'short' }), date: d.getDate(), full: d.toLocaleDateString(uiLang(), { weekday: 'long', day: 'numeric', month: 'long' }) };
  });
  const course = state.courses.get(ck());
  const seen = counts.learning + counts.young + counts.mature;
  // The chart counts the whole of today; "due" counts only what is due now.
  const later = Math.max(0, forecast[0] - due);
  const nextDay = days.findIndex((d, i) => i > 0 && d.n);
  const status = !seen ? tr('Reviews of sentences from your lessons will appear here when they are due.')
    : [tr('Nothing is due right now.'), later ? tr('Later today: {n}', { n: later }) : nextDay > 0 ? tr('Next: {n} on {date}', { date: days[nextDay].full, n: days[nextDay].n }) : null].filter(Boolean).join(' ');
  const skill = course.units.length ? suggestedSkill(progress, course) : null;
  return h('div.stack.practice', {},
    // Today's post: what is waiting, and the one button for it.
    h('section.hero.post', { 'aria-labelledby': 'post-title' },
      due
        ? [h('h1', { id: 'post-title' }, trn(due, '{n} sentence is ready', '{n} sentences are ready')),
          h('p.lede', {}, tr('These are the sentences you are most likely to forget right now. Reviewing them today locks them in for longer.')),
          h('button.btn.primary.big.block', { type: 'button', onclick: () => startReview() }, tr('Start review'))]
        : [h('h1', { id: 'post-title' }, tr('Practice')),
          h('p.lede', {}, status),
          skill ? h('button.btn.primary.big.block', { type: 'button', onclick: () => startSkill(skill) }, tr('Practise now: {skill}', { skill: tr(SKILL_LABEL[skill]) })) : null]),
    practiceCard(progress),
    duelCard(),
    h('section.card.stack', { 'aria-labelledby': 'mem-title' },
      h('h2.card-title', { id: 'mem-title' }, tr('Your memory')),
      h('dl.records', {},
        [['learning', tr('Learning')], ['young', tr('Under 3 weeks')], ['mature', tr('3 weeks or more')], ['new', tr('Not started')]].map(([k, label]) =>
          h('div', {}, h('dt', {}, label), h('dd', {}, String(k === 'new' ? Math.max(0, indexFor(ck()).cards.size - seen) : counts[k]))))),
    ),
    h('section.card.stack', { 'aria-labelledby': 'fc-title' },
      h('h2.card-title', { id: 'fc-title' }, tr('Reviews in the next 7 days')),
      h('p.small.muted', { style: { margin: 0 } }, tr('Today: {date}', { date: days[0].full })),
      h('div.bars', { role: 'list' },
        days.map((d) => h(`div.bar${d.today ? '.today' : ''}`, { role: 'listitem', 'aria-label': tr('{date}: {n} reviews', { date: d.today ? tr('Today, {date}', { date: d.full }) : d.full, n: d.n }) },
          h('b', {}, String(d.n)), h('i', { style: { height: `${(d.n / max) * 80}px` } }), h('small', {}, d.label, h('br'), h('span.num', {}, String(d.date)))))),
    ),
    h('section.notice', {}, icon('info', 18),
      h('span', {}, tr('Each sentence comes back just before you are likely to forget it, aiming for a 90% chance you still remember it. Every number here comes from your own answers on this device.'))),
  );
}

/** The skill to practise now: the one with the fewest first tries this device can run. Speaking asks for the microphone, so it is never picked for the learner. */
function suggestedSkill(progress, course) {
  const dev = deviceCaps(course);
  const open = SKILLS.filter((k) => k !== 'speak' && !unavailable(k, dev));
  return open.sort((a, b) => skillSummary(progress.skills?.[a]).n - skillSummary(progress.skills?.[b]).n)[0] ?? null;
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
  const pairWhy = course.units.length ? null : N('No sentences for this pair yet');
  return h('section.card.stack', { 'aria-labelledby': 'skill-title' },
    h('h2.card-title', { id: 'skill-title' }, tr('Practise a skill')),
    h('p.muted', { style: { margin: 0 } }, tr('Separate from lessons. Start any skill whenever you like.')),
    h('div.skill-grid', {},
      SKILLS.map((k) => {
        const why = pairWhy ?? unavailable(k, dev);
        return h('button.lang.skill', { type: 'button', disabled: !!why, onclick: () => pickActivity(k) },
          h('span.skill-icon', {}, icon(SKILL_ICON[k], 24)),
          h('span', {}, h('b', {}, tr(SKILL_LABEL[k])), why ? h('small', {}, tr(why)) : null));
      })),
    missed ? h('button.btn.ghost.block', { type: 'button', onclick: () => startSkill('mistakes') }, trn(missed, 'Try {n} missed sentence again', 'Try {n} missed sentences again')) : null,
    h('div.setting', {}, h('span.lbl', {}, tr('Session length')),
      seg([{ value: 'short', label: tr('Short') }, { value: 'normal', label: tr('Normal') }], s.settings.practiceLength ?? 'short', (v) => setSetting('practiceLength', v), tr('Session length'))),
    h('p.tiny.faint', { style: { margin: 0 } }, tr('Uses your weakest sentences first, and new ones when you have few. Review dates and learned sentences never change.')),
  );
}

/** Pass-and-play with a friend on this phone. */
function duelCard() {
  const course = state.courses.get(ck());
  if (!course.units.length) return null;
  return h('section.card.stack', { 'aria-labelledby': 'duel-title' },
    h('h2.card-title', { id: 'duel-title' }, tr('Play with a friend')),
    h('p.muted', { style: { margin: 0 } }, tr('Two players, one phone, the same sentences. Duels never change your progress or review dates.')),
    h('button.btn.ghost.block', { type: 'button', onclick: startDuel }, tr('Start a duel')));
}

function startDuel() {
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const rand = rng(Date.now());
  const pool = [...index.cards.values()].filter((c) => !c.custom);
  const questions = duelCards(index, progressOf(ck()), rand).map((id) => {
    const c = index.cards.get(id);
    return { t: c.t, g: c.g, options: shuffle([c.g, ...distractors(c, pool, 3, 'g', course.native, rand)], rand) };
  });
  if (questions.length < 3) return toast(tr('Nothing to practise here yet.'));
  runDuel(questions, { course, speakerBtn, targetText, meaningText, onDone: render });
}

/** Choose what to do in a skill. */
function pickActivity(skill) {
  const code = store.get().lang;
  modal((close) => h('div.sheet-body', {},
    h('h2.sheet-title', {}, tr(SKILL_LABEL[skill])),
    h('div.stack-sm', {}, activitiesFor(skill, code).map((a) => h('button.choice', { type: 'button', onclick: () => close(a.id) }, h('span.skill-icon', {}, icon(SKILL_ICON[skill], 22)), h('span', {}, h('b', {}, tr(a.title)), h('span.small.muted', {}, tr(a.note)))))),
    h('button.btn.primary.big.block', { type: 'button', onclick: () => close('mix') }, tr('Mix them all'))), { label: tr(SKILL_LABEL[skill]) })
    .then((a) => a && startSkill(skill, a));
}

function startSkill(skill, activity = 'mix') {
  const s = store.get();
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const session = buildPractice({ course, index, progress: progressOf(ck()), skill, activity, length: s.settings.practiceLength ?? 'short', caps: { ...caps(course), ...deviceCaps(course) } });
  if (!session) return toast(tr('Nothing to practise here yet.'));
  runSession(session, course, index);
}

/** First tries per skill for the current course: counts first, no invented level. */
function skillCard(progress, course) {
  return h('section.card.stack', { 'aria-labelledby': 'skills-title' },
    h('h2.card-title', { id: 'skills-title' }, tr('Your skills: {language}', { language: langName(course) })),
    h('div.stack-sm', {},
      SKILLS.map((k) => {
        const { n, ok, last, percent } = skillSummary(progress.skills?.[k]);
                return h('div.skill-row', {},
          h('b', {}, tr(SKILL_LABEL[k])),
          h('span.small.muted.num', {}, !n ? tr('Not practised yet') : percent == null ? trn(n, '{n} first try so far', '{n} first tries so far') : k === 'speak' ? tr('First tries you rated close: {ok} of {n} ({percent}%)', { ok, n, percent }) : tr('First tries right: {ok} of {n} ({percent}%)', { ok, n, percent })),
          last ? h('span.tiny.faint', {}, tr('Last: {date}', { date: new Date(last).toLocaleDateString(uiLang(), { day: 'numeric', month: 'short' }) })) : null);
      })),
    h('p.tiny.faint', { style: { margin: 0 } }, tr('Counts first tries in Practice. Lessons no longer add to these numbers. Percentages appear after {n} tries. Speaking is your own rating.', { n: MIN_TRIES })),
  );
}

// ---------- Explore ----------
const EN = { lang: 'en', dir: 'ltr' };
function exploreView() {
  const s = store.get();
  const course = state.courses.get(ck());
  const meta = langMeta(s.lang);
  const data = state.insights?.languages?.[s.lang];
  if (!data) return h('div.skeleton');
  const play = (text) => speak(text, course.locale, { rate: store.get().settings.rate });
  // One way to say it: where it is said, the sentence on its writing line, what it means.
  const reg = (r) => h('article.register', {},
    h('p.sender', EN, r.label),
    h('div.row', {}, h('div.grow.stack-sm', {}, targetText(r.text, course), r.roman ? h('span.roman', {}, r.roman) : null), speakerBtn(r.text, course.locale, { small: true, soft: true })),
    h('span.muted', EN, r.meaning),
  );
  return h('div.stack.explore', {},
    h('section.hero.post', { 'aria-labelledby': 'explore-title' },
      h('h1', { id: 'explore-title' }, tr('How {language} really works', { language: langName(meta) })),
      h('p.lede', {}, tr('Short, hand-written guides to the parts textbooks skip: how people actually talk, how words are built, and the habits behind the language.')),
      // Who wrote these guides, and that they are not yet checked: said first, not in a footnote.
      h('p.sender', EN, state.insights.statusNote),
      uiLang() === 'en' ? null : h('p.sender', {}, tr('These guides are in English for now.')),
    ),
    dailyCard(meta, course),
    h('section.card.stack', { 'aria-labelledby': 'reg-title' },
      h('h2.card-title', { id: 'reg-title' }, tr('Two ways to say it')),
      h('div.registers', {}, reg(data.registers.formal), reg(data.registers.casual)),
      h('p.muted.note', EN, data.registers.note),
    ),
    h('section.card.stack', { 'aria-labelledby': 'fam-title' },
      h('h2.card-title', { id: 'fam-title' }, tr('One root, many words: “{meaning}”', { meaning: data.family.gloss })),
      h('p.root.target', { lang: course.locale, dir: course.dir }, data.family.root, data.family.roman ? h('small', {}, data.family.roman) : null),
      h('ul.family', {},
        data.family.words.map((w) => h('li', {}, h('button.w', { type: 'button', onclick: () => play(w.w), 'aria-label': tr('{word}, {meaning}. Play', { word: w.w, meaning: w.m }) },
          h('span.word', {}, h('b', { lang: course.locale, dir: course.dir }, w.w), w.r ? h('span.tiny.faint', {}, w.r) : null),
          h('span.small.muted.grow', EN, w.m),
          h('span.play', { 'aria-hidden': 'true' }, icon('sound', 18)))))),
      h('p.muted.note', EN, data.family.note),
    ),
    h('section.card.stack', { 'aria-labelledby': 'cul-title' },
      h('h2.card-title', { id: 'cul-title' }, tr('Good to know')),
      h('ol.notes', EN, data.culture.map((c) => h('li', {}, c))),
    ),
  );
}

/** One everyday sentence a day, in every language a volunteer translated it into: a postcard. */
function dailyCard(meta, course) {
  if (!state.daily) {
    loadDaily().then(() => route() === 'explore' && !document.querySelector('.session') && render()).catch(() => {});
    return null;
  }
  const s = store.get();
  // Only phrases with both the learner's languages: the meaning is always theirs.
  const phrase = dailyPhrase(state.daily.filter((p) => p[s.lang] && p[s.native]));
  if (!phrase) return null;
  const langs = Object.keys(phrase).filter(langMeta);
  const mCode = s.native;
  const meaning = phrase[mCode];
  // Seeded by the day, so a redraw keeps the same order.
  const rand = rng(Number(dayKey().replaceAll('-', '')));
  const scriptOf = (c) => langMeta(c)?.script;
  const textOf = (code, p = phrase) => h('span', { lang: langMeta(code).locale, dir: langMeta(code).dir, class: 'target' }, p[code]);
  // Guesses share the course's script. Where too few languages do (Thai, Arabic, Hindi...),
  // "which one is Thai?" is answered by the script alone, so the learner instead finds
  // today's meaning among four sentences in their course language.
  const byMeaning = sameScript(phrase, s.lang, scriptOf, [s.native]) < 3;
  const pool = state.daily.filter((p) => p[s.lang] && p[s.native]);
  const mq = byMeaning ? meaningQuiz(pool, phrase, s.lang, rand) : null;
  const choices = mq ? mq.map((p) => ({ right: p === phrase, text: textOf(s.lang, p) }))
    : (phraseQuiz(phrase, s.lang, rand, [s.native], scriptOf) ?? []).map((code) => ({ right: code === s.lang, text: textOf(code) }));
  const all = h('ul.daily-list');
  const showAll = () => all.replaceChildren(...langs.map((code) => {
    const m = langMeta(code);
    return h(`li${code === s.lang ? '.mine' : ''}`, {}, flag(m), h('div.grow', {}, h('b', {}, m.nativeName), textOf(code)), speakerBtn(phrase[code], m.locale, { small: true, soft: true }));
  }));
  // After a guess the buttons are disabled, so focus moves to the result instead of being lost.
  const note = h('p.guess-note', { 'aria-live': 'polite', tabindex: '-1' });
  const copy = h('button.link-btn', { type: 'button', hidden: true, onclick: async () => {
    const text = [meaning, ...langs.map((c) => `${langMeta(c).nativeName}: ${phrase[c]}`), 'Spark Lingo'].join('\n');
    try {
      await navigator.clipboard.writeText(text);
      toast(tr('Copied.'));
    } catch {
      toast(tr('Could not copy on this device.'));
    }
  } }, tr('Copy all'));
  const buttons = choices.map((c, i) => h('button.option', { type: 'button', onclick: () => {
    buttons.forEach((b, j) => {
      b.disabled = true;
      if (choices[j].right) b.classList.add('right');
      else if (j === i) b.classList.add('wrong');
    });
    note.textContent = c.right ? tr('Good guess!') : tr('Now you know.');
    showAll();
    copy.hidden = false;
    note.focus({ preventScroll: true });
  } }, h('span.key', { 'aria-hidden': 'true' }, String(i + 1)), h('span.grow', {}, c.text)));
  return h('section.daily.postcard', { 'aria-labelledby': 'daily-title' },
    h('h2.sender', { id: 'daily-title' }, tr('Phrase of the day')),
    h('span.stamp', { 'aria-hidden': 'true' }, meta.code.toUpperCase()),
    h('p.daily-meaning', { lang: langMeta(mCode)?.locale ?? 'en', dir: langMeta(mCode)?.dir ?? 'ltr' }, meaning),
    h('p.sender', {}, trn(langs.length, 'The same sentence in {n} language, each translated by a volunteer at Tatoeba.', 'The same sentence in {n} languages, each translated by a volunteer at Tatoeba.')),
    h('h3.daily-q', {}, mq ? tr('Which one says this in {language}?', { language: langName(meta) }) : tr('Which one is {language}?', { language: langName(meta) })),
    h('div.options', { role: 'group', 'aria-label': tr('Guesses') }, buttons),
    note, all, copy);
}

// ---------- Profile & settings ----------
function seg(options, value, onPick, label) {
  return h('div.seg', { role: 'group', 'aria-label': label },
    options.map((o) => h('button', { type: 'button', 'aria-pressed': String(o.value === value), onclick: () => onPick(o.value) }, o.label)));
}
function setSetting(k, v) {
  store.update((s) => ((s.settings[k] = v), s));
  if (k === 'theme' || k === 'motion') applyTheme();
  render();
}

async function setAppLanguage(v) {
  store.update((s) => ((s.settings.ui = v), s));
  applyUi(await loadUi());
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
      toast(tr('Progress restored.'));
      boot();
    } catch (err) {
      toast(tr(err.message));
    }
  } });

  return h('div.stack', {},
    h('section.hero.stack', {},
      h('h1', {}, tr('Your learning')),
      h('div.stats', {},
        h('div.stat', {}, h('b', {}, String(totalXp)), h('span', {}, tr('total XP'))),
        h('div.stat', {}, h('b', {}, String(activeDays)), h('span', {}, tr('days practised'))),
        h('div.stat', {}, h('b', {}, String(streak(s.activity))), h('span', {}, tr('day streak'))),
      ),
      h('p.tiny.faint', {}, tr('Lessons need no account: your progress is stored only on this device. Export a backup to move it. Only Sparky, the optional AI partner, uses an account.')),
    ),
    weekCard(s),
    skillCard(progressOf(ck()), state.courses.get(ck())),
    wardrobeCard(s),
    started.some((c) => c.key !== ck()) ? h('section.card.stack', {},
      h('h2.card-title', {}, tr('Your courses')),
      h('div.lang-grid', {}, started.map((c) => langTile(langMeta(c.target), {
        pressed: c.key === ck(), note: tr('from {language}, {progress}', { language: langMeta(c.native).nativeName, progress: courseNote(c.native, c.target) }), onclick: () => switchCourse(c.native, c.target),
      }))),
    ) : null,
    sparkySettings(render),
    h('section.card', { 'aria-labelledby': 'set-title' },
      h('h2.card-title', { id: 'set-title' }, tr('Settings')),
      h('div.setting', {}, h('div', {}, h('span.lbl', {}, tr('I speak')), h('small', { lang: langMeta(s.native).locale }, langMeta(s.native).nativeName)),
        h('button.btn.ghost', { type: 'button', onclick: () => langSheet('speak') }, tr('Change'))),
      s.native === 'en' ? null : h('div.setting', {}, h('div', {}, h('span.lbl', {}, tr('App language')), h('small', {}, tr('Translated by AI and not yet checked by native speakers.'))),
        seg([{ value: 'native', label: langMeta(s.native).nativeName }, { value: 'en', label: 'English' }], s.settings.ui ?? 'native', setAppLanguage, tr('App language'))),
      h('div.setting', {}, h('div', {}, h('span.lbl', {}, tr('Daily goal')), h('small', {}, tr(GOALS.find((g) => g.xp === s.settings.goal)?.note ?? ''))),
        seg(GOALS.map((g) => ({ value: g.xp, label: tr(g.label) })), s.settings.goal, (v) => setSetting('goal', v), tr('Daily goal'))),
      h('div.setting', {}, h('div', {}, h('span.lbl', {}, tr('Weekly target')), h('small', {}, tr('Days a week you aim to learn. Days off within it are rest days.'))),
        seg(WEEK_TARGETS.map((n) => ({ value: n, label: String(n) })), s.settings.weekTarget ?? DEFAULT_WEEK_TARGET, (v) => setSetting('weekTarget', v), tr('Weekly target'))),
      h('div.setting', {}, h('span.lbl', {}, tr('Appearance')),
        seg([{ value: 'system', label: tr('Auto') }, { value: 'light', label: tr('Light') }, { value: 'dark', label: tr('Dark') }], s.settings.theme, (v) => setSetting('theme', v), tr('Appearance'))),
      h('div.setting', {}, h('label', { for: 'rate' }, tr('Speech speed'), h('small', {}, tr('{percent}% of normal', { percent: Math.round(s.settings.rate * 100) }))),
        h('input', { id: 'rate', type: 'range', min: '0.5', max: '1.2', step: '0.05', value: String(s.settings.rate), onchange: (e) => setSetting('rate', Number(e.target.value)) })),
      h('div.setting', {}, h('label', { for: 'hap' }, tr('Vibration'), h('small', {}, tr('A short tap on the microphone and on correct answers, where the device supports it.'))),
        h('input.switch', { id: 'hap', type: 'checkbox', role: 'switch', checked: s.settings.haptics !== false, onchange: (e) => setSetting('haptics', e.target.checked) })),
      h('div.setting', {}, h('label', { for: 'spv' }, tr("Read Sparky's replies aloud")),
        h('input.switch', { id: 'spv', type: 'checkbox', role: 'switch', checked: s.settings.sparkyVoice !== false, onchange: (e) => setSetting('sparkyVoice', e.target.checked) })),
      h('div.setting', {}, h('label', { for: 'motion' }, tr('Reduce motion'), h('small', {}, tr('Gentle fades instead of moving and bouncing. Your phone\'s own setting is always followed.'))),
        h('input.switch', { id: 'motion', type: 'checkbox', role: 'switch', checked: s.settings.motion === 'calm', onchange: (e) => setSetting('motion', e.target.checked ? 'calm' : 'full') })),
      h('div.setting', {}, h('label', { for: 'sfx' }, tr('Sound effects')),
        h('input.switch', { id: 'sfx', type: 'checkbox', role: 'switch', checked: s.settings.sfx, onchange: (e) => setSetting('sfx', e.target.checked) })),
      h('div.setting', {}, h('label', { for: 'spk' }, tr('Speaking practice'),
        h('small', {}, canListen() ? tr("Adds a 'Say it' button after new sentences. Your browser's speech service (e.g. Google or Apple) processes the audio.") : tr('Not supported in this browser.'))),
        h('input.switch', { id: 'spk', type: 'checkbox', role: 'switch', checked: s.settings.speaking && canListen(), disabled: !canListen(), onchange: (e) => setSetting('speaking', e.target.checked) })),
    ),
    h('section.card.stack', { 'aria-labelledby': 'data-title' },
      h('h2.card-title', { id: 'data-title' }, tr('Your data')),
      h('div.row.wrap', {},
        h('button.btn.ghost', { type: 'button', onclick: exportData }, tr('Export backup')),
        h('button.btn.ghost', { type: 'button', onclick: () => (isNativeApp() ? restoreFromPaste(fileInput) : fileInput.click()) }, tr('Restore backup')),
        h('button.btn.ghost', { type: 'button', style: { color: 'var(--bad)' }, onclick: resetData }, tr('Erase everything')),
        fileInput,
      ),
      (s.flags?.length ?? 0) ? h('p.tiny.faint', {}, trn(s.flags.length, '{n} sentence flagged for review. Flags are included in your backup file.', '{n} sentences flagged for review. Flags are included in your backup file.')) : null,
    ),
    h('section.card.stack', { 'aria-labelledby': 'about-title' },
      h('h2.card-title', { id: 'about-title' }, tr('About & sources')),
      h('p.small.muted', {}, trx('Course sentences come from {source}, a collection of sentences and translations written by volunteers, licensed {license}. Spark Lingo removes unsafe or wrong-script sentences, removes duplicates and orders the rest by difficulty. Audio uses the voices installed on your device. The Explore guides are written by our editors and are still awaiting native-speaker review.', {
        source: h('a', { href: 'https://tatoeba.org', target: '_blank', rel: 'noopener' }, 'Tatoeba'),
        license: h('a', { href: 'https://creativecommons.org/licenses/by/2.0/fr/', target: '_blank', rel: 'noopener' }, 'CC BY 2.0 FR'),
      })),
      h('nav.footer-links', { 'aria-label': tr('Legal') },
        h('a', { href: 'legal/privacy.html' }, tr('Privacy')), h('a', { href: 'legal/terms.html' }, tr('Terms')),
        h('a', { href: 'legal/ai-notice.html' }, tr('Sparky AI notice')), h('a', { href: 'legal/voice-notice.html' }, tr('Voice & speech')), h('a', { href: 'legal/data-export.html' }, tr('Your data')), h('a', { href: 'legal/credits.html' }, tr('Credits & licences')), h('a', { href: 'legal/account-deletion.html' }, tr('Deletion'))),
    ),
  );
}

/** This week against the learner's own target. Rest days never break the day streak. */
function weekCard(s) {
  const w = weekView(s.activity, s.settings.weekTarget ?? DEFAULT_WEEK_TARGET, Date.now(), firstDay());
  const STATE = { done: N('practised'), rest: N('rest day'), off: N('day off'), today: N('today'), ahead: N('still to come') };
  return h('section.card.stack', { 'aria-labelledby': 'week-title' },
    h('div.row.between', {}, h('h2.card-title', { id: 'week-title' }, tr('This week')), h('span.small.muted.num', {}, tr('{done} of {target} days', { done: w.done, target: w.target }))),
    h('ol.week', {}, w.days.map((d) => {
      const day = new Date(d.ts);
      return h(`li.${d.state}`, { 'aria-label': `${day.toLocaleDateString(uiLang(), { weekday: 'long' })}: ${tr(STATE[d.state])}` },
        h('span.week-dot', { 'aria-hidden': 'true' }, d.state === 'done' ? icon('check', 16) : null),
        h('small', { 'aria-hidden': 'true' }, day.toLocaleDateString(uiLang(), { weekday: 'narrow' })));
    })),
    h('p.small.muted', { style: { margin: 0 } }, w.met ? tr('Target reached this week. Anything more is a bonus.') : tr('Days off within your target are rest days. Your day streak is counted as before.')));
}

/** Outfits won at landings. Wearing one is the only thing they do. */
function wardrobeCard(s) {
  const { owned, worn: on } = cleanCosmetics(s.cosmetics);
  const wear = (o) => (store.update((st) => ((st.cosmetics = { ...cleanCosmetics(st.cosmetics), worn: o }), st)), render());
  return h('section.card.stack', { 'aria-labelledby': 'wardrobe-title' },
    h('h2.card-title', { id: 'wardrobe-title' }, tr('Wardrobe')),
    owned.length
      ? h('div.wardrobe', { role: 'group', 'aria-label': tr('Wardrobe') },
        [null, ...owned].map((o) => h('button.outfit-pick', { type: 'button', 'aria-pressed': String(on === o), onclick: () => wear(o) },
          h('span.outfit-art', { 'aria-hidden': 'true' }, brandMark(36, 11, o)), h('small', {}, o ? tr(OUTFIT_NAME[o]) : tr('None')))))
      : null,
    h('p.small.muted', { style: { margin: 0 } }, owned.length
      ? tr('Each landing you pass adds one more.')
      : tr('Pass a landing at the top of a flight of stairs to win your first outfit for the climber.')));
}

const isNativeApp = () => !!window.Capacitor?.isNativePlatform?.();

async function exportData() {
  if (isNativeApp()) {
    // The Android WebView cannot save downloads; hand the backup over via the clipboard.
    try {
      await navigator.clipboard.writeText(store.exportJSON());
      toast(tr('Backup copied. Paste it into a note or email to keep it safe.'), 4000);
    } catch {
      toast(tr('Could not copy the backup on this device.'));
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
  const area = h('textarea.type-input', { 'aria-label': tr('Backup text'), placeholder: tr('Paste your Spark Lingo backup here'), spellcheck: 'false' });
  modal((close) =>
    h('div.sheet-body', {},
      h('h2.sheet-title', { text: tr('Restore backup') }),
      area,
      h('div.row.end.wrap', {},
        h('button.btn.ghost', { type: 'button', onclick: () => (close(), fileInput.click()) }, tr('Choose file')),
        h('button.btn.primary', { type: 'button', onclick: () => {
          try {
            store.importJSON(area.value);
            close();
            toast(tr('Progress restored.'));
            boot();
          } catch (err) {
            toast(err instanceof SyntaxError ? tr('That text is not a Spark Lingo backup.') : tr(err.message));
          }
        } }, tr('Restore')),
      ),
    ), { label: tr('Restore backup') });
}

async function resetData() {
  if (await confirmDialog(tr('Erase all progress?'), tr('This deletes every course, streak and setting stored in this browser. It cannot be undone unless you have a backup.'), tr('Erase'), true)) {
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
      h('h1', {}, tr('Learn a language from the way people really speak.')),
      h('p.lead', {}, tr('Short daily lessons built from real sentences, and a memory model that brings each one back just before you forget it.')),
      h('div.promise', {},
        [['conversation', tr('Real sentences, not robot phrases'), tr('Thousands of everyday sentences from the Tatoeba community, filtered and ordered for beginners.')],
          ['memory', tr('Remember what you learn'), tr('Spark uses FSRS, the modern spaced-repetition model, to time every review.')],
          ['explore', tr('See how it really works'), tr('Formal vs. casual speech, word families and culture notes for each language.')],
          ['lockclosed', tr('Private by default'), tr('No sign-up. Your progress stays on your device.')]].map(([ic, t, d]) =>
          h('div', {}, h('span.dot', { 'aria-hidden': 'true' }, icon(ic, 20)), h('span', {}, h('b', {}, t), h('br'), h('span.muted.small', {}, d))))),
      h('div.sticky-cta', {}, h('button.btn.primary.big.block', { type: 'button', onclick: () => mount(onboarding(1, picked)) }, tr('Get started'))),
    ];
  } else if (step === 1) {
    body = [
      h('h1', {}, tr('I speak')),
      h('p.lead', {}, tr('Meanings are shown in this language.')),
      h('div.lang-grid', {}, state.catalog.languages.map((l) => langTile(l, { pressed: picked.native === l.code, onclick: () => speakPicked(l.code, picked) }))),
    ];
  } else if (step === 2) {
    body = [
      h('h1', {}, tr('I want to learn')),
      h('div.lang-grid', {}, targetsFor(picked.native).map((l) => langTile(l, { pressed: picked.lang === l.code, note: courseNote(picked.native, l.code), onclick: () => mount(onboarding(3, { ...picked, lang: l.code })) }))),
      h('button.btn.ghost.block', { type: 'button', onclick: () => mount(onboarding(1, picked)) }, tr('Back')),
    ];
  } else {
    const meta = langMeta(picked.lang);
    body = [
      h('h1', {}, tr('Pick a daily goal')),
      h('p.lead', {}, tr('Little and often beats cramming. You can change this any time.')),
      h('div.choice-grid', { role: 'radiogroup', 'aria-label': tr('Daily goal') },
        GOALS.map((g) => h('button.choice', { type: 'button', role: 'radio', 'aria-checked': String(picked.goal === g.xp), 'aria-pressed': String(picked.goal === g.xp), onclick: () => mount(onboarding(3, { ...picked, goal: g.xp })) },
          h('span.grow', {}, h('b', {}, tr(g.label)), h('span.small.muted', {}, tr(g.note))), h('span.faint.small', {}, `${g.xp} XP`)))),
      h('div.sticky-cta.stack-sm', {},
        h('button.btn.primary.big.block', { type: 'button', onclick: () => finishOnboarding(picked) }, tr('Start learning: {language}', { language: langName(meta) })),
        h('button.btn.ghost.block', { type: 'button', onclick: () => mount(onboarding(2, picked)) }, tr('Back')),
      ),
    ];
  }
  const view = h('div.onboard', {}, step ? steps : null, ...body);
  if (step === 1 || step === 2) requestAnimationFrame(() => revealOnView([...view.querySelectorAll('.lang b')]));
  return view;
}

/** From here on the app speaks the learner's language. */
async function speakPicked(native, picked) {
  const mine = ++choosing;
  const text = await loadUi(native);
  if (mine !== choosing || store.get().onboarded) return;
  applyUi(text);
  mount(onboarding(2, { ...picked, native, lang: picked.lang === native ? null : picked.lang }));
}

async function finishOnboarding({ native, lang, goal }) {
  const mine = ++choosing;
  try {
    await loadAll(native, lang);
  } catch {
    if (mine !== choosing) return null;
    return toast(tr('This course could not be loaded. Check your connection and try again.'));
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
// One unfinished lesson, review or landing is kept on the device (app/session.js).
// One slot per mode, so starting a review never overwrites a lesson's place.
const savedPlace = (mode) => {
  try { return JSON.parse(localStorage.getItem(`${RESUME_KEY}:${mode}`) ?? 'null'); } catch { return null; }
};
const keepPlace = (mode, point) => {
  try { point ? localStorage.setItem(`${RESUME_KEY}:${mode}`, JSON.stringify(point)) : localStorage.removeItem(`${RESUME_KEY}:${mode}`); } catch { /* storage full or blocked: the session still works */ }
};
/** Carry on a saved session of this mode, if there is one. */
function resumeIfSaved(mode, matches = () => true) {
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const saved = resumable(savedPlace(mode), ck(), mode, progressOf(ck()), Date.now(), (id) => index.cards.has(id));
  if (!saved || !matches(saved.session)) return false;
  toast(tr('Picking up where you left off.'));
  runSession(saved.session, course, index, saved.runner);
  return true;
}

function caps(course) {
  return { tts: canSpeak(course.locale), typing: LATIN_TYPING.has(course.code) };
}

function startLesson() {
  if (resumeIfSaved('lesson')) return;
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const session = buildSession({ course, index, progress: progressOf(ck()), mode: 'lesson', caps: caps(course) });
  if (!session) return toast(tr('Course complete. Try a review!'));
  markGuess(session, index.lessons.find((l) => l.id === session.lessonId)?.index ?? 0);
  runSession(session, course, index);
}

function startReview() {
  if (resumeIfSaved('review')) return;
  const course = state.courses.get(ck());
  const index = indexFor(ck());
  const session = buildSession({ course, index, progress: progressOf(ck()), mode: 'review', caps: caps(course) });
  if (!session) return toast(tr('Nothing to review right now.'));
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

function runSession(session, course, index, saved = null) {
  const runner = session.letters ? new LetterRunner(session) : session.words ? new WordRunner(session) : saved ? SessionRunner.restore(session, saved) : new SessionRunner(session);
  const pool = [...index.cards.values()];
  const settings = store.get().settings;
  const rate = settings.rate;
  const play = (text, slow, onend) => speak(text, course.locale, { rate: slow ? 0.6 : rate, onend });
  const sfx = (k) => settings.sfx && chime(k);
  // Correct answers in a row; 'almost' keeps the run, a wrong answer ends it.
  let run = 0;
  state.sitting = sitting(state.sitting);

  const bar = h('i');
  const progressEl = h('div.progress', { role: 'progressbar', 'aria-label': tr('Lesson progress'), 'aria-valuemin': 0, 'aria-valuemax': 100 }, bar);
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
  const root = h('div.session', { role: 'dialog', 'aria-modal': 'true', 'aria-label': session.mode === 'lesson' ? tr('Lesson') : session.mode === 'review' ? tr('Review') : session.mode === 'landing' ? tr('Landing') : tr('Practice') },
    h('div.session-top', {},
      h('button.icon-btn.plain', { type: 'button', 'aria-label': tr('Quit'), onclick: quit }, icon('close', 24)),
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
    // A lesson, review or landing keeps its place: nothing is lost by leaving.
    if (resumePoint(course.key, session, runner) && runner.pos > 0) {
      close();
      // Learn's envelope says "Carry on lesson N" itself, so bring it into view;
      // the other modes need the note.
      // Closing goes back one history step, and the browser restores the old
      // scroll after it, so scroll once that step has landed.
      if (session.mode === 'lesson') {
        scrollTo({ top: 0 });
        return void window.addEventListener('popstate', () => requestAnimationFrame(() => scrollTo({ top: 0 })), { once: true });
      }
      return toast(tr('Your place is saved. Open it again to carry on.'));
    }
    quitting = true;
    const ok = runner.answered === 0 || (await confirmDialog(tr('Quit this session?'), tr('Your answers in this session will not be saved.'), tr('Quit')));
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
    if (runner.pos > 0) {
      const point = resumePoint(course.key, session, runner);
      if (point) keepPlace(session.mode, point);
    }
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
      out.textContent = tr('Listening…');
      try {
        const heard = await listen(course.locale);
        const m = spokenMatch(heard, card.t, course.locale, course.code);
        out.textContent = tr('Heard “{heard}”. {hit} of {total} words matched, in order.', { heard, hit: m.hit, total: m.total });
      } catch (e) {
        out.textContent = e.message === 'not-allowed' ? tr('Microphone permission was denied.') : tr('Didn’t catch that. Try again.');
      }
      btn.disabled = false;
    } }, icon('mic', 20), tr('Say it'));
    return h('div.row.wrap', {}, btn, out);
  }

  // --- Exercise: introduce a new sentence ---
  function intro(item, card) {
    setKind(tr('New sentence'));
    const funny = funnySet(state.funny, course.code).has(card.id) ? h('span.tag.funny', {}, tr('A funny one')) : null;
    const gloss = meaningText('div.gloss', card.g);
    const go = once((viaKey) => (runner.answer('seen'), next(viaKey)));
    const cont = (said) => {
      if (said) stage.append(said);
      setFoot('', h('button.btn.primary.big.block', { type: 'button', onclick: () => go(false) }, tr('Continue')));
      foot.querySelector('button').focus({ preventScroll: true });
      onKey = (e) => e.key === 'Enter' && (e.preventDefault(), go(true));
    };
    play(card.t);
    // A new sentence arrives as a letter: the course stamp, the sentence on its
    // writing line, and who it came from.
    const letter = (...parts) => h('div.intro-card.airmail', {},
      h('span.stamp', { 'aria-hidden': 'true' }, course.code),
      funny, targetText(card.t, course),
      h('div.row', {}, speakerBtn(card.t, course.locale), speakerBtn(card.t, course.locale, { slow: true })),
      ...parts,
      card.custom ? null : h('p.sender', {}, tr('Written by a real person, shared on Tatoeba')));
    if (!item.guess) {
      put(letter(gloss), speakTry(card));
      return cont();
    }
    // Guess first: curiosity before the answer. Any tap reveals it; nothing is scored.
    const options = optionSet(card, 'g');
    const note = h('p.guess-note', { 'aria-live': 'polite' });
    gloss.hidden = true;
    const reveal = once((picked) => {
      buttons.forEach((b, j) => {
        b.disabled = true;
        if (options[j] === card.g) b.classList.add('right');
        else if (j === picked) b.classList.add('wrong');
      });
      gloss.hidden = false;
      note.textContent = picked == null ? tr('Here it is.') : options[picked] === card.g ? tr('Good guess!') : tr('Now you know.');
      if (picked != null && options[picked] === card.g) sfx('good');
      cont(speakTry(card));
    });
    const buttons = options.map((text, i) => h('button.option', { type: 'button', onclick: () => reveal(i) },
      h('span.key', { 'aria-hidden': 'true' }, String(i + 1)), h('span.grow', meaningAttrs(), text)));
    put(letter(gloss),
      h('h2.instruction', {}, tr('What do you think it means? Take a guess')),
      h('div.options', { role: 'group', 'aria-label': tr('Guesses') }, buttons), note);
    setFoot('', h('button.btn.ghost.big.block', { type: 'button', onclick: () => reveal(null) }, tr('Show me')));
    onKey = (e) => {
      if (/^[1-4]$/.test(e.key) && options[Number(e.key) - 1] != null) reveal(Number(e.key) - 1);
      // Enter on a focused guess or speaker button acts on that button.
      else if (e.key === 'Enter' && !e.target.closest?.('button')) (e.preventDefault(), reveal(null));
    };
  }

  // --- Multiple choice (shared) ---
  function choice(item, card, { kind, instruction, prompt, answer, options, optionLang, optionMeaning, optionAttrs }) {
    let picked = null;
    const buttons = options.map((text, i) =>
      h('button.option', { type: 'button', 'aria-pressed': 'false', onclick: () => pick(i) },
        h('span.key', { 'aria-hidden': 'true' }, String(i + 1)),
        h('span.grow', optionLang ? { lang: course.locale, dir: course.dir, class: 'target' } : optionMeaning ? meaningAttrs() : optionAttrs ?? {}, text)));
    const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade(false) }, tr('Check'));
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
    setKind(kind, kind === tr('Try again'));
    put(h('h2.instruction', {}, instruction), prompt, h('div.options', { role: 'group', 'aria-label': tr('Answers') }, buttons));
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
      kind: item.retry ? tr('Try again') : tr('Meaning'),
      instruction: tr('What does this mean?'),
      prompt: h('div.prompt', {}, item.silent ? null : speakerBtn(card.t, course.locale, { small: true }), targetText(card.t, course)),
      answer: card.g,
      options: optionSet(card, 'g'),
      optionMeaning: true,
    });
    if (session.caps.tts && !item.silent) play(card.t);
  }

  function recall(item, card) {
    choice(item, card, {
      kind: tr('Recall'),
      instruction: tr('How do you say this? ({language})', { language: langName(course) }),
      prompt: h('div.prompt', {}, meaningText('div.gloss', card.g)),
      answer: card.t,
      options: optionSet(card, 't'),
      optionLang: true,
    });
  }

  function listenEx(item, card) {
    choice(item, card, {
      kind: tr('Listening'),
      instruction: tr('What did you hear?'),
      prompt: h('div.listen-big', {}, speakerBtn(card.t, course.locale, { label: tr('Play again') }), speakerBtn(card.t, course.locale, { slow: true })),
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
    const line = h(`div.answer-line${rtl}`, { dir: course.dir, 'aria-label': tr('Your answer'), role: 'list' });
    const bank = h(`div.tiles${rtl}`, { dir: course.dir, role: 'group', 'aria-label': tr('Word tiles') });
    const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade(false) }, tr('Check'));
    const tileBtns = tiles.map((t) => h('button.tile', { type: 'button', lang: course.locale, onclick: () => add(t) }, t.text));
    function draw() {
      line.replaceChildren(...chosen.map((t, i) => h('button.tile', { type: 'button', role: 'listitem', lang: course.locale, 'aria-label': tr('{word}, remove', { word: t.text }), onclick: () => remove(i) }, t.text)));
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
    setKind(item.retry ? tr('Try again') : tr('Build it'), !!item.retry);
    put(h('h2.instruction', {}, tr('Put the words in order')), h('div.prompt', {}, meaningText('div.gloss', card.g)), line, bank);
    setFoot('', check);
    onKey = (e) => {
      if (e.key === 'Enter' && chosen.length) (e.preventDefault(), grade(true));
      else if (e.key === 'Backspace' && chosen.length) remove(chosen.length - 1);
    };
  }

  // --- Type the sentence (Latin scripts) ---
  function typeEx(ctx, item, card) {
    typed(ctx, item, card, {
      kind: item.retry ? tr('Try again') : tr('Write it'),
      instruction: tr('Write this ({language})', { language: langName(course) }),
      prompt: h('div.prompt', {}, meaningText('div.gloss', card.g)),
      specialKeys: SPECIAL_KEYS[course.code],
    });
  }

  // --- Feedback after an answer ---
  function feedback(item, card, result, yours = null, note = null, viaKey = false) {
    const good = result !== 'wrong';
    run = result === 'correct' ? run + 1 : good ? run : 0;
    const combo = result === 'correct' && (run === 3 || run % 5 === 0);
    sfx(combo ? 'combo' : good ? 'good' : 'bad');
    if (good) buzz(combo ? [8, 50, 12] : 8, settings);
    if (combo) pop(progressEl);
    if (!good && !prefersReducedMotion()) body.querySelector('.options, .answer-line, .type-input')?.classList.add('shake');
    const title = result === 'correct' ? pick([tr('Nice!'), tr('Correct!'), tr('Great job!'), tr('Spot on!')]) : result === 'almost' ? tr('Almost!') : tr('Not quite');
    announce(good ? title : tr('{title} Correct answer: {answer}, {meaning}', { title, answer: card.t, meaning: card.g }));
    const flag = h('button.link-btn.tiny', { type: 'button', onclick: () => {
      store.update((s) => ((s.flags = [...(s.flags ?? []), { id: card.id, t: card.t, g: card.g, at: Date.now() }]), s));
      flag.replaceWith(h('span.tiny.faint', {}, tr('Thanks, flagged for review.')));
    } }, tr('Report a problem with this sentence'));
    const source = h('a.tiny', { href: tatoebaUrl(card.t, course.code), target: '_blank', rel: 'noopener noreferrer' }, tr('View on Tatoeba'));
    const advance = once((key) => (runner.answer(result), next(key)));
    const cont = h(`button.btn.big.block.${good ? 'primary' : 'ink'}`, { type: 'button', onclick: () => advance(false) }, tr('Continue'));
    setFoot(good ? 'good' : 'bad',
      h('div.verdict', {},
        h('span.mark', { 'aria-hidden': 'true' }, icon(good ? 'check' : 'cross', 22)),
        h('div.grow.stack-sm', {},
          h('h3', {}, title, combo ? h('span.combo', { 'aria-hidden': 'true' }, ` ×${run}`) : null),
          note ? h('span.small', {}, note) : null,
          h('div.row', {}, h('div.grow', {}, targetText(card.letter?.show ?? card.t, course, 'answer'), meaningText('div.small.muted', card.g)), session.letters && !card.say ? null : speakerBtn(card.say ?? card.t, course.locale, { small: true, soft: true })),
          yours && !good ? h('div.small.muted', {}, trx('You wrote: {text}', { text: h('span', { lang: course.locale, dir: course.dir }, yours) })) : null,
          session.letters || session.words ? null : speakTry(card),
          session.letters || session.words ? null : h('details.more', {}, h('summary.tiny', {}, tr('More about this sentence')), h('div.row.wrap', {}, flag, source)),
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
    // The finished session's saved place is no longer needed.
    if (savedPlace(session.mode)?.key === course.key) keepPlace(session.mode, null);
    const now = Date.now();
    const before = streak(store.get().activity, now);
    // A landing passed for the first time gives the climber an outfit.
    const landing = session.landing ? { passed: landingPassed(session.items.length, runner.mistakes.size), outfit: null } : null;
    store.update((st) => {
      st.courses[course.key] = runner.commit(st.courses[course.key] ?? emptyProgress(), now);
      const p = st.courses[course.key];
      if (landing?.passed && !p.landings?.[session.landing]) {
        p.landings = { ...(p.landings ?? {}), [session.landing]: now };
        const wardrobe = cleanCosmetics(st.cosmetics);
        landing.outfit = outfitFor(wardrobe.owned, `${course.key}:${session.landing}`);
        st.cosmetics = landing.outfit ? { owned: [...wardrobe.owned, landing.outfit], worn: landing.outfit } : wardrobe;
      }
      return st;
    });
    state.sitting = sittingEnd(state.sitting, now);
    store.addXp(runner.xp, now);
    const after = streak(store.get().activity, now);
    const newDay = after > before;
    sfx(newDay ? 'milestone' : 'done');
    const acc = Math.round(runner.accuracy * 100);
    const learnedIds = (session.newIds.length ? session.newIds : session.reviewIds.length ? session.reviewIds : [...new Set(session.items.map((i) => i.id))]).slice(0, 3);
    const deck = h('div.deck', { 'aria-hidden': 'true' },
      learnedIds.map((id, i) => {
        const c = index.cards.get(id);
        return h('div.deck-card', { style: { transform: `translateY(${-i * 18}px) translateZ(${-i * 70}px)`, zIndex: String(10 - i), opacity: String(1 - i * 0.18) } },
          targetText(c.t, course), meaningText('span.gloss', c.g));
      }).reverse(),
    );
    // The signature moment: the session is postmarked with the course name and the day.
    const postmark = h('div.postmark', { 'aria-hidden': 'true' },
      h('span', { lang: course.locale, dir: course.dir }, SCRIPT_NAME[course.code] ?? course.nativeName),
      h('span.num', {}, new Intl.DateTimeFormat(uiLang(), { day: 'numeric', month: 'short' }).format(now)));
    const xpEl = h('dd.num', { dir: 'ltr' }, `+${runner.xp}`);
    const accEl = h('dd.num', {}, session.skill === 'speak' ? tr('{done} of {total}', { done: runner.correct, total: runner.answered }) : `${acc}%`);
    const met = session.newIds.length;
    const lessonNote = [trn(met, 'You met {n} new sentence.', 'You met {n} new sentences.'), acc >= 60
      ? tr("Spark will bring each one back just before you're likely to forget it.")
      : tr('The ones you missed come back sooner, so they stick.')].join(' ');
    const mark = h('span.complete-mark', { 'aria-hidden': 'true' }, brandMark(44, 11, worn()));
    // What comes next, from the learner's own schedule; and a break after a long sitting.
    const sentences = !session.letters && !session.words;
    const tomorrow = sentences ? dueByTomorrow(progressOf(course.key), now) : 0;
    const lessonFlight = session.mode === 'lesson' && session.lessonId
      ? flightsOf(index.lessons.filter((l) => l.unitId === index.lessons.find((x) => x.id === session.lessonId)?.unitId)).find((fl) => fl.some((l) => l.id === session.lessonId))
      : null;
    const landingNow = lessonFlight && lessonFlight.length >= 3 && lessonFlight.at(-1).id === session.lessonId && landingOpen(lessonFlight, progressOf(course.key).lessonsDone)
      && !progressOf(course.key).landings?.[landingKey(lessonFlight[0].unitId, Math.floor(lessonFlight[0].index / FLIGHT))];
    const rest = breakDue(state.sitting, now);
    if (rest) state.sitting.told = true;
    const ahead = h('div.tomorrow-box.stack-sm', {},
      landing?.outfit ? h('p.ahead-line.prize', {}, brandMark(28, 11, landing.outfit), h('span', {}, tr('New outfit for your climber: {name}', { name: tr(OUTFIT_NAME[landing.outfit]) }))) : null,
      landingNow ? h('p.ahead-line', {}, icon('flag', 18), h('span', {}, tr('A landing is open at the top of this flight.'))) : null,
      tomorrow ? h('p.ahead-line', {}, icon('memory', 18), h('span', {}, trn(tomorrow, 'By the end of tomorrow, {n} sentence will be ready to review.', 'By the end of tomorrow, {n} sentences will be ready to review.'))) : null,
      rest ? h('p.ahead-line', {}, icon('info', 18), h('span', {}, trn(rest, 'You have been learning for {n} minute. A short break helps it stick.', 'You have been learning for {n} minutes. A short break helps it stick.'))) : null,
    );
    stage = h('div.complete', {},
      mark,
      h('div.deck-wrap', {}, deck, postmark),
      h('h1', {}, landing ? (landing.passed ? tr('Landing passed!') : tr('Not this time')) : session.mode === 'lesson' ? tr('Lesson complete') : session.letters ? tr('Letters practised') : session.words ? tr('Words practised') : session.mode === 'skill' ? tr('Practice complete') : tr('Review complete')),
      h('p.muted', { style: { margin: 0, maxWidth: '40ch' } }, landing
        ? (landing.passed ? tr('You built these sentences from memory, with no choices to lean on.') : tr('Missing some costs nothing. Review this flight and try again whenever you like.'))
        : session.mode === 'lesson'
        ? lessonNote
        : session.words
          ? tr('Words you met come back for review on the Learn page.')
        : session.letters
          ? tr('Letters you met come back for review on the Learn page.')
          : session.mode === 'skill'
          ? tr('Your review dates stay as they were.')
          : tr('Each sentence was rescheduled from how well you remembered it.')),
      h('dl.records', {},
        h('div', {}, h('dt', {}, tr('XP earned')), xpEl),
        h('div', {}, h('dt', {}, session.skill === 'speak' ? tr('you rated close') : tr('accuracy')), accEl),
        h('div', {}, h('dt', {}, tr('day streak')), h('dd.num', {}, String(after))),
      ),
      ahead.childElementCount ? ahead : null,
    );
    latest = stage;
    transition(viaKey).then(() => {
      // The climber jumps and the course colour bursts: bigger on a new streak day.
      jump(mark);
      celebrate(mark, 'var(--accent)', { big: newDay || !!landing?.outfit });
      // The postmark lands once, after the letters settle (a fade with Reduce motion).
      animate(postmark, [
        { opacity: 0, transform: 'rotate(-12deg) scale(1.3)' },
        { opacity: 1, transform: 'rotate(-12deg) scale(1)' },
      ], { duration: DUR.panel, delay: learnedIds.length * 60 + 200, easing: EASE_OUT, fill: 'backwards' });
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
    const note = newDay ? tr('+1 day') : tr('+{xp} XP', { xp: runner.xp });
    const leave = once(() => (close(), showIsland(note)));
    const done = h('button.btn.primary.big.block', { type: 'button', onclick: leave }, tr('Continue'));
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
  const before = climberSpot();
  mount(shell(views[r] && r !== 'letters' && r !== 'words' ? r : 'learn', view()));
  requestAnimationFrame(() => climb(before));
  // Only for the render the tap caused: the tab it named, within a moment.
  const tapped = state.tabTap;
  state.tabTap = null;
  if (tapped && tapped.id === r && Date.now() - tapped.at < 1000) tabTap(document.querySelector('.tab[aria-current="page"] svg'));
  if (state.waveFlag) {
    state.waveFlag = false;
    wave(document.querySelector('.topbar .flag'));
  }
  document.title = `${{ learn: tr('Learn'), letters: tr('Letters'), words: tr('Vocabulary'), review: tr('Practice'), sparky: tr('Sparky'), explore: tr('Explore'), me: tr('Profile') }[r] ?? tr('Learn')} · Spark Lingo`;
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
    applyUi(await loadUi());
    if (langMeta(s.lang) && langMeta(s.native) && s.lang !== s.native) {
      applyLanguage(s.lang);
      await loadAll(s.native, s.lang);
    }
    render();
    loadInsights().then(() => route() === 'explore' && render()).catch(() => {});
    loadFunny().catch(() => {});
    voicesReady().then(() => {
      state.voicesLoaded = true;
      if (!document.querySelector('.session')) render();
    });
  } catch (err) {
    console.error(err);
    mount(h('div.onboard', {}, h('h1', {}, tr('Could not load Spark Lingo')), h('p.lead', {}, tr('Check your connection and try again.')), h('button.btn.primary', { onclick: () => location.reload() }, tr('Retry'))));
  }
}

boot();

// Offline support and "Install app" on Android/desktop browsers. The native
// Android build (Capacitor) already ships every file, so it skips this.
if ('serviceWorker' in navigator && !window.Capacitor && location.protocol !== 'file:') {
  window.addEventListener('load', () => navigator.serviceWorker.register('sw.js').catch(() => {}));
}
