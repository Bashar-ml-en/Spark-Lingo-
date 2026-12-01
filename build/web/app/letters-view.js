// Letters: the chart page, the exercises and the writing pad.

import { h, icon, toast, meaningText } from './ui.js';
import { allItems, groupProgress, nextGroup, dueLetters, isMet, letterOptions, readableWords, partsOf } from './letters.js';
import { addJamo, keyLabel } from './keyboard.js';
import { buildTiles, shuffle } from './session.js';
import { N, tr, uiLang } from './i18n.js';
import { picks, stairs, switcher } from './stairs.js';

export const TEST_NOTE = N('Test version: a native speaker has not checked these letters yet, so some sounds or notes may be wrong.');
export const NOT_CHECKED = N('These letter notes have not yet been checked by a native speaker.');

// Letter notes are course content, written in English.
const EN = { lang: 'en', dir: 'ltr' };
const label = (item) => item.show ?? keyLabel(item.l);
const glyph = (ctx, item, cls = '') => h(`div.target.glyph${cls}`, { lang: ctx.course.locale, dir: ctx.course.dir }, label(item));

/** Header of the letters page. */
export function lettersSummary({ letters, progress, onReview }) {
  const items = allItems(letters);
  const met = items.filter((i) => isMet(progress, i.l)).length;
  const due = dueLetters(letters, progress).length;
  const next = nextGroup(letters, progress);
  return h('section.hero.stack', { 'aria-labelledby': 'letters-title' },
    h('div.row.between.wrap', {},
      h('h1', { id: 'letters-title' }, letters.write ? tr('Letters') : tr('Sounds and marks')),
      h('span.small.muted.num', {}, tr('{done} of {total} met', { done: met, total: items.length }))),
    h('p.muted', { style: { margin: 0 } }, letters.write ? tr('Optional, at your own pace. You can keep taking lessons alongside.') : tr('The spellings in this course that sound different from what you might expect.')),
    letters.testing ? h('div.notice', {}, icon('info', 18), h('span', {}, tr(TEST_NOTE))) : null,
    due ? h('div.row', {}, h('button.btn.primary', { type: 'button', onclick: onReview }, tr('Review {n}', { n: due }))) : !next ? h('p.muted', { style: { margin: 0 } }, tr('You have met every letter here.')) : null,
  );
}

export function lettersPage({ letters, course, progress, speak, canSpeak, climb, onGroup, onReview }) {
  const next = nextGroup(letters, progress);
  const group = (g) => h('section.card.stack', { 'aria-label': g.title },
    g.tip ? h('p.small.muted', { ...EN, style: { margin: 0 } }, g.tip) : null,
    h('div.letter-grid', { dir: course.dir }, g.items.map((i) => h(`button.letter${isMet(progress, i.l) ? '.met' : ''}`, {
      type: 'button', 'aria-label': isMet(progress, i.l) ? tr('{letter}, {sound}, met', { letter: i.l, sound: i.r }) : `${i.l}, ${i.r}`, onclick: () => (!i.say ? toast(i.r) : canSpeak ? speak(i.say) : toast(tr('No voice for this language is installed on this device.'))),
    }, h('b.target', { lang: course.locale, dir: course.dir }, label(i)), h('small', EN, i.r)))),
    h('button.btn.ghost', { type: 'button', onclick: () => onGroup(g) }, groupProgress(g, progress).done ? tr('Practise this group again') : tr('Learn this group')));
  const chart = () => (letters.groups.length > 1
    ? picks(tr('Chart'), letters.groups.map((g) => ({ label: h('span', EN, g.title), build: () => group(g) })), Math.max(0, letters.groups.indexOf(next)))
    : group(letters.groups[0]));
  return h('div.stack', {},
    h('a.link-btn.small', { href: '#/learn' }, tr('Back to Learn')),
    lettersSummary({ letters, progress, onReview }),
    letters.groups.length > 1 ? switcher(tr('Letters'), [{ label: tr('Steps'), build: () => stairs({
      key: `${climb}:letters`, label: tr('Letters'),
      steps: letters.groups.map((g, gi) => {
        const p = groupProgress(g, progress);
        return {
          id: String(gi), title: h('span', EN, g.title), state: p.done ? 'done' : g === next ? 'current' : 'open',
          text: g.items.map(label).slice(0, 6).join(' '), textAttrs: { lang: course.locale, dir: course.dir, class: 'target' },
          label: `${g.title}. ${tr('{done} of {total} met', { done: p.met, total: p.total })}. ${p.done ? tr('Practise this group again') : tr('Learn this group')}`,
          onTap: () => onGroup(g),
        };
      }),
    }) }, { label: tr('Chart'), build: chart }]) : chart(),
    h('p.tiny.faint', {}, tr(NOT_CHECKED), ' ', tr('Stroke order is not shown.'), uiLang() === 'en' ? null : [' ', tr('Letter notes are in English for now.')]),
  );
}

// ---------- Exercises (rendered through runSession's ctx) ----------
const letterOf = (card) => card.letter;

