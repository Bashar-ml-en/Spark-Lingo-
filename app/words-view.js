// Vocabulary: the word list page and the word exercises.

import { h, icon, toast, meaningText } from './ui.js';
import { allWords, groupDone, nextWordGroup, dueWords, understood, canProduce, wordState, wordOptions, gradeWord, bareWord, wordAt } from './words.js';
import { typed } from './exercises.js';
import { shuffle } from './session.js';
import { langName, tr, N } from './i18n.js';
import { picks, stairs, switcher } from './stairs.js';

export const WORDS_NOTE = N('These word lists have not yet been checked by a native speaker.');

/** Header of the vocabulary page. The steps below are the way in. */
export function wordsSummary({ words, progress, onReview }) {
  const items = allWords(words);
  const know = items.filter((i) => understood(progress, i)).length;
  const say = items.filter((i) => canProduce(progress, i)).length;
  const due = dueWords(words, progress).length;
  return h('section.hero.stack-sm', { 'aria-labelledby': 'words-title' },
    h('div.row.between.wrap', {}, h('h1', { id: 'words-title' }, tr('Vocabulary')), h('span.small.muted.num', {}, tr('{done} of {total} met', { done: know, total: items.length }))),
    h('p.small.muted.num', { style: { margin: 0 } }, know ? tr('Met: {met}. Written yourself: {written}.', { met: know, written: say }) : tr('Everyday words, five at a time, by topic.')),
    due ? h('div.row', {}, h('button.btn.primary', { type: 'button', onclick: onReview }, tr('Review {n}', { n: due }))) : null);
}

/** Topics as stairs. Every topic is open; the next unfinished one is marked. */
export function wordsStairs({ words, progress, climb, onGroup }) {
  const next = nextWordGroup(words, progress);
  return stairs({
    key: `${climb}:words`, label: tr('Vocabulary'),
    steps: words.groups.map((g) => {
      const p = groupDone(g, progress);
      const title = tr(g.title);
      return {
        id: g.id, title, state: p.done ? 'done' : g === next ? 'current' : 'open',
        text: tr('{done} of {total} met', { done: p.met, total: p.total }),
        label: `${title}. ${tr('{done} of {total} met', { done: p.met, total: p.total })}. ${p.done ? tr('Practise these again') : tr('Learn these words')}`,
        onTap: () => onGroup(g),
      };
    }),
  });
}

export function wordsPage({ words, course, progress, speak, canSpeak, climb, onGroup, onReview }) {
  const rows = (items) => h('div.word-list', {}, items.map((i) => h('button.word-row', { type: 'button', 'aria-label': tr('{word}, {meaning}, {state}. Play', { word: i.t, meaning: i.g, state: tr(wordState(progress, i)) }), onclick: () => (canSpeak ? speak(i.t) : toast(tr('No voice for this language is installed on this device.'))) },
    h('span.grow', {}, h('b.target', { lang: course.locale, dir: course.dir }, i.t), i.r ? h('span.small.faint', {}, ` ${i.r}`) : null, meaningText('span.small.muted.word-gloss', i.g)),
    h('span.tiny.faint', {}, tr(wordState(progress, i))), icon('sound', 18))));
  const allList = () => {
    const list = h('div.stack');
    const next = nextWordGroup(words, progress);
    const draw = (q = '') => {
      const k = q.trim().toLowerCase();
      if (!k) return list.replaceChildren(picks(tr('Topics'), words.groups.map((g) => ({ label: tr(g.title), build: () => rows(g.items) })), Math.max(0, words.groups.indexOf(next))));
      const found = allWords(words).filter((i) => [i.t, i.g, i.r ?? ''].some((x) => x.toLowerCase().includes(k)));
      list.replaceChildren(found.length ? rows(found) : h('p.muted', {}, tr('No word matches.')));
    };
    draw();
    return h('div.stack', {},
      h('input.text-input', { type: 'search', placeholder: tr('Search words'), 'aria-label': tr('Search words'), oninput: (e) => draw(e.target.value) }),
      list,
      h('p.tiny.faint', {}, [tr(WORDS_NOTE), ' ', tr('“Can write it” means you have typed or built it yourself.')]));
  };
  return h('div.stack', {},
    h('a.link-btn.small', { href: '#/learn' }, tr('Back to Learn')),
    wordsSummary({ words, progress, onReview }),
    switcher(tr('Vocabulary'), [
      { label: tr('Steps'), build: () => wordsStairs({ words, progress, climb, onGroup }) },
      { label: tr('All words'), build: allList },
    ]));
}

