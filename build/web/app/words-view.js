// Vocabulary: the word list page and the word exercises.

import { h, icon, toast, meaningText } from './ui.js';
import { allWords, groupDone, nextWordGroup, dueWords, understood, canProduce, wordState, wordOptions, gradeWord, bareWord, wordAt } from './words.js';
import { typed } from './exercises.js';
import { shuffle } from './session.js';

export const WORDS_NOTE = 'These word lists have not yet been checked by a native speaker.';

/** Card on Learn and header of the word list. */
export function wordsSummary({ words, progress, onOpen, onContinue, onReview, full = false }) {
  const items = allWords(words);
  const know = items.filter((i) => understood(progress, i)).length;
  const say = items.filter((i) => canProduce(progress, i)).length;
  const due = dueWords(words, progress).length;
  const next = nextWordGroup(words, progress);
  return h(`section.${full ? 'hero' : 'card'}.stack`, { 'aria-labelledby': 'words-title' },
    h('div.row.between.wrap', {}, h(full ? 'h1' : 'h2.card-title', { id: 'words-title' }, 'Vocabulary'), h('span.small.muted.num', {}, `${know} of ${items.length} met`)),
    know ? h('p.small.muted.num', { style: { margin: 0 } }, `You have met ${know}, and written ${say} yourself.`) : h('p.muted', { style: { margin: 0 } }, 'Everyday words, five at a time, by topic.'),
    h('div.row.wrap', {},
      next ? h(`button.btn${full ? '.primary' : '.ghost'}`, { type: 'button', onclick: () => onContinue(next) }, `Learn: ${next.title}`) : h('p.muted', { style: { margin: 0 } }, 'You have met every word here.'),
      due ? h('button.btn.ghost', { type: 'button', onclick: onReview }, `Review ${due}`) : null,
      full ? null : h('button.link-btn', { type: 'button', onclick: onOpen }, 'See all words')));
}

export function wordsPage({ words, course, progress, speak, canSpeak, onGroup, onReview }) {
  const list = h('div.stack');
  const draw = (q = '') => {
    const k = q.trim().toLowerCase();
    const groups = words.groups.map((g) => ({ g, items: g.items.filter((i) => !k || [i.t, i.g, i.r ?? ''].some((x) => x.toLowerCase().includes(k))) })).filter((x) => x.items.length);
    list.replaceChildren(...(groups.length ? groups.map(({ g, items }) => {
      const p = groupDone(g, progress);
      return h('section.card.stack', { 'aria-label': g.title },
        h('div.row.between', {}, h('h2.card-title', {}, g.title), h('span.tiny.faint.num', {}, `${p.met}/${p.total}`)),
        h('div.word-list', {}, items.map((i) => h('button.word-row', { type: 'button', 'aria-label': `${i.t}, ${i.g}, ${wordState(progress, i)}. Play`, onclick: () => (canSpeak ? speak(i.t) : toast('No voice for this language is installed on this device.')) },
          h('span.grow', {}, h('b.target', { lang: course.locale, dir: course.dir }, i.t), i.r ? h('span.small.faint', {}, ` ${i.r}`) : null, meaningText('span.small.muted.word-gloss', i.g)),
          h('span.tiny.faint', {}, wordState(progress, i)), icon('sound', 18)))),
        k ? null : h('button.btn.ghost', { type: 'button', onclick: () => onGroup(g) }, p.done ? 'Practise these again' : 'Learn these words'));
    }) : [h('p.muted', {}, 'No word matches.')]));
  };
  draw();
  return h('div.stack', {},
    h('a.link-btn.small', { href: '#/learn' }, 'Back to Learn'),
    wordsSummary({ words, progress, onContinue: onGroup, onReview, full: true }),
    h('input.text-input', { type: 'search', placeholder: 'Search words', 'aria-label': 'Search words', oninput: (e) => draw(e.target.value) }),
    list,
    h('p.tiny.faint', {}, `${WORDS_NOTE} "Can write it" means you have typed or built it yourself.`));
}

// ---------- Exercises ----------
const face = (ctx, w) => h('div.center.stack-sm', {}, h('div.target.text.word-face', { lang: ctx.course.locale, dir: ctx.course.dir }, w.t), w.r ? h('div.muted', {}, w.r) : null);

export function wordIntro(ctx, item, card) {
  const w = card.word;
  ctx.setKind('New word');
  ctx.put(h('div.intro-card', {}, face(ctx, w), h('div.row', {}, ctx.speakerBtn(w.t, ctx.course.locale), ctx.speakerBtn(w.t, ctx.course.locale, { slow: true })), meaningText('div.gloss', w.g)),
    w.ex ? h('div.stack-sm', {}, h('span.small.muted', {}, 'In sentences from your course:'), w.ex.slice(0, 2).map((x) => h('div.ex-line', {}, ctx.targetText(x.t, ctx.course, 'ex-text'), meaningText('span.small.muted', x.g)))) : null);
  if (ctx.tts) ctx.playLater(w.t);
  const go = h('button.btn.primary.big.block', { type: 'button', onclick: () => ctx.advance('seen') }, 'Continue');
  ctx.setFoot('', go);
  ctx.afterMount(() => go.focus({ preventScroll: true }));
  ctx.setKey((e) => e.key === 'Enter' && (e.preventDefault(), ctx.advance('seen', true)));
}

export function wordMeaning(ctx, item, card) {
  const w = card.word;
  ctx.choice(item, card, { kind: item.retry ? 'Try again' : 'Meaning', instruction: 'What does this word mean?', prompt: h('div.prompt.center', {}, h('div.grow', {}, face(ctx, w))), answer: w.g, options: wordOptions(w, ctx.words, 'g').map((o) => o.g), optionMeaning: true });
}

export function wordHear(ctx, item, card) {
  const w = card.word;
  ctx.choice(item, card, {
    kind: item.retry ? 'Try again' : 'Listening', instruction: 'Which word did you hear?', optionLang: true,
    prompt: h('div.listen-big', {}, ctx.speakerBtn(w.t, ctx.course.locale, { label: 'Play again' }), ctx.speakerBtn(w.t, ctx.course.locale, { slow: true })),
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
    kind: 'In a sentence', instruction: 'Which word fits?', optionLang: true,
    prompt: h('div.prompt', {}, h('div.grow.stack-sm', {},
      h('div.target.text.gap-text', { lang: ctx.course.locale, dir: ctx.course.dir }, x.t.slice(0, at), h('span.gap', { role: 'img', 'aria-label': 'missing word' }), x.t.slice(at + key.length)),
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
    kind: item.retry ? 'Try again' : 'Write it', instruction: `Write this word in ${ctx.course.name}`, specialKeys: ctx.specialKeys,
    prompt: h('div.prompt', {}, meaningText('div.gloss', w.g)),
    grade: (v) => gradeWord(v, w, ctx.course.code),
  });
}
