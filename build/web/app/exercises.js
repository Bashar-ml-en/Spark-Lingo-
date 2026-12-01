// Practice exercises shared by every course. Each renders into the session's
// current stage through `ctx` (see runSession in main.js).

import { h, icon, confirmDialog, meaningText } from './ui.js';
import { tokenize, gradeTyped, normalize } from './text.js';
import { gapIndex, gapParts, wordOptions, spellTiles } from './practice.js';
import { keysFor, keyLabel, press, backspace } from './keyboard.js';
import { canRecord, startRecording } from './recorder.js';
import { langName, tr } from './i18n.js';

const button = (label, onclick, extra = {}) => h('button.btn.primary.big.block', { type: 'button', onclick, ...extra }, label);

/** Letter keys under a text box. Typing on the device keyboard still works. */
function letterKeys(course, pool, input) {
  const keys = keysFor(course.code, pool.map((c) => c.t));
  if (!keys) return null;
  const set = (v) => {
    input.value = v;
    input.dispatchEvent(new Event('input'));
  };
  const key = (label, name, fn, cls = '') => h(`button${cls}`, { type: 'button', 'aria-label': name, lang: course.locale, onclick: () => !input.disabled && fn() }, label);
  return h('div.letter-keys', { role: 'group', 'aria-label': tr('Letter keys'), dir: course.dir },
    keys.map((k) => key(keyLabel(k), k, () => set(press(input.value, k, course.code)), '.target')),
    key(tr('Space'), tr('Space'), () => set(`${input.value} `), '.wide'),
    key(icon('backspace', 20), tr('Delete'), () => set(backspace(input.value)), '.wide'),
  );
}

/** Type the whole sentence, from its meaning or from sound. */
export function typed(ctx, item, card, { kind, instruction, prompt, specialKeys, grade: grader, value = '' }) {
  const { course, pool } = ctx;
  const input = h('textarea.type-input', { 'aria-label': tr('Type here ({language})', { language: langName(course) }), lang: course.locale, dir: course.dir, autocapitalize: 'off', autocomplete: 'off', spellcheck: 'false', placeholder: tr('Type here ({language})', { language: langName(course) }) });
  input.value = value;
  const check = button(tr('Check'), () => grade(false), { disabled: true });
  input.addEventListener('input', () => (check.disabled = !input.value.trim()));
  const special = specialKeys
    ? h('div.special-keys', { role: 'group', 'aria-label': tr('Special characters') }, specialKeys.map((k) => h('button', { type: 'button', onclick: () => {
        if (input.disabled) return;
        const { selectionStart: a, selectionEnd: b, value } = input;
        input.value = value.slice(0, a) + k + value.slice(b);
        input.selectionStart = input.selectionEnd = a + k.length;
        input.focus();
        input.dispatchEvent(new Event('input'));
      } }, k)))
    : null;
  const keys = letterKeys(course, pool, input);
  if (keys) input.classList.add('compact');
  function grade(viaKey) {
    if (input.disabled || !input.value.trim()) return;
    const g = grader ? grader(input.value) : gradeTyped(input.value, card.t, course.code);
    input.disabled = true;
    check.disabled = true;
    const note = g === 'accent' ? tr('Watch the accents.') : g === 'typo' ? tr('Check the spelling.') : g === 'article' ? tr('Check the article.') : null;
    ctx.feedback(item, card, g === 'exact' ? 'correct' : g === 'wrong' ? 'wrong' : 'almost', g === 'wrong' ? input.value : null, note, viaKey);
  }
  ctx.setKind(kind, !!item.retry);
  ctx.put(h('h2.instruction', {}, instruction), prompt, input, special, keys);
  ctx.setFoot('', check);
  // With letter keys on screen, do not force the device keyboard open.
  if (!keys) ctx.afterMount(() => input.focus());
  ctx.setKey((e) => {
    if (e.key === 'Enter' && !e.shiftKey && input.value.trim() && !input.disabled) (e.preventDefault(), grade(true));
  });
}

const listenPrompt = (ctx, card) => h('div.listen-big', {}, ctx.speakerBtn(card.t, ctx.course.locale, { label: tr('Play again') }), ctx.speakerBtn(card.t, ctx.course.locale, { slow: true }));

export function dictate(ctx, item, card) {
  if (ctx.spellCourse) return spell(ctx, item, card, true);
  typed(ctx, item, card, { kind: tr('Dictation'), instruction: tr('Type what you hear'), prompt: listenPrompt(ctx, card), specialKeys: ctx.specialKeys });
  ctx.playLater(card.t);
}

