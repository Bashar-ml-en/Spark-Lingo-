import { h, icon, announce, toast, modal, confirmDialog, ring, onBack } from './ui.js';
import { createStore, emptyProgress, streak, dayKey } from './store.js';
import { indexCourse, nextLesson, dueIds, buildSession, SessionRunner, distractors, deckStats, buildTiles, shuffle, rng, reviewType, LATIN_TYPING } from './session.js';
import { tokenize, joinTokens, gradeTyped, spokenMatch, UNSPACED } from './text.js';
import { speak, canSpeak, voicesReady, canListen, listen, chime, stopSpeaking } from './speech.js';
import { maturity } from './fsrs.js';

const store = createStore();
const state = { catalog: null, courses: new Map(), indexes: new Map(), insights: null, voicesLoaded: false };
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
const GLOSS_NAME = { en: 'English', ms: 'Malay' };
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
async function loadCourse(code) {
  if (!state.courses.has(code)) {
    const url = `content/${code}.json`;
    const course = await getJSON(url);
    state.courses.set(code, course);
    // Keep the active course available offline (also covers the first visit,
    // before the service worker controls the page).
    if ('caches' in window && !isNativeApp()) caches.open('runtime-v2').then((c) => c.match(url).then((hit) => hit || c.add(url))).catch(() => {});
    state.indexes.set(code, indexCourse(course));
  }
  return state.courses.get(code);
}
async function loadInsights() {
  state.insights ??= await getJSON('content/insights.json');
  return state.insights;
}
const langMeta = (code) => state.catalog.languages.find((l) => l.code === code);
const progressOf = (code) => store.progress(code);

// ---------- Theme & fonts ----------
function applyTheme() {
  const pref = store.get().settings.theme;
  const dark = pref === 'dark' || (pref === 'system' && matchMedia('(prefers-color-scheme: dark)').matches);
  document.documentElement.dataset.theme = dark ? 'dark' : 'light';
  document.querySelector('meta[name=theme-color]')?.setAttribute('content', dark ? '#17110d' : '#faf5ee');
}
matchMedia('(prefers-color-scheme: dark)').addEventListener('change', applyTheme);

