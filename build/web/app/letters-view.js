// Letters: the chart page, the exercises and the writing pad.

import { h, icon, toast, meaningText } from './ui.js';
import { allItems, groupProgress, nextGroup, dueLetters, isMet, letterOptions, readableWords, partsOf } from './letters.js';
import { addJamo, keyLabel } from './keyboard.js';
import { buildTiles, shuffle } from './session.js';

export const TEST_NOTE = 'Test version: a native speaker has not checked these letters yet, so some sounds or notes may be wrong.';
export const NOT_CHECKED = 'These letter notes have not yet been checked by a native speaker.';

const label = (item) => item.show ?? keyLabel(item.l);
const glyph = (ctx, item, cls = '') => h(`div.target.glyph${cls}`, { lang: ctx.course.locale, dir: ctx.course.dir }, label(item));

/** Card on Learn and header of the letters page. */
export function lettersSummary({ letters, progress, onOpen, onContinue, onReview, full = false }) {
  const items = allItems(letters);
  const met = items.filter((i) => isMet(progress, i.l)).length;
  const due = dueLetters(letters, progress).length;
  const next = nextGroup(letters, progress);
  return h(`section.${full ? 'hero' : 'card'}.stack`, { 'aria-labelledby': 'letters-title' },
    h('div.row.between.wrap', {},
      h(full ? 'h1' : 'h2.card-title', { id: 'letters-title' }, letters.write ? 'Letters' : 'Sounds and marks'),
      h('span.small.muted.num', {}, `${met} of ${items.length} met`)),
    full ? h('p.muted', { style: { margin: 0 } }, letters.write ? 'Optional, at your own pace. You can keep taking lessons alongside.' : 'The spellings in this course that sound different from what you might expect.') : null,
    letters.testing ? h('div.notice', {}, icon('info', 18), h('span', {}, TEST_NOTE)) : null,
    h('div.row.wrap', {},
      next ? h(`button.btn${full ? '.primary' : '.ghost'}`, { type: 'button', onclick: () => onContinue(next) }, met ? `Continue: ${next.title}` : 'Start with the first group') : h('p.muted', { style: { margin: 0 } }, 'You have met every letter here.'),
      due ? h('button.btn.ghost', { type: 'button', onclick: onReview }, `Review ${due}`) : null,
      full ? null : h('button.link-btn', { type: 'button', onclick: onOpen }, 'See the chart')),
  );
}

export function lettersPage({ letters, course, progress, speak, canSpeak, onGroup, onReview }) {
  return h('div.stack', {},
    h('a.link-btn.small', { href: '#/learn' }, 'Back to Learn'),
    lettersSummary({ letters, progress, onContinue: onGroup, onReview, full: true }),
    letters.groups.map((g) => {
      const p = groupProgress(g, progress);
      return h('section.card.stack', { 'aria-label': g.title },
        h('div.row.between', {}, h('h2.card-title', {}, g.title), h('span.tiny.faint.num', {}, `${p.met}/${p.total}`)),
        g.tip ? h('p.small.muted', { style: { margin: 0 } }, g.tip) : null,
        h('div.letter-grid', {}, g.items.map((i) => h(`button.letter${isMet(progress, i.l) ? '.met' : ''}`, {
          type: 'button', 'aria-label': `${i.l}, ${i.r}${isMet(progress, i.l) ? ', met' : ''}`, onclick: () => (!i.say ? toast(i.r) : canSpeak ? speak(i.say) : toast('No voice for this language is installed on this device.')),
        }, h('b.target', { lang: course.locale, dir: course.dir }, label(i)), h('small', {}, i.r)))),
        h('button.btn.ghost', { type: 'button', onclick: () => onGroup(g) }, p.done ? 'Practise this group again' : 'Learn this group'));
    }),
    h('p.tiny.faint', {}, NOT_CHECKED, ' Stroke order is not shown.'),
  );
}

// ---------- Exercises (rendered through runSession's ctx) ----------
const letterOf = (card) => card.letter;