export function letterIntro(ctx, item, card) {
  const l = letterOf(card);
  ctx.setKind(tr('New letter'));
  ctx.put(
    h('div.intro-card', {},
      glyph(ctx, l, '.big'),
      l.say ? h('div.row', {}, ctx.speakerBtn(l.say, ctx.course.locale), ctx.speakerBtn(l.say, ctx.course.locale, { slow: true })) : null,
      h('div.gloss', EN, l.r),
      l.forms ? h('div.forms', { role: 'group', 'aria-label': tr('Alone, at the start, in the middle and at the end of a word') }, l.forms.map((f) => h('span.target', { lang: ctx.course.locale, dir: 'rtl' }, f))) : null),
    l.ex ? h('div.stack-sm.center', {}, h('span.small.muted', {}, tr('In a word you will meet:')), h('div.target.ex-word', { lang: ctx.course.locale, dir: ctx.course.dir }, l.ex.w), h('span.small.muted', {}, h('span', { lang: ctx.course.locale, dir: ctx.course.dir }, l.ex.t), ' ', meaningText('span', l.ex.g))) : null,
  );
  if (l.say) ctx.playLater(l.say);
  const go = h('button.btn.primary.big.block', { type: 'button', onclick: () => ctx.advance('seen') }, tr('Continue'));
  ctx.setFoot('', go);
  ctx.afterMount(() => go.focus({ preventScroll: true }));
  ctx.setKey((e) => e.key === 'Enter' && (e.preventDefault(), ctx.advance('seen', true)));
}

const choose = (ctx, item, card, o) => ctx.choice(item, card, o);

export function hearTap(ctx, item, card) {
  const l = letterOf(card);
  const opts = letterOptions(l, ctx.letters, ctx.course.code, 'sound');
  if (opts.length < 3) return ctx.fallback('seeSound', item, card);
  choose(ctx, item, card, {
    kind: item.retry ? tr('Try again') : tr('Listening'), instruction: tr('Which one did you hear?'), optionLang: true, big: true,
    prompt: h('div.listen-big', {}, ctx.speakerBtn(l.say, ctx.course.locale, { label: tr('Play again') }), ctx.speakerBtn(l.say, ctx.course.locale, { slow: true })),
    answer: label(l), options: opts.map(label),
  });
  ctx.playLater(l.say);
}

export function seeSound(ctx, item, card) {
  const l = letterOf(card);
  const opts = letterOptions(l, ctx.letters, ctx.course.code, 'shape');
  choose(ctx, item, card, {
    kind: item.retry ? tr('Try again') : tr('Read it'), instruction: tr('What does this stand for?'),
    prompt: h('div.prompt.center', {}, glyph(ctx, l, '.big')),
    answer: l.r, options: opts.map((o) => o.r), optionAttrs: EN,
  });
}

/** Hear a real word, pick how it is written. */
export function readWord(ctx, item, card) {
  const { course } = ctx;
  const pool = shuffle(readableWords(ctx.letters, ctx.progress, course.code, ctx.newLetters).filter((w) => w.w !== card.t))
    .sort((a, b) => Math.abs([...a.w].length - [...card.t].length) - Math.abs([...b.w].length - [...card.t].length));
  if (pool.length < 3) return ctx.fallback('buildWord', item, card);
  choose(ctx, item, card, {
    kind: tr('Read a word'), instruction: tr('Which word did you hear?'), optionLang: true,
    prompt: h('div.listen-big', {}, ctx.speakerBtn(card.t, course.locale, { label: tr('Play again') }), ctx.speakerBtn(card.t, course.locale, { slow: true })),
    answer: card.t, options: shuffle([card.t, ...pool.slice(0, 3).map((w) => w.w)]),
  });
  ctx.playLater(card.t);
}

