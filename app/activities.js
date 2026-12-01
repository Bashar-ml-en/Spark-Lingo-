// Practice activities: different from lessons on purpose. Lessons teach new
// sentences; these train one skill with sentences used as material.

import { h, icon, meaningText } from './ui.js';
import { shuffle } from './session.js';
import { tokenize, gradeTyped, normalize } from './text.js';
import { swapWord, splitHalf } from './practice.js';
import { recorderBox } from './exercises.js';
import { langName, tr, trx } from './i18n.js';

const big = (label, onclick, extra = {}) => h('button.btn.primary.big.block', { type: 'button', onclick, ...extra }, label);
const sentence = (ctx, t, cls = 'text') => ctx.targetText(t, ctx.course, cls);

/** End a round of several sentences: show the score in words and continue. */
function endRound(ctx, ok, n, text) {
  ctx.setFoot(ok === n ? 'good' : '', h('p.small', { role: 'status', style: { margin: 0 } }, text ?? tr('Right first time: {ok} of {n}.', { ok, n })), big(tr('Continue'), () => ctx.advance(ok === n ? 'correct' : ok * 2 >= n ? 'almost' : 'wrong', false, { n, ok })));
  ctx.foot().querySelector('button').focus({ preventScroll: true });
}

/** Meet a sentence that has not come up in a lesson yet. */
export function preview(ctx, item, card) {
  ctx.setKind(tr('First look'));
  ctx.put(h('div.intro-card', {}, sentence(ctx, card.t), h('div.row', {}, ctx.speakerBtn(card.t, ctx.course.locale)), meaningText('div.gloss', card.g)), h('p.small.muted.center', { style: { margin: 0 } }, tr('Not from your lessons yet. It stays out of your learned count.')));
  ctx.setFoot('', big(tr('Continue'), () => ctx.skip()));
  ctx.setKey((e) => e.key === 'Enter' && (e.preventDefault(), ctx.skip(true)));
}

/** Match the pairs. heard: the left side is sound only. */
export function match(ctx, item, _card, { heard = false } = {}) {
  const cards = item.ids.map((id) => ctx.card(id));
  let left = null;
  let right = null;
  let done = 0;
  const missed = new Set();
  const status = h('p.small.muted', { role: 'status', style: { margin: 0 } }, heard ? tr('Tap a sound, then the sentence you heard.') : tr('Tap a sentence, then its meaning.'));
  const make = (c, side, content) => h(`button.option.pair${side === 'l' && heard ? '.sound' : ''}`, { type: 'button', 'aria-pressed': 'false', onclick: (e) => choose(side, c, e.currentTarget) }, content);
  const L = shuffle(cards).map((c, i) => make(c, 'l', heard ? [icon('sound', 22), h('span.sr-only', {}, tr('Sound {n}', { n: i + 1 }))] : h('span.target', { lang: ctx.course.locale, dir: ctx.course.dir }, c.t)));
  const R = shuffle(cards).map((c) => make(c, 'r', heard ? h('span.target', { lang: ctx.course.locale, dir: ctx.course.dir }, c.t) : meaningText('span', c.g)));
  function choose(side, c, el) {
    if (el.disabled) return;
    if (side === 'l' && heard) ctx.play(c.t);
    const group = side === 'l' ? L : R;
    group.forEach((b) => b.setAttribute('aria-pressed', String(b === el)));
    if (side === 'l') left = { c, el };
    else right = { c, el };
    if (!left || !right) return;
    const good = left.c.id === right.c.id;
    for (const b of [left.el, right.el]) {
      b.setAttribute('aria-pressed', 'false');
      if (good) (b.disabled = true, b.classList.add('right'));
    }
    if (!good) {
      missed.add(left.c.id);
      status.textContent = tr('Not a pair. Try again.');
    } else {
      done += 1;
      status.textContent = tr('{done} of {total} matched.', { done, total: cards.length });
    }
    left = right = null;
    if (done === cards.length) endRound(ctx, cards.length - missed.size, cards.length);
  }
  ctx.setKind(heard ? tr('Sound match') : tr('Match'));
  ctx.put(h('h2.instruction', {}, heard ? tr('Match the sounds') : tr('Match the pairs')), status, h(`div.pairs${heard ? '.heard' : ''}`, {}, h('div.stack-sm', {}, L), h('div.stack-sm', {}, R)));
  ctx.setFoot('', h('button.link-btn.small', { type: 'button', onclick: () => ctx.skip() }, tr('Skip this round')));
  ctx.setKey(null);
}
export const soundMatch = (ctx, item, card) => match(ctx, item, card, { heard: true });