function applyLanguage(code) {
  const fam = SCRIPT_FONTS[code];
  document.documentElement.style.setProperty('--target-font', fam ? `${fam}, var(--font)` : 'var(--font)');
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

function langSheet(onPick) {
  const current = store.get().lang;
  return modal((close) =>
    h('div.sheet-body', {},
      h('h2.sheet-title', { text: 'Choose a language' }),
      h('div.lang-grid', {},
        state.catalog.languages.map((l) => {
          const p = store.get().courses[l.code];
          const started = p && p.lessonsDone.length;
          return h('button.lang', { type: 'button', 'aria-pressed': String(l.code === current), onclick: () => close(l.code) },
            h('span.f', { 'aria-hidden': 'true' }, l.flag),
            h('span.grow', {},
              h('b', { lang: l.locale }, l.nativeName),
              h('small', {}, l.gloss === 'en' ? l.name : `${l.name} · for ${GLOSS_NAME[l.gloss]} speakers`),
              h('small', { style: { display: 'block' } }, started ? `${p.lessonsDone.length} of ${l.lessons} lessons` : `${l.lessons} lessons`),
            ),
          );
        }),
      ),
    ), { label: 'Choose a language' }).then((code) => code && onPick(code));
}

async function switchLanguage(code) {
  store.update((s) => {
    s.lang = code;
    s.courses[code] ??= emptyProgress();
    return s;
  });
  applyLanguage(code);
  await loadCourse(code);
  render();
}

// ---------- Shell ----------
const TABS = [
  { id: 'learn', label: 'Learn', icon: 'learn' },
  { id: 'review', label: 'Review', icon: 'review' },
  { id: 'explore', label: 'Explore', icon: 'explore' },
  { id: 'me', label: 'Profile', icon: 'me' },
];
const route = () => (location.hash.replace(/^#\/?/, '') || 'learn').split('?')[0];

function shell(active, content) {
  const s = store.get();
  const meta = langMeta(s.lang);
  const st = streak(s.activity);
  const due = dueIds(progressOf(s.lang)).length;
  const goal = s.settings.goal;
  const xp = todayXp();
  return h('div.app', {},
    h('header.topbar', {},
      h('a.brand', { href: '#/learn', 'aria-label': 'Spark Lingo home' }, h('span.brand-mark', {}, icon('bolt', 18)), h('span', {}, 'Spark Lingo')),
      h('div.grow'),
      h('button.pill', { type: 'button', onclick: () => langSheet(switchLanguage), 'aria-label': `Language: ${meta.name}. Change language` },
        h('span', { 'aria-hidden': 'true' }, meta.flag), h('span', {}, meta.code.toUpperCase())),
      h(`span.pill${xp ? '' : '.cold'}`, { title: 'Day streak', 'aria-label': `${st} day streak` }, h('span.flame', {}, icon('flame', 18)), String(st)),
      h('span.pill', { title: "Today's goal", 'aria-label': `${xp} of ${goal} XP today` }, ring(xp / goal, 22, 4, ''), `${xp}`),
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
  const course = state.courses.get(s.lang);
  const index = state.indexes.get(s.lang);
  const progress = progressOf(s.lang);
  const meta = langMeta(s.lang);
  const next = nextLesson(index, progress);
  const due = dueIds(progress).length;
  const learned = Object.values(progress.cards).filter((c) => c.state !== 'new').length;
  const done = new Set(progress.lessonsDone);
  const xp = todayXp();

  const nextUnit = next ? course.units[next.unitIndex] : null;
  const hero = h('section.hero.stack', { 'aria-labelledby': 'hero-title' },
    h('div.row.between', {},
      h('div.stack-sm', {},
        h('span.eyebrow', {}, meta.gloss === 'en' ? 'Your course' : `For ${GLOSS_NAME[meta.gloss]} speakers`),
        h('h1', { id: 'hero-title' }, `${meta.name} `, h('span.faint', { lang: meta.locale, style: { fontWeight: 400 } }, meta.nativeName !== meta.name ? meta.nativeName : '')),
      ),
      h('span.flag', { 'aria-hidden': 'true' }, meta.flag),
    ),
    next
      ? h('div.stack-sm', {},
          h('div.muted', {}, `Next up · ${nextUnit.icon} ${nextUnit.title}, lesson ${next.index + 1} of ${nextUnit.lessons.length}`),
          h('button.btn.primary.big.block', { type: 'button', onclick: () => startLesson() }, progress.lessonsDone.length ? 'Continue learning' : 'Start your first lesson'),
          due ? h('button.btn.ghost.block', { type: 'button', onclick: () => startReview() }, `Review ${due} due ${due === 1 ? 'sentence' : 'sentences'} first`) : null,
        )
      : h('div.stack-sm', {},
          h('div.muted', {}, 'You have finished every lesson in this course. Keep your memory fresh with reviews.'),
          h('button.btn.primary.big.block', { type: 'button', disabled: !due, onclick: () => startReview() }, due ? `Review ${due} sentences` : 'Nothing due right now'),
        ),
  );

  const stats = h('section.stats', { 'aria-label': 'Your progress' },
    h('div.stat', {}, h('b', {}, String(streak(s.activity))), h('span', {}, 'day streak')),
    h('div.stat', {}, h('b', {}, String(learned)), h('span', {}, 'sentences learned')),
    h('div.stat', {}, h('b', {}, `${Math.min(100, Math.round((xp / s.settings.goal) * 100))}%`), h('span', {}, "today's goal")),
  );

  const units = course.units.map((u, ui) => {
    const lessons = index.lessons.filter((l) => l.unitIndex === ui);
    const doneN = lessons.filter((l) => done.has(l.id)).length;
    return h('section.card.unit', { 'aria-labelledby': `u-${u.id}` },
      h('div.unit-head', {},
        h('div.unit-icon', { 'aria-hidden': 'true' }, u.icon),
        h('div.grow.stack-sm', {},
          h('h2.card-title', { id: `u-${u.id}` }, `Unit ${ui + 1} · ${u.title}`),
          h('div.unit-bar', { role: 'progressbar', 'aria-valuemin': 0, 'aria-valuemax': lessons.length, 'aria-valuenow': doneN, 'aria-label': `${doneN} of ${lessons.length} lessons done` },
            h('i', { style: { width: `${(doneN / lessons.length) * 100}%` } })),
        ),
        h('span.tiny.faint', {}, `${doneN}/${lessons.length}`),
      ),
      h('div.lessons', {},
        lessons.map((l) => {
          const isDone = done.has(l.id);
          const isCur = next && next.id === l.id;
          const label = `Lesson ${l.index + 1}${isDone ? ', completed. Practise again' : isCur ? ', start' : ', locked'}`;
          return h(`button.node${isDone ? '.done' : isCur ? '.current' : '.locked'}`, {
            type: 'button',
            'aria-label': label,
            'aria-disabled': !isDone && !isCur ? 'true' : null,
            onclick: () => (isCur ? startLesson() : isDone ? startPractice(l) : toast('Finish the lessons before this one first.')),
          }, isDone ? icon('check', 22) : isCur ? icon('star', 22) : String(l.index + 1));
        }),
      ),
    );
  });

  return [
    h('div.stack', {}, hero, stats, h('h2.section-title', {}, 'Your path'), ...units, sourceNote(course)),
  ];
}

function sourceNote(course) {
  return h('p.tiny.faint', {},
    'Sentences: ', h('a', { href: course.source.url, target: '_blank', rel: 'noopener' }, course.source.name),
    ' contributors, ', h('a', { href: course.source.licenseUrl, target: '_blank', rel: 'noopener' }, course.source.license),
    '. Filtered for beginners and ordered by difficulty by Spark Lingo.');
}

// ---------- Review ----------
function reviewView() {
  const s = store.get();
  const progress = progressOf(s.lang);
  const due = dueIds(progress).length;
  const { counts, forecast } = deckStats(progress);
  const max = Math.max(1, ...forecast);
  const days = forecast.map((n, i) => {
    const d = new Date();
    d.setDate(d.getDate() + i);
    return { n, label: i === 0 ? 'Today' : d.toLocaleDateString(undefined, { weekday: 'short' }) };
  });
  return h('div.stack', {},
    h('section.hero.stack', {},
      h('span.eyebrow', {}, 'Spaced review'),
      h('h1', {}, due ? `${due} ${due === 1 ? 'sentence is' : 'sentences are'} ready` : 'All caught up'),
      h('p.muted', {}, due
        ? 'These are the sentences you are most likely to forget right now. Reviewing them today locks them in for longer.'
        : counts.learning + counts.young + counts.mature
          ? 'Nothing is due. Come back later, or learn something new.'
          : 'Finish a lesson and the sentences you learn will show up here when it is time to review them.'),
      h('button.btn.primary.big.block', { type: 'button', disabled: !due, onclick: () => startReview() }, due ? 'Start review' : 'Nothing due'),
    ),
    h('section.card.stack', { 'aria-labelledby': 'mem-title' },
      h('h2.card-title', { id: 'mem-title' }, 'Your memory'),
      h('div.legend', {},
        [['learning', 'Learning'], ['young', 'Young'], ['mature', 'Mature'], ['new', 'Not started']].map(([k, label]) =>
          h('div', {}, h('b', {}, String(k === 'new' ? Math.max(0, state.indexes.get(s.lang).cards.size - (counts.learning + counts.young + counts.mature)) : counts[k])), h('span.tiny.faint', {}, label))),
      ),
      h('p.tiny.faint', {}, 'Young: remembered for under 3 weeks. Mature: stable for 3 weeks or more.'),
    ),
    h('section.card.stack', { 'aria-labelledby': 'fc-title' },
      h('h2.card-title', { id: 'fc-title' }, 'Coming up this week'),
      h('div.bars', { role: 'list' },
        days.map((d) => h('div.bar', { role: 'listitem', 'aria-label': `${d.label}: ${d.n} reviews` },
          h('b', {}, String(d.n)), h('i', { style: { height: `${(d.n / max) * 80}px` } }), h('small', {}, d.label)))),
    ),
    h('section.notice', {}, icon('info', 18),
      h('span', {}, 'Spark schedules reviews with FSRS, an open-source memory model. It aims for a 90% chance you still remember each sentence when it comes back. Every number here comes from your own answers on this device.')),
  );
}

// ---------- Explore ----------
function exploreView() {
  const s = store.get();
  const course = state.courses.get(s.lang);
  const meta = langMeta(s.lang);
  const data = state.insights?.languages?.[s.lang];
  if (!data) return h('div.skeleton');
  const reg = (r) => h('div.register', {},
    h('span.label', {}, r.label),
    h('div.row', {}, h('div.grow.stack-sm', {}, targetText(r.text, course), r.roman ? h('span.roman', {}, r.roman) : null), speakerBtn(r.text, course.locale, { small: true })),
    h('span.muted', {}, r.meaning),
  );
  return h('div.stack', {},
    h('section.hero.stack', {},
      h('span.eyebrow', {}, 'Explore'),
      h('h1', {}, `How ${meta.name} really works`),
      h('p.muted', {}, 'Short, hand-written guides to the parts textbooks skip: how people actually talk, how words are built, and the habits behind the language.'),
    ),
    h('section.card.stack', { 'aria-labelledby': 'reg-title' },
      h('div.stack-sm', {}, h('span.eyebrow', {}, 'Two ways to say it'), h('h2.card-title', { id: 'reg-title' }, 'Textbook vs. the street')),
      reg(data.registers.formal), reg(data.registers.casual),
      h('p.muted', {}, data.registers.note),
    ),
    h('section.card.stack', { 'aria-labelledby': 'fam-title' },
      h('div.stack-sm', {}, h('span.eyebrow', {}, 'Word family'), h('h2.card-title', { id: 'fam-title' }, `One root, many words: “${data.family.gloss}”`)),
      h('div', {}, h('span.root-chip.target', { lang: course.locale, dir: course.dir }, data.family.root, data.family.roman ? h('small', { style: { fontSize: '0.9rem', fontWeight: 600 } }, data.family.roman) : null)),
      h('div.family', {},
        data.family.words.map((w) => h('button.w', { type: 'button', onclick: () => speak(w.w, course.locale, { rate: store.get().settings.rate }), 'aria-label': `${w.w}, ${w.m}. Play` },
          h('b', { lang: course.locale, dir: course.dir }, w.w), w.r ? h('span.tiny.faint', {}, w.r) : null, h('span.small.muted', {}, w.m)))),
      h('p.muted', {}, data.family.note),
    ),
    h('section.card.stack', { 'aria-labelledby': 'cul-title' },
      h('div.stack-sm', {}, h('span.eyebrow', {}, 'Good to know'), h('h2.card-title', { id: 'cul-title' }, 'Culture & habits')),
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
  const started = state.catalog.languages.filter((l) => s.courses[l.code]?.lessonsDone?.length);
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
      h('span.eyebrow', {}, 'Profile'),
      h('h1', {}, 'Your learning'),
      h('div.stats', {},
        h('div.stat', {}, h('b', {}, String(totalXp)), h('span', {}, 'total XP')),
        h('div.stat', {}, h('b', {}, String(activeDays)), h('span', {}, 'days practised')),
        h('div.stat', {}, h('b', {}, String(streak(s.activity))), h('span', {}, 'day streak')),
      ),
      h('p.tiny.faint', {}, 'No account needed. Your progress is stored only in this browser. Export a backup to move it to another device.'),
    ),
    started.length > 1 ? h('section.card.stack', {},
      h('h2.card-title', {}, 'Your courses'),
      h('div.lang-grid', {}, started.map((l) => h('button.lang', { type: 'button', 'aria-pressed': String(l.code === s.lang), onclick: () => switchLanguage(l.code) },
        h('span.f', { 'aria-hidden': 'true' }, l.flag), h('span', {}, h('b', {}, l.name), h('small', {}, `${s.courses[l.code].lessonsDone.length} of ${l.lessons} lessons`))))),
    ) : null,
    h('section.card', { 'aria-labelledby': 'set-title' },
      h('h2.card-title', { id: 'set-title' }, 'Settings'),
      h('div.setting', {}, h('div', {}, h('span.lbl', {}, 'Daily goal'), h('small', {}, GOALS.find((g) => g.xp === s.settings.goal)?.note ?? '')),
        seg(GOALS.map((g) => ({ value: g.xp, label: g.label })), s.settings.goal, (v) => setSetting('goal', v), 'Daily goal')),
      h('div.setting', {}, h('span.lbl', {}, 'Appearance'),
        seg([{ value: 'system', label: 'Auto' }, { value: 'light', label: 'Light' }, { value: 'dark', label: 'Dark' }], s.settings.theme, (v) => setSetting('theme', v), 'Appearance')),
      h('div.setting', {}, h('label', { for: 'rate' }, 'Speech speed', h('small', {}, `${Math.round(s.settings.rate * 100)}% of normal`)),
        h('input', { id: 'rate', type: 'range', min: '0.5', max: '1.2', step: '0.05', value: String(s.settings.rate), onchange: (e) => setSetting('rate', Number(e.target.value)) })),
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
        h('a', { href: 'legal/voice-notice.html' }, 'Voice & speech'), h('a', { href: 'legal/data-export.html' }, 'Your data'), h('a', { href: 'legal/credits.html' }, 'Credits & licences'), h('a', { href: 'legal/account-deletion.html' }, 'Deletion')),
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
    store.reset();
    location.hash = '';
    boot();
  }
}

// ---------- Onboarding ----------
function onboarding(step = 0, picked = { lang: null, goal: 50 }) {
  const steps = h('div.steps', { 'aria-hidden': 'true' }, [0, 1, 2].map((i) => h(`i${i <= step ? '.on' : ''}`)));
  let body;
  if (step === 0) {
    body = [
      h('div.brand', {}, h('span.brand-mark', {}, icon('bolt', 18)), 'Spark Lingo'),
      h('h1', {}, 'Learn a language from the way people really speak.'),
      h('p.lead', {}, 'Short daily lessons built from real sentences, and a memory engine that brings each one back just before you forget it.'),
      h('div.promise', {},
        [['🗣️', 'Real sentences, not robot phrases', 'Thousands of everyday sentences from the Tatoeba community, filtered and ordered for beginners.'],
          ['🧠', 'Remember what you learn', 'Spark uses FSRS, the modern spaced-repetition model, to time every review.'],
          ['🔍', 'See how it really works', 'Formal vs. casual speech, word families and culture notes for each language.'],
          ['🔒', 'Private by default', 'No sign-up. Your progress stays on your device.']].map(([e, t, d]) =>
          h('div', {}, h('span.dot', { 'aria-hidden': 'true' }, e), h('span', {}, h('b', {}, t), h('br'), h('span.muted.small', {}, d))))),
      h('div.sticky-cta', {}, h('button.btn.primary.big.block', { type: 'button', onclick: () => mount(onboarding(1, picked)) }, 'Get started')),
    ];
  } else if (step === 1) {
    body = [
      h('h1', {}, 'What do you want to learn?'),
      h('div.lang-grid', {},
        state.catalog.languages.map((l) => h('button.lang', { type: 'button', 'aria-pressed': String(picked.lang === l.code), onclick: () => mount(onboarding(2, { ...picked, lang: l.code })) },
          h('span.f', { 'aria-hidden': 'true' }, l.flag),
          h('span', {}, h('b', { lang: l.locale }, l.name), h('small', {}, l.gloss === 'en' ? l.nativeName : `for ${GLOSS_NAME[l.gloss]} speakers`))))),
    ];
  } else {
    const meta = langMeta(picked.lang);
    body = [
      h('h1', {}, 'Pick a daily goal'),
      h('p.lead', {}, `Little and often beats cramming. You can change this any time.`),
      h('div.choice-grid', { role: 'radiogroup', 'aria-label': 'Daily goal' },
        GOALS.map((g) => h('button.choice', { type: 'button', role: 'radio', 'aria-checked': String(picked.goal === g.xp), 'aria-pressed': String(picked.goal === g.xp), onclick: () => mount(onboarding(2, { ...picked, goal: g.xp })) },
          h('span.grow', {}, h('b', {}, g.label), h('span.small.muted', {}, g.note)), h('span.faint.small', {}, `${g.xp} XP`)))),
      h('div.sticky-cta.stack-sm', {},
        h('button.btn.primary.big.block', { type: 'button', onclick: () => finishOnboarding(picked) }, `Start learning ${meta.name}`),
        h('button.btn.ghost.block', { type: 'button', onclick: () => mount(onboarding(1, picked)) }, 'Back'),
      ),
    ];
  }
  return h('div.onboard', {}, step ? steps : null, ...body);
}

async function finishOnboarding({ lang, goal }) {
  store.update((s) => {
    s.onboarded = true;
    s.lang = lang;
    s.settings.goal = goal;
    s.courses[lang] ??= emptyProgress();
    return s;
  });
  applyLanguage(lang);
  await loadCourse(lang);
  location.hash = '#/learn';
  render();
  startLesson();
}

// ---------- Sessions ----------
function caps(course) {
  return { tts: canSpeak(course.locale), typing: LATIN_TYPING.has(course.code) };
}

function startLesson() {
  const s = store.get();
  const course = state.courses.get(s.lang);
  const index = state.indexes.get(s.lang);
  const session = buildSession({ course, index, progress: progressOf(s.lang), mode: 'lesson', caps: caps(course) });
  if (!session) return toast('Course complete. Try a review!');
  runSession(session, course, index);
}

function startReview() {
  const s = store.get();
  const course = state.courses.get(s.lang);
  const index = state.indexes.get(s.lang);
  const session = buildSession({ course, index, progress: progressOf(s.lang), mode: 'review', caps: caps(course) });
  if (!session) return toast('Nothing to review right now.');
  runSession(session, course, index);
}

function startPractice(lesson) {
  const s = store.get();
  const course = state.courses.get(s.lang);
  const index = state.indexes.get(s.lang);
  const progress = progressOf(s.lang);
  const rand = rng(Date.now());
  const c = caps(course);
  const ids = shuffle(lesson.cards, rand);
  const session = { mode: 'practice', lessonId: null, code: course.code, items: ids.map((id) => ({ type: reviewType(progress.cards[id], { ...c, typing: c.typing }, rand), id, review: true })), newIds: [], reviewIds: ids, caps: c };
  runSession(session, course, index);
}

function runSession(session, course, index) {
  const runner = new SessionRunner(session);
  const pool = [...index.cards.values()];
  const settings = store.get().settings;
  const rate = settings.rate;
  const play = (text, slow) => speak(text, course.locale, { rate: slow ? 0.6 : rate });
  const sfx = (k) => settings.sfx && chime(k);

  const bar = h('i');
  const progressEl = h('div.progress', { role: 'progressbar', 'aria-label': 'Lesson progress', 'aria-valuemin': 0, 'aria-valuemax': 100 }, bar);
  const body = h('div.session-body', { 'aria-live': 'polite' });
  const foot = h('div.session-foot');
  const root = h('div.session', { role: 'dialog', 'aria-modal': 'true', 'aria-label': session.mode === 'lesson' ? 'Lesson' : 'Review' },
    h('div.session-top', {},
      h('button.icon-btn.plain', { type: 'button', 'aria-label': 'Quit', onclick: quit }, icon('close', 24)),
      progressEl,
    ),
    body, foot);
  document.body.append(root);
  document.body.style.overflow = 'hidden';

  let onKey = null;
  const keyHandler = (e) => onKey?.(e);
  window.addEventListener('keydown', keyHandler);
  let quitting = false;
  const releaseBack = onBack(() => quit());

  function close() {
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

  const put = (...nodes) => body.append(...nodes.filter((n) => n != null && n !== false));
  const setFoot = (cls, ...children) => {
    foot.className = `session-foot ${cls}`;
    foot.replaceChildren(h('div.inner', {}, ...children));
  };

  function next() {
    const p = runner.progress;
    bar.style.width = `${p * 100}%`;
    progressEl.setAttribute('aria-valuenow', String(Math.round(p * 100)));
    if (runner.done) return finish();
    const item = runner.current;
    const card = index.cards.get(item.id);
    body.replaceChildren();
    body.scrollTop = 0;
    const renderers = { intro, meaning, recall, listen: listenEx, build, type: typeEx };
    let type = item.type;
    if (type === 'listen' && !session.caps.tts) type = 'meaning';
    if (type === 'build' && tokenize(card.t, course.locale, course.code).length < 2) type = 'recall';
    renderers[type](item, card);
  }

  function speakTry(card) {
    if (!(settings.speaking && canListen())) return null;
    const out = h('span.small.muted', { 'aria-live': 'polite' });
    const btn = h('button.btn.ghost', { type: 'button', onclick: async () => {
      btn.disabled = true;
      out.textContent = 'Listening…';
      try {
        const heard = await listen(course.locale);
        const m = spokenMatch(heard, card.t, course.locale, course.code);
        out.textContent = `Heard “${heard}”. ${m.hit} of ${m.total} words matched.`;
      } catch (e) {
        out.textContent = e.message === 'not-allowed' ? 'Microphone permission was denied.' : 'Didn’t catch that. Try again.';
      }
      btn.disabled = false;
    } }, icon('mic', 20), 'Say it');
    return h('div.row.wrap', {}, btn, out);
  }

  // --- Exercise: introduce a new sentence ---
  function intro(item, card) {
    put(
      h('span.kind', {}, 'New sentence'),
      h('div.intro-card', {},
        h('span.new-tag', {}, 'NEW'),
        targetText(card.t, course),
        h('div.row', {}, speakerBtn(card.t, course.locale), speakerBtn(card.t, course.locale, { slow: true })),
        h('div.gloss', {}, card.g),
      ),
      speakTry(card),
    );
    play(card.t);
    const go = () => (runner.answer('seen'), next());
    setFoot('', h('button.btn.primary.big.block', { type: 'button', onclick: go }, 'Continue'));
    foot.querySelector('button').focus({ preventScroll: true });
    onKey = (e) => e.key === 'Enter' && (e.preventDefault(), go());
  }

  // --- Multiple choice (shared) ---
  function choice(item, card, { kind, instruction, prompt, answer, options, optionLang }) {
    let picked = null;
    const buttons = options.map((text, i) =>
      h('button.option', { type: 'button', 'aria-pressed': 'false', onclick: () => pick(i) },
        h('span.key', { 'aria-hidden': 'true' }, String(i + 1)),
        h('span.grow', optionLang ? { lang: course.locale, dir: course.dir, class: 'target' } : {}, text)));
    const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade() }, 'Check');
    function pick(i) {
      picked = i;
      buttons.forEach((b, j) => b.setAttribute('aria-pressed', String(i === j)));
      check.disabled = false;
    }
    function grade() {
      if (picked == null) return;
      const ok = options[picked] === answer;
      buttons.forEach((b, j) => {
        b.disabled = true;
        if (options[j] === answer) b.classList.add('right');
        else if (j === picked) b.classList.add('wrong');
      });
      feedback(item, card, ok ? 'correct' : 'wrong');
    }
    put(h('span.kind', {}, kind), h('h2.instruction', {}, instruction), prompt, h('div.options', { role: 'group', 'aria-label': 'Answers' }, buttons));
    setFoot('', check);
    onKey = (e) => {
      if (/^[1-4]$/.test(e.key) && options[Number(e.key) - 1] != null) pick(Number(e.key) - 1);
      else if (e.key === 'Enter') (e.preventDefault(), grade());
    };
  }

  const optionSet = (card, field) => {
    const sameUnit = pool.filter((c) => c.unitId === card.unitId && c.id !== card.id);
    const wrong = distractors(card, sameUnit.length >= 6 ? sameUnit : pool, 3, field, course.code);
    return shuffle([card[field], ...wrong]);
  };

  function meaning(item, card) {
    choice(item, card, {
      kind: item.retry ? 'Try again' : 'Meaning',
      instruction: 'What does this mean?',
      prompt: h('div.prompt', {}, speakerBtn(card.t, course.locale, { small: true }), targetText(card.t, course)),
      answer: card.g,
      options: optionSet(card, 'g'),
    });
    if (session.caps.tts) play(card.t);
  }

  function recall(item, card) {
    choice(item, card, {
      kind: 'Recall',
      instruction: `How do you say this in ${course.name}?`,
      prompt: h('div.prompt', {}, h('div.gloss', {}, card.g)),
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
    const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade() }, 'Check');
    const tileBtns = tiles.map((t) => h('button.tile', { type: 'button', lang: course.locale, onclick: () => add(t) }, t.text));
    function draw() {
      line.replaceChildren(...chosen.map((t, i) => h('button.tile', { type: 'button', role: 'listitem', lang: course.locale, 'aria-label': `${t.text}, remove`, onclick: () => remove(i) }, t.text)));
      tileBtns.forEach((b, i) => b.classList.toggle('used', chosen.includes(tiles[i])));
      check.disabled = !chosen.length;
    }
    const add = (t) => !chosen.includes(t) && (chosen.push(t), draw());
    const remove = (i) => (chosen.splice(i, 1), draw());
    function grade() {
      const ok = chosen.map((t) => t.text).join('\u0000') === tokens.join('\u0000');
      [...line.children, ...tileBtns].forEach((b) => (b.disabled = true));
      feedback(item, card, ok ? 'correct' : 'wrong', ok ? null : joinTokens(chosen.map((t) => t.text), course.code));
    }
    bank.append(...tileBtns);
    put(h('span.kind', {}, 'Build it'), h('h2.instruction', {}, 'Put the words in order'), h('div.prompt', {}, h('div.gloss', {}, card.g)), line, bank);
    setFoot('', check);
    onKey = (e) => {
      if (e.key === 'Enter' && chosen.length) (e.preventDefault(), grade());
      else if (e.key === 'Backspace' && chosen.length) remove(chosen.length - 1);
    };
  }

  // --- Type the sentence (Latin scripts) ---
  function typeEx(item, card) {
    const input = h('textarea.type-input', { 'aria-label': `Type in ${course.name}`, lang: course.locale, dir: course.dir, autocapitalize: 'off', autocomplete: 'off', spellcheck: 'false', placeholder: `Type in ${course.name}…` });
    const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade() }, 'Check');
    input.addEventListener('input', () => (check.disabled = !input.value.trim()));
    const keys = SPECIAL_KEYS[course.code];
    const special = keys ? h('div.special-keys', { 'aria-label': 'Special characters' }, keys.map((k) => h('button', { type: 'button', onclick: () => {
      const { selectionStart: a, selectionEnd: b, value } = input;
      input.value = value.slice(0, a) + k + value.slice(b);
      input.selectionStart = input.selectionEnd = a + k.length;
      input.focus();
      input.dispatchEvent(new Event('input'));
    } }, k))) : null;
    function grade() {
      const g = gradeTyped(input.value, card.t, course.code);
      input.disabled = true;
      const note = g === 'accent' ? 'Watch the accents.' : g === 'typo' ? 'Check the spelling.' : null;
      feedback(item, card, g === 'exact' ? 'correct' : g === 'wrong' ? 'wrong' : 'almost', g === 'wrong' ? input.value : null, note);
    }
    put(h('span.kind', {}, 'Write it'), h('h2.instruction', {}, `Write this in ${course.name}`), h('div.prompt', {}, h('div.gloss', {}, card.g)), input, special);
    setFoot('', check);
    setTimeout(() => input.focus(), 50);
    onKey = (e) => {
      if (e.key === 'Enter' && !e.shiftKey && input.value.trim() && !input.disabled) (e.preventDefault(), grade());
    };
  }

  // --- Feedback after an answer ---
  function feedback(item, card, result, yours = null, note = null) {
    const good = result !== 'wrong';
    sfx(good ? 'good' : 'bad');
    if (!good) body.querySelector('.options, .answer-line, .type-input')?.classList.add('shake');
    const title = result === 'correct' ? pick(['Nice!', 'Correct!', 'Great job!', 'Spot on!']) : result === 'almost' ? 'Almost!' : 'Not quite';
    announce(`${title}. ${good ? '' : `Correct answer: ${card.t}, ${card.g}`}`);
    const flag = h('button.link-btn.tiny', { type: 'button', onclick: () => {
      store.update((s) => ((s.flags = [...(s.flags ?? []), { id: card.id, t: card.t, g: card.g, at: Date.now() }]), s));
      flag.replaceWith(h('span.tiny.faint', {}, 'Thanks, flagged for review.'));
    } }, 'Report a problem with this sentence');
    const source = h('a.tiny', { href: tatoebaUrl(card.t, course.code), target: '_blank', rel: 'noopener noreferrer' }, 'View on Tatoeba');
    const cont = h(`button.btn.big.block${good ? '.primary' : '.danger'}`, { type: 'button', onclick: () => (runner.answer(result), next()) }, 'Continue');
    setFoot(good ? 'good' : 'bad',
      h('div.verdict', {},
        h('span.mark', { 'aria-hidden': 'true' }, icon(good ? 'check' : 'cross', 22)),
        h('div.grow.stack-sm', {},
          h('h3', {}, title),
          note ? h('span.small', {}, note) : null,
          h('div.row', {}, h('div.grow', {}, targetText(card.t, course, 'answer'), h('div.small.muted', {}, card.g)), speakerBtn(card.t, course.locale, { small: true, soft: true })),
          yours && !good ? h('div.small.muted', {}, 'You wrote: ', h('span', { lang: course.locale, dir: course.dir }, yours)) : null,
          speakTry(card),
          h('div.row.wrap', {}, flag, source),
        ),
      ),
      cont,
    );
    cont.focus({ preventScroll: true });
    if (session.caps.tts) play(card.t);
    onKey = (e) => e.key === 'Enter' && (e.preventDefault(), cont.click());
  }

  function finish() {
    onKey = null;
    const now = Date.now();
    const before = streak(store.get().activity, now);
    store.update((s) => {
      s.courses[course.code] = runner.commit(s.courses[course.code] ?? emptyProgress(), now);
      return s;
    });
    store.addXp(runner.xp, now);
    const after = streak(store.get().activity, now);
    sfx('done');
    const acc = Math.round(runner.accuracy * 100);
    body.replaceChildren(
      h('div.complete', {},
        h('div.big-emoji', { 'aria-hidden': 'true' }, acc >= 90 ? '🌟' : acc >= 70 ? '🔥' : '💪'),
        h('h1.display', {}, session.mode === 'lesson' ? 'Lesson complete!' : 'Review complete!'),
        h('p.muted', {}, session.mode === 'lesson'
          ? `You learned ${session.newIds.length} new sentences. Spark will bring them back for review when you're about to forget them.`
          : 'Each sentence has been rescheduled based on how well you remembered it.'),
        h('div.stats', {},
          h('div.stat', {}, h('b', {}, `+${runner.xp}`), h('span', {}, 'XP')),
          h('div.stat', {}, h('b', {}, `${acc}%`), h('span', {}, 'accuracy')),
          h('div.stat', {}, h('b', {}, String(after)), h('span', {}, after > before ? 'streak +1!' : 'day streak')),
        ),
      ),
    );
    bar.style.width = '100%';
    const done = h('button.btn.primary.big.block', { type: 'button', onclick: close }, 'Continue');
    setFoot('', done);
    done.focus();
    onKey = (e) => e.key === 'Enter' && (e.preventDefault(), close());
  }

  next();
}

const pick = (arr) => arr[Math.floor(Math.random() * arr.length)];

// ---------- Render ----------
function mount(node) {
  $root.replaceChildren(node);
}

function render() {
  const s = store.get();
  if (!s.onboarded || !s.lang || !state.courses.has(s.lang)) {
    mount(onboarding());
    return;
  }
  const r = route();
  const views = { learn: learnView, review: reviewView, explore: exploreView, me: meView };
  const view = views[r] ?? learnView;
  mount(shell(views[r] ? r : 'learn', view()));
  document.title = `${{ learn: 'Learn', review: 'Review', explore: 'Explore', me: 'Profile' }[r] ?? 'Learn'} · Spark Lingo`;
}

window.addEventListener('hashchange', () => {
  render();
  document.getElementById('main')?.focus({ preventScroll: true });
  scrollTo(0, 0);
});

async function boot() {
  applyTheme();
  try {
    await loadCatalog();
    const s = store.get();
    if (s.lang && langMeta(s.lang)) {
      applyLanguage(s.lang);
      await loadCourse(s.lang);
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