// ---------- Exercises ----------
const face = (ctx, w) => h('div.center.stack-sm', {}, h('div.target.text.word-face', { lang: ctx.course.locale, dir: ctx.course.dir }, w.t), w.r ? h('div.muted', {}, w.r) : null);

export function wordIntro(ctx, item, card) {
  const w = card.word;
  ctx.setKind(tr('New word'));
  ctx.put(h('div.intro-card', {}, face(ctx, w), h('div.row', {}, ctx.speakerBtn(w.t, ctx.course.locale), ctx.speakerBtn(w.t, ctx.course.locale, { slow: true })), meaningText('div.gloss', w.g)),
    w.ex ? h('div.stack-sm', {}, h('span.small.muted', {}, tr('In sentences from your course:')), w.ex.slice(0, 2).map((x) => h('div.ex-line', {}, ctx.targetText(x.t, ctx.course, 'ex-text'), meaningText('span.small.muted', x.g)))) : null);
  if (ctx.tts) ctx.playLater(w.t);
  const go = h('button.btn.primary.big.block', { type: 'button', onclick: () => ctx.advance('seen') }, tr('Continue'));
  ctx.setFoot('', go);
  ctx.afterMount(() => go.focus({ preventScroll: true }));
  ctx.setKey((e) => e.key === 'Enter' && (e.preventDefault(), ctx.advance('seen', true)));
}

export function wordMeaning(ctx, item, card) {
  const w = card.word;
  ctx.choice(item, card, { kind: item.retry ? tr('Try again') : tr('Meaning'), instruction: tr('What does this word mean?'), prompt: h('div.prompt.center', {}, h('div.grow', {}, face(ctx, w))), answer: w.g, options: wordOptions(w, ctx.words, 'g').map((o) => o.g), optionMeaning: true });
}

export function wordHear(ctx, item, card) {
  const w = card.word;
  ctx.choice(item, card, {
    kind: item.retry ? tr('Try again') : tr('Listening'), instruction: tr('Which word did you hear?'), optionLang: true,
    prompt: h('div.listen-big', {}, ctx.speakerBtn(w.t, ctx.course.locale, { label: tr('Play again') }), ctx.speakerBtn(w.t, ctx.course.locale, { slow: true })),
    answer: w.t, options: wordOptions(w, ctx.words, 't').map((o) => o.t),
  });
  ctx.playLater(w.t);
}

/** The word missing from a real sentence. */
export function wordGap(ctx, item, card) {
  const w = card.word;
  const key = bareWord(w.t, ctx.course.code);
  const x = shuffle(w.ex ?? []).find((e) => wordAt(e.t, key, ctx.course.code) >= 0);
  const at = x ? wordAt(x.t, key, ctx.course.code) : -1;
  if (at < 0) return ctx.fallback('wordMeaning', item, card);
  const opts = wordOptions(w, ctx.words, 't');
  ctx.choice(item, card, {
    kind: tr('In a sentence'), instruction: tr('Which word fits?'), optionLang: true,
    prompt: h('div.prompt', {}, h('div.grow.stack-sm', {},
      h('div.target.text.gap-text', { lang: ctx.course.locale, dir: ctx.course.dir }, x.t.slice(0, at), h('span.gap', { role: 'img', 'aria-label': tr('missing word') }), x.t.slice(at + key.length)),
      meaningText('div.small.muted', x.g))),
    answer: w.t, options: opts.map((o) => o.t),
  });
}

/** Produce the word from its meaning. */
export function wordType(ctx, item, card) {
  const w = card.word;
  if (ctx.spellCourse && [...w.t].length > 1) return ctx.spell(item, { ...card, t: w.t });
  if (ctx.spellCourse) return ctx.fallback('wordMeaning', item, card);
  typed(ctx, item, card, {
    kind: item.retry ? tr('Try again') : tr('Write it'), instruction: tr('Write this word ({language})', { language: langName(ctx.course) }), specialKeys: ctx.specialKeys,
    prompt: h('div.prompt', {}, meaningText('div.gloss', w.g)),
    grade: (v) => gradeWord(v, w, ctx.course.code),
  });
}