/** The sentence shows for a moment, then you answer from what you caught. */
export function flash(ctx, item, card) {
  const words = tokenize(card.t, ctx.course.locale, ctx.course.code).length;
  const ms = 1500 + words * 450;
  ctx.choice(item, card, {
    kind: tr('Quick read'), instruction: tr('Read it before it hides'), answer: card.g, options: ctx.optionSet(card, 'g'), optionMeaning: true,
    prompt: h('div.stack-sm', {}, h('div.prompt.flash', {}, h('div.grow', {}, sentence(ctx, card.t))), h('button.btn.ghost', { type: 'button', hidden: true, onclick: (e) => { e.currentTarget.closest('.stage').querySelector('.flash').classList.remove('hide'); e.currentTarget.hidden = true; } }, tr('Show it again'))),
  });
  const stage = ctx.stage();
  const opts = stage.querySelector('.options');
  opts.hidden = true;
  const t = setTimeout(() => {
    stage.querySelector('.flash').classList.add('hide');
    stage.querySelector('.flash + .btn').hidden = false;
    stage.querySelector('.instruction').textContent = tr('What did it say?');
    opts.hidden = false;
  }, ms);
  ctx.onLeave(() => clearTimeout(t));
}

/** One word was swapped: find it. */
export function spot(ctx, item, card) {
  const { locale } = ctx.course;
  const s = swapWord(card, ctx.pool, ctx.course);
  if (!s) return ctx.fallback('meaning', item, card);
  let done = false;
  const row = h('div.tiles.spot', { dir: ctx.course.dir }, s.tokens.map((t, i) => h('button.tile', { type: 'button', lang: locale, onclick: (e) => {
    if (done) return;
    done = true;
    row.children[s.at].classList.add('right');
    if (i !== s.at) e.currentTarget.classList.add('wrong');
    [...row.children].forEach((b) => (b.disabled = true));
    ctx.feedback(item, card, i === s.at ? 'correct' : 'wrong', null, tr('Wrong: “{wrong}”. Right: “{right}”.', { wrong: s.tokens[s.at], right: s.original }));
  } }, t)));
  ctx.setKind(tr('Spot the mistake'));
  ctx.put(h('h2.instruction', {}, tr('One word is wrong. Tap it.')), h('div.prompt', {}, meaningText('div.gloss', card.g)), row);
  ctx.setFoot('', h('button.link-btn.small', { type: 'button', onclick: () => ctx.skip() }, tr('Skip this one')));
  ctx.setKey(null);
}

/** Hear three sentences in a row, then put them in the order you heard. */
export function order(ctx, item) {
  const cards = shuffle(item.ids.map((id) => ctx.card(id)));
  const picked = [];
  let token = 0;
  const playAll = () => {
    const mine = ++token;
    const next = (i) => mine === token && i < cards.length && ctx.play(cards[i].t, false, () => setTimeout(() => next(i + 1), 500));
    next(0);
  };
  const btns = shuffle(cards).map((c) => h('button.option', { type: 'button', onclick: (e) => {
    if (picked.includes(c)) return;
    picked.push(c);
    e.currentTarget.disabled = true;
    e.currentTarget.prepend(h('span.key', {}, String(picked.length)));
    if (picked.length === cards.length) finish();
  } }, h('span.grow.target', { lang: ctx.course.locale, dir: ctx.course.dir }, c.t)));
  function finish() {
    const ok = picked.filter((c, i) => c === cards[i]).length;
    ctx.put(h('div.stack-sm', {}, h('b', {}, tr('The order was:')), cards.map((c, i) => h('div.small', {}, `${i + 1}. `, h('span.target', { lang: ctx.course.locale, dir: ctx.course.dir }, c.t), ' ', meaningText('span.muted', c.g)))));
    endRound(ctx, ok, cards.length, tr('In the right place: {ok} of {n}.', { ok, n: cards.length }));
  }
  ctx.onLeave(() => (token += 1));
  ctx.setKind(tr('Order by ear'));
  ctx.put(h('h2.instruction', {}, tr('What order did you hear them?')), h('div.row', {}, h('button.btn.ghost', { type: 'button', onclick: playAll }, icon('sound', 20), tr('Play all three'))), h('div.options', {}, btns));
  ctx.setFoot('', h('button.link-btn.small', { type: 'button', onclick: () => ctx.skip() }, tr('Skip this round')));
  ctx.setKey(null);
  const t = setTimeout(playAll, 400);
  ctx.onLeave(() => clearTimeout(t));
}