export function letterIntro(ctx, item, card) {
  const l = letterOf(card);
  ctx.setKind('New letter');
  ctx.put(
    h('div.intro-card', {},
      glyph(ctx, l, '.big'),
      l.say ? h('div.row', {}, ctx.speakerBtn(l.say, ctx.course.locale), ctx.speakerBtn(l.say, ctx.course.locale, { slow: true })) : null,
      h('div.gloss', {}, l.r),
      l.forms ? h('div.forms', { role: 'group', 'aria-label': 'Alone, at the start, in the middle and at the end of a word' }, l.forms.map((f) => h('span.target', { lang: ctx.course.locale, dir: 'rtl' }, f))) : null),
    l.ex ? h('div.stack-sm.center', {}, h('span.small.muted', {}, 'In a word you will meet:'), h('div.target.ex-word', { lang: ctx.course.locale, dir: ctx.course.dir }, l.ex.w), h('span.small.muted', {}, h('span', { lang: ctx.course.locale, dir: ctx.course.dir }, l.ex.t), ' ', meaningText('span', l.ex.g))) : null,
  );
  if (l.say) ctx.playLater(l.say);
  const go = h('button.btn.primary.big.block', { type: 'button', onclick: () => ctx.advance('seen') }, 'Continue');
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
    kind: item.retry ? 'Try again' : 'Listening', instruction: 'Which one did you hear?', optionLang: true, big: true,
    prompt: h('div.listen-big', {}, ctx.speakerBtn(l.say, ctx.course.locale, { label: 'Play again' }), ctx.speakerBtn(l.say, ctx.course.locale, { slow: true })),
    answer: label(l), options: opts.map(label),
  });
  ctx.playLater(l.say);
}

export function seeSound(ctx, item, card) {
  const l = letterOf(card);
  const opts = letterOptions(l, ctx.letters, ctx.course.code, 'shape');
  choose(ctx, item, card, {
    kind: item.retry ? 'Try again' : 'Read it', instruction: 'What does this stand for?',
    prompt: h('div.prompt.center', {}, glyph(ctx, l, '.big')),
    answer: l.r, options: opts.map((o) => o.r),
  });
}

/** Hear a real word, pick how it is written. */
export function readWord(ctx, item, card) {
  const { course } = ctx;
  const pool = shuffle(readableWords(ctx.letters, ctx.progress, course.code, ctx.newLetters).filter((w) => w.w !== card.t))
    .sort((a, b) => Math.abs([...a.w].length - [...card.t].length) - Math.abs([...b.w].length - [...card.t].length));
  if (pool.length < 3) return ctx.fallback('buildWord', item, card);
  choose(ctx, item, card, {
    kind: 'Read a word', instruction: 'Which word did you hear?', optionLang: true,
    prompt: h('div.listen-big', {}, ctx.speakerBtn(card.t, course.locale, { label: 'Play again' }), ctx.speakerBtn(card.t, course.locale, { slow: true })),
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
  const check = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => grade(false) }, 'Check');
  const undo = h('button.btn.ghost', { type: 'button', disabled: true, onclick: () => !done && (chosen.pop(), draw()) }, icon('backspace', 20), 'Undo');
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
  ctx.setKind(item.retry ? 'Try again' : 'Build a word', !!item.retry);
  ctx.put(h('h2.instruction', {}, 'Build the word you hear'),
    h('div.listen-big', {}, ctx.speakerBtn(card.t, course.locale, { label: 'Play again' }), ctx.speakerBtn(card.t, course.locale, { slow: true })),
    word, h(`div.tiles${course.dir === 'rtl' ? '.rtl' : ''}`, { role: 'group', 'aria-label': 'Letters' }, btns), h('div.row', {}, undo));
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
  const canvas = h('canvas.pad-ink', { width: 560, height: 560, 'aria-label': `Drawing area for ${l.l}`, role: 'img' });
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
  const title = h('h2.instruction', {}, 'Trace over the letter');
  const go = h('button.btn.primary.big.block', { type: 'button', disabled: true, onclick: () => advance() }, 'Next: from memory');
  const clear = h('button.btn.ghost', { type: 'button', onclick: wipe }, 'Clear');
  const skip = h('button.link-btn.small', { type: 'button', onclick: () => ctx.skip() }, 'Skip writing this one');
  function advance() {
    if (step === 0) {
      step = 1;
      wipe();
      pad.classList.add('memory');
      title.textContent = 'Now write it from memory';
      go.replaceChildren('Compare');
    } else if (inked) {
      step = 2;
      pad.classList.remove('memory');
      title.textContent = 'Compare with the guide';
      clear.hidden = true;
      ctx.setFoot('', h('p.small.muted', { style: { margin: 0 } }, 'You decide. Nothing checks your drawing.'),
        h('div.row', {}, h('button.btn.big.ghost.grow', { type: 'button', onclick: () => ctx.advance('wrong') }, 'Not yet'), h('button.btn.big.primary.grow', { type: 'button', onclick: () => ctx.advance('correct') }, 'Close to it')));
    }
  }
  ctx.setKind('Write it');
  ctx.put(title, h('div.row.between', {}, h('span.small.muted', {}, l.r), clear), pad);
  ctx.setFoot('', go, skip);
  ctx.setKey(null);
}