/** One word is missing: choose it from the meaning (read) or the sound (listen). */
export function gap(ctx, item, card, { heard = false } = {}) {
  const { course, pool } = ctx;
  const tokens = tokenize(card.t, course.locale, course.code);
  const i = gapIndex(tokens);
  const parts = i < 0 ? null : gapParts(card.t, tokens, i);
  const options = parts ? wordOptions(parts.word, pool, course) : [];
  if (options.length < 4) return heard ? ctx.fallback('listen', item, card) : ctx.fallback('meaning', item, card);
  const sentence = h('div.target.text.gap-text', { lang: course.locale, dir: course.dir }, parts.before, h('span.gap', { role: 'img', 'aria-label': tr('missing word') }), parts.after);
  ctx.choice(item, card, {
    kind: heard ? tr('Listening') : tr('Fill the gap'),
    instruction: heard ? tr('Which word did you hear?') : tr('Which word is missing?'),
    prompt: h('div.stack-sm', {}, heard ? listenPrompt(ctx, card) : null, h('div.prompt', {}, h('div.grow.stack-sm', {}, sentence, heard ? null : meaningText('div.small.muted', card.g)))),
    answer: parts.word,
    options,
    optionLang: true,
  });
  if (heard) ctx.playLater(card.t);
}

/** Put the characters of a sentence in order (Japanese and Chinese). */
export function spell(ctx, item, card, heard = false) {
  const { course, pool } = ctx;
  const { answer, tiles } = spellTiles(card.t, pool);
  const chosen = [];
  const line = h('div.answer-line', { dir: course.dir, role: 'list', 'aria-label': tr('Your answer') });
  const bank = h('div.tiles', { dir: course.dir, role: 'group', 'aria-label': tr('Character tiles') });
  const check = button(tr('Check'), () => grade(false), { disabled: true });
  const tileBtns = tiles.map((t) => h('button.tile', { type: 'button', lang: course.locale, onclick: () => (chosen.includes(t) || done ? null : (chosen.push(t), draw())) }, t.text));
  let done = false;
  function draw() {
    line.replaceChildren(...chosen.map((t, i) => h('button.tile', { type: 'button', role: 'listitem', lang: course.locale, 'aria-label': tr('{word}, remove', { word: t.text }), onclick: () => !done && (chosen.splice(i, 1), draw()) }, t.text)));
    tileBtns.forEach((b, i) => b.classList.toggle('used', chosen.includes(tiles[i])));
    check.disabled = !chosen.length;
  }
  function grade(viaKey) {
    if (done || !chosen.length) return;
    done = true;
    check.disabled = true;
    const mine = chosen.map((t) => t.text).join('');
    const ok = normalize(mine, course.code) === normalize(answer.join(''), course.code);
    ctx.feedback(item, card, ok ? 'correct' : 'wrong', ok ? null : mine, null, viaKey);
  }
  bank.append(...tileBtns);
  ctx.setKind(heard ? tr('Dictation') : tr('Write it'), !!item.retry);
  ctx.put(h('h2.instruction', {}, heard ? tr('Write what you hear') : tr('Write this ({language})', { language: langName(course) })), heard ? listenPrompt(ctx, card) : h('div.prompt', {}, meaningText('div.gloss', card.g)), line, bank);
  ctx.setFoot('', check);
  ctx.setKey((e) => {
    if (e.key === 'Enter' && chosen.length) (e.preventDefault(), grade(true));
    else if (e.key === 'Backspace' && chosen.length && !done) (chosen.pop(), draw());
  });
  if (heard) ctx.playLater(card.t);
}

/**
 * Record, play back and judge for yourself. Nothing is scored or uploaded, and
 * the recording is dropped when you move on. Returns the parts to place.
 */