/** Put a word together from its letters. */
export function buildWord(ctx, item, card) {
  const { course } = ctx;
  const parts = partsOf(card.t, course.code);
  const decoys = ctx.newLetters.length ? ctx.newLetters : allItems(ctx.letters).map((i) => i.l);
  const tiles = buildTiles(parts, shuffle(decoys.filter((l) => partsOf(l, course.code).length === 1)), Math.random, 3);
  const chosen = [];
  let done = false;
  const join = (list) => (course.code === 'ko' ? list.reduce(addJamo, '') : list.join(''));
  const word = h('div.target.ex-word.build-word', { lang: course.locale, dir: course.dir, role: 'status' });
  const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade(false) }, tr('Check'));
  const undo = h('button.btn.ghost', { type: 'button', disabled: true, onclick: () => !done && (chosen.pop(), draw()) }, icon('backspace', 20), tr('Undo'));
  const btns = tiles.map((t) => h('button.tile', { type: 'button', lang: course.locale, 'aria-label': t.text, onclick: () => !done && !chosen.includes(t) && (chosen.push(t), draw()) }, keyLabel(t.text)));
  function draw() {
    word.textContent = join(chosen.map((t) => t.text));
    btns.forEach((b, i) => b.classList.toggle('used', chosen.includes(tiles[i])));
    check.disabled = undo.disabled = !chosen.length;
  }
  function grade(viaKey) {
    if (done || !chosen.length) return;
    done = true;
    check.disabled = undo.disabled = true;
    const ok = join(chosen.map((t) => t.text)) === join(parts);
    ctx.feedback(item, card, ok ? 'correct' : 'wrong', ok ? null : word.textContent, null, viaKey);
  }
  ctx.setKind(item.retry ? tr('Try again') : tr('Build a word'), !!item.retry);
  ctx.put(h('h2.instruction', {}, tr('Build the word you hear')),
    h('div.listen-big', {}, ctx.speakerBtn(card.t, course.locale, { label: tr('Play again') }), ctx.speakerBtn(card.t, course.locale, { slow: true })),
    word, h(`div.tiles${course.dir === 'rtl' ? '.rtl' : ''}`, { dir: course.dir, role: 'group', 'aria-label': tr('Letters') }, btns), h('div.row', {}, undo));
  ctx.setFoot('', check);
  ctx.setKey((e) => {
    if (e.key === 'Enter' && chosen.length) (e.preventDefault(), grade(true));
    else if (e.key === 'Backspace' && chosen.length && !done) (chosen.pop(), draw());
  });
  ctx.playLater(card.t);
}

/**
 * Trace the letter, then write it from memory and compare. The guide is the
 * letter in the device's font. Nothing judges the drawing.
 */
export function writeLetter(ctx, item, card) {
  const l = letterOf(card);
  const text = [...label(l)][0] === '◌' ? label(l) : (l.show && ctx.course.code === 'ru' ? l.l : l.l);
  const guide = h('div.target.pad-guide', { lang: ctx.course.locale, dir: ctx.course.dir, 'aria-hidden': 'true' }, text);
  const canvas = h('canvas.pad-ink', { width: 560, height: 560, 'aria-label': tr('Drawing area: {letter}', { letter: l.l }), role: 'img' });
  const pad = h('div.pad', {}, guide, canvas);
  const g = canvas.getContext('2d');
  let drawing = null;
  let inked = false;
  const at = (e) => {
    const r = canvas.getBoundingClientRect();
    return [((e.clientX - r.left) / r.width) * canvas.width, ((e.clientY - r.top) / r.height) * canvas.height];
  };
  const wipe = () => {
    g.clearRect(0, 0, canvas.width, canvas.height);
    inked = false;
    go.disabled = step !== 2;
  };
  canvas.addEventListener('pointerdown', (e) => {
    if (step === 2) return;
    e.preventDefault();
    canvas.setPointerCapture(e.pointerId);
    g.lineWidth = 22;
    g.lineCap = g.lineJoin = 'round';
    g.strokeStyle = getComputedStyle(canvas).color;
    drawing = e.pointerId;
    g.beginPath();
    const [x, y] = at(e);
    g.moveTo(x, y);
    g.lineTo(x + 0.1, y);
    g.stroke();
    inked = true;
    go.disabled = false;
  });
  canvas.addEventListener('pointermove', (e) => {
    if (drawing !== e.pointerId) return;
    const points = e.getCoalescedEvents?.();
    for (const p of points?.length ? points : [e]) g.lineTo(...at(p));
    g.stroke();
  });
  const up = (e) => drawing === e.pointerId && (drawing = null);
  canvas.addEventListener('pointerup', up);
  canvas.addEventListener('pointercancel', up);

  let step = 0; // 0 trace, 1 from memory, 2 compare
  const title = h('h2.instruction', {}, tr('Trace over the letter'));
  const go = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => advance() }, tr('Next: from memory'));
  const clear = h('button.btn.ghost', { type: 'button', onclick: wipe }, tr('Clear'));
  const skip = h('button.link-btn.small', { type: 'button', onclick: () => ctx.skip() }, tr('Skip writing this one'));
  function advance() {
    if (step === 0) {
      step = 1;
      wipe();
      pad.classList.add('memory');
      title.textContent = tr('Now write it from memory');
      go.replaceChildren(tr('Compare'));
    } else if (inked) {
      step = 2;
      pad.classList.remove('memory');
      title.textContent = tr('Compare with the guide');
      clear.hidden = true;
      ctx.setFoot('', h('p.small.muted', { style: { margin: 0 } }, tr('You decide. Nothing checks your drawing.')),
        h('div.row', {}, h('button.btn.big.ghost.grow', { type: 'button', onclick: () => ctx.advance('wrong') }, tr('Not yet')), h('button.btn.big.primary.grow', { type: 'button', onclick: () => ctx.advance('correct') }, tr('Close to it'))));
    }
  }
  ctx.setKind(tr('Write it'));
  ctx.put(title, h('div.row.between', {}, h('span.small.muted', EN, l.r), clear), pad);
  ctx.setFoot('', go, skip);
  ctx.setKey(null);
}