/** Hear a sentence; does this meaning fit it? */
export function trueFalse(ctx, item, card) {
  const same = Math.random() < 0.5;
  const other = same ? null : shuffle(ctx.pool.filter((c) => normalize(c.g, ctx.course.native) !== normalize(card.g, ctx.course.native) && normalize(c.t, ctx.course.code) !== normalize(card.t, ctx.course.code)))[0];
  const answer = (say, el) => {
    if (done) return;
    done = true;
    btns.forEach((b) => (b.disabled = true));
    el.classList.add(say === same ? 'right' : 'wrong');
    ctx.feedback(item, card, say === same ? 'correct' : 'wrong', null, same ? tr('They match.') : tr('They are different.'));
  };
  let done = false;
  const btns = [[true, tr('Yes, it matches')], [false, tr('No, it is different')]].map(([v, t]) => h('button.option', { type: 'button', onclick: (e) => answer(v, e.currentTarget) }, t));
  ctx.setKind(tr('True or false'));
  ctx.put(h('h2.instruction', {}, tr('Does the sound match this?')), h('div.listen-big', {}, ctx.speakerBtn(card.t, ctx.course.locale, { label: tr('Play again') }), ctx.speakerBtn(card.t, ctx.course.locale, { slow: true })), h('div.prompt', {}, meaningText('div.gloss', (other ?? card).g)), h('div.options', {}, btns));
  ctx.setFoot('');
  ctx.setKey(null);
  ctx.playLater(card.t);
}

/** Finish a sentence from its beginning. */
export function finishIt(ctx, item, card) {
  const half = splitHalf(card.t, ctx.course);
  if (!half) return ctx.fallback(ctx.spellCourse ? 'spell' : 'type', item, card);
  ctx.typed(item, card, {
    kind: tr('Finish it'), instruction: tr('Write the rest'), specialKeys: ctx.specialKeys,
    prompt: h('div.prompt', {}, h('div.grow.stack-sm', {}, h('div.target.text', { lang: ctx.course.locale, dir: ctx.course.dir }, `${half.start} …`), meaningText('div.small.muted', card.g))),
    // Accept only the rest, or the whole sentence.
    grade: (v) => {
      const rest = gradeTyped(v, half.rest, ctx.course.code);
      return rest !== 'wrong' ? rest : gradeTyped(v, card.t, ctx.course.code);
    },
  });
}

/** A sentence with one wrong word, already in the box: correct it. */
export function fixIt(ctx, item, card) {
  const s = swapWord(card, ctx.pool, ctx.course);
  if (!s) return ctx.fallback('type', item, card);
  ctx.typed(item, card, {
    kind: tr('Fix it'), instruction: tr('One word is wrong. Correct the sentence.'), specialKeys: ctx.specialKeys, value: s.text,
    prompt: h('div.prompt', {}, meaningText('div.gloss', card.g)),
    // Leaving it unchanged can never pass as a typo.
    grade: (v) => (normalize(v, ctx.course.code) === normalize(s.text, ctx.course.code) ? 'wrong' : gradeTyped(v, card.t, ctx.course.code)),
  });
}

/** Say it from memory, then compare with the model. */
export function sayIt(ctx, item, card) {
  const model = h('div.stack-sm', { hidden: true }, h('div.prompt', {}, ctx.speakerBtn(card.t, ctx.course.locale, { small: true }), h('div.grow', {}, sentence(ctx, card.t))));
  const box = recorderBox(ctx, { onRecorded: () => { model.hidden = false; ctx.play(card.t); } });
  ctx.setKind(tr('From memory'));
  ctx.put(h('h2.instruction', {}, tr('Say this ({language})', { language: langName(ctx.course) })), h('div.prompt', {}, meaningText('div.gloss', card.g)), box.el, model,
    h('button.link-btn.small', { type: 'button', onclick: (e) => { model.hidden = false; e.currentTarget.hidden = true; } }, tr('Show me the sentence')));
  ctx.setFoot('', box.rate, box.skip);
  ctx.setKey(null);
}

/** Keep going: three meanings, one recording, then hear the three models. */
export function sayThree(ctx, item) {
  const cards = item.ids.map((id) => ctx.card(id));
  const model = h('div.stack-sm', { hidden: true }, cards.map((c) => h('div.prompt', {}, ctx.speakerBtn(c.t, ctx.course.locale, { small: true }), h('div.grow.stack-sm', {}, sentence(ctx, c.t), meaningText('div.small.muted', c.g)))));
  const box = recorderBox(ctx, { onRecorded: () => (model.hidden = false), recordLabel: tr('Record all three') });
  ctx.setKind(tr('Keep talking'));
  ctx.put(h('h2.instruction', {}, tr('Say all three without stopping')), h('ol.say-list', {}, cards.map((c) => meaningText('li', c.g))), box.el, model);
  ctx.setFoot('', box.rate, box.skip);
  ctx.setKey(null);
}