export function recorderBox(ctx, { onRecorded, recordLabel = tr('Record'), hint = tr('Say it, then compare.') } = {}) {
  let rec = null;
  let url = null;
  let audio = null;
  let gone = false;
  const status = h('p.small.muted', { role: 'status', style: { margin: 0 } }, hint);
  const mine = h('button.btn.ghost', { type: 'button', hidden: true, onclick: () => { ctx.stopAudio(); audio?.pause(); audio = new Audio(url); audio.play().catch(() => {}); } }, icon('sound', 20), tr('Play mine'));
  const recBtn = h('button.btn.ghost', { type: 'button', onclick: toggle }, icon('mic', 20), recordLabel);
  const label = (t) => recBtn.replaceChildren(icon('mic', 20), t);
  const rate = (text, result, primary) => h(`button.btn.big.grow${primary ? '.primary' : '.ghost'}`, { type: 'button', disabled: true, onclick: () => ctx.advance(result) }, text);
  const notYet = rate(tr('Not yet'), 'wrong', false);
  const close = rate(tr('Close to it'), 'correct', true);

  async function toggle() {
    if (rec) return finish();
    if (!canRecord()) return void (status.textContent = tr('This device or browser cannot record.'));
    if (!(await ctx.askMic())) return;
    recBtn.disabled = true;
    ctx.stopAudio();
    audio?.pause();
    try {
      const started = await startRecording({ onAutoStop: finish });
      if (gone) return started.cancel();
      rec = started;
      label(tr('Stop'));
      status.textContent = tr('Recording… stop when you have finished.');
    } catch (e) {
      status.textContent = e?.name === 'NotAllowedError' ? tr('Microphone permission was denied. You can still listen and skip.') : tr('The microphone could not be started.');
    }
    recBtn.disabled = false;
  }
  async function finish() {
    const r = rec;
    rec = null;
    if (!r) return;
    const blob = await r.stop();
    if (gone || !blob) return;
    if (url) URL.revokeObjectURL(url);
    url = URL.createObjectURL(blob);
    mine.hidden = false;
    label(tr('Record again'));
    status.textContent = tr('Compare the two, then judge for yourself.');
    notYet.disabled = close.disabled = false;
    onRecorded?.();
  }
  ctx.onLeave(() => {
    gone = true;
    rec?.cancel();
    audio?.pause();
    if (url) URL.revokeObjectURL(url);
  });
  return {
    el: h('div.stack-sm', {}, h('div.row.wrap', {}, recBtn, mine), status, h('p.tiny.faint', { style: { margin: 0 } }, tr('Your recording stays on this device and is deleted when you continue. You are the judge: nothing is scored.'))),
    rate: h('div.row', {}, notYet, close),
    skip: h('button.link-btn.small', { type: 'button', onclick: () => ctx.skip() }, tr('Skip this one')),
  };
}

/** Echo: hear it, then say it the same way. */
export function speakEx(ctx, item, card) {
  const { course } = ctx;
  const box = recorderBox(ctx, { hint: tr('Listen first, then record yourself.') });
  ctx.setKind(tr('Echo'));
  ctx.put(
    h('h2.instruction', {}, tr('Say it like the model')),
    h('div.prompt', {}, ctx.speakerBtn(card.t, course.locale, { small: true }), h('div.grow.stack-sm', {}, ctx.targetText(card.t, course), meaningText('div.small.muted', card.g))),
    box.el);
  ctx.setFoot('', box.rate, box.skip);
  ctx.setKey(null);
  ctx.playLater(card.t);
}

/** Write your own sentence with a given word, then check it yourself. */
export function compose(ctx, item, card) {
  const { course, pool } = ctx;
  const tokens = tokenize(card.t, course.locale, course.code);
  const word = tokens[Math.max(0, gapIndex(tokens))] ?? card.t;
  const input = h('textarea.type-input.compact', { 'aria-label': tr('Your sentence ({language})', { language: langName(course) }), lang: course.locale, dir: course.dir, autocapitalize: 'off', autocomplete: 'off', spellcheck: 'false', placeholder: tr('Type here ({language})', { language: langName(course) }) });
  const checks = [tr('I used the word.'), tr('It says something I could really use.'), tr('I read it once more for spelling.')];
  const list = h('div.stack-sm', { hidden: true },
    h('p.small.muted', { style: { margin: 0 } }, tr('One way it is used:')),
    ctx.targetText(card.t, course), meaningText('div.small.muted', card.g),
    checks.map((c) => h('label.check-row', {}, h('input', { type: 'checkbox' }), c)),
    h('p.tiny.faint', { style: { margin: 0 } }, tr('This is not graded, and your sentence is not saved.')));
  const go = button(tr('Check it yourself'), () => step(), { disabled: true });
  let shown = false;
  function step() {
    if (shown) return ctx.skip();
    shown = true;
    input.disabled = true;
    list.hidden = false;
    go.replaceChildren(tr('Continue'));
  }
  input.addEventListener('input', () => (go.disabled = !input.value.trim()));
  ctx.setKind(tr('Your sentence'));
  ctx.put(h('h2.instruction', {}, tr('Write a sentence of your own')), h('div.prompt', {}, ctx.targetText(word, course)), input, letterKeys(course, pool, input), list);
  ctx.setFoot('', go, h('button.link-btn.small', { type: 'button', onclick: () => ctx.skip() }, tr('Skip this one')));
  ctx.setKey(null);
}

/** Say why before the system asks for the microphone. */
export const micReason = () => confirmDialog(tr('Use your microphone?'), tr('Spark records you so you can compare yourself with the model. The recording stays on this device and is deleted when you continue.'), tr('Continue'));
