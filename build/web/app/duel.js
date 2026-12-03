// Pass-and-play: two people, one phone, the same sentences. Each answers in
// turn without seeing the other's pick, then both answers are shown. Nothing
// is saved: a duel never changes anyone's progress or review dates.

import { h, icon, onBack, announce } from './ui.js';
import { swap } from './motion.js';
import { tr } from './i18n.js';
import { duelScore } from './fun.js';

/**
 * questions: [{ t, g, options: [meanings] }], in play order.
 * view: { course, speakerBtn(text, locale, opts), targetText(text, course), meaningText(sel, text), onDone() }
 */
export function runDuel(questions, view) {
  const { course } = view;
  const names = [tr('Player 1'), tr('Player 2')];
  const rounds = [];
  const body = h('div.session-body', { 'aria-live': 'polite' });
  const foot = h('div.session-foot');
  // One bar per sentence, rising to full height on the last one.
  const stair = h('div.duel-stair', { 'aria-hidden': 'true' }, questions.map((_, k) => h('i', { style: { height: `${Math.round(((k + 1) / questions.length) * 100)}%` } })));
  const root = h('div.session.duel', { role: 'dialog', 'aria-modal': 'true', 'aria-label': tr('Play with a friend') },
    h('div.session-top', {}, h('button.icon-btn.plain', { type: 'button', 'aria-label': tr('Quit'), onclick: () => close() }, icon('close', 24)), stair),
    body, foot);
  document.body.append(root);
  document.body.style.overflow = 'hidden';
  const release = onBack(() => close());
  let closed = false;

  function close() {
    if (closed) return;
    closed = true;
    release();
    root.remove();
    document.body.style.overflow = '';
    view.onDone();
  }
  const show = (...nodes) => swap(body, () => h('div.stage', {}, ...nodes.filter(Boolean)));
  const setFoot = (...children) => foot.replaceChildren(h('div.inner', {}, ...children));
  const once = (fn) => { let used = false; return (...a) => { if (!used) { used = true; fn(...a); } }; };
  const button = (label, fn, cls = '.primary') => {
    const b = h(`button.btn${cls}.big.block`, { type: 'button', onclick: once(fn) }, label);
    setFoot(b);
    requestAnimationFrame(() => b.focus({ preventScroll: true }));
    return b;
  };

  function handoff(player, then) {
    show(h('div.duel-pass.stack', {}, h('span.duel-who', {}, String(player + 1)), h('h2', {}, tr('Pass the phone to {player}', { player: names[player] })), h('p.muted', {}, tr('No peeking at the other answer.'))));
    button(tr('Ready'), then);
  }

  function ask(i, player, then) {
    const q = questions[i];
    let picked = null;
    const opts = q.options.map((text, k) => h('button.option', { type: 'button', 'aria-pressed': 'false', onclick: () => {
      picked = k;
      opts.forEach((b, j) => b.setAttribute('aria-pressed', String(j === k)));
      ok.disabled = false;
    } }, h('span.key', { 'aria-hidden': 'true' }, String(k + 1)), view.meaningText('span.grow', text)));
    show(
      h('p.duel-turn', {}, tr("{player}'s turn", { player: names[player] }), h('span.num', {}, ` · ${i + 1}/${questions.length}`)),
      h('h2.instruction', {}, tr('What does this mean?')),
      h('div.prompt', {}, view.speakerBtn(q.t, course.locale, { small: true }), view.targetText(q.t, course)),
      h('div.options', { role: 'group', 'aria-label': tr('Answers') }, opts));
    const ok = button(tr('Lock it in'), () => then(q.options[picked] === q.g));
    ok.disabled = true;
  }

  function reveal(i, right) {
    const q = questions[i];
    rounds.push(right);
    const { team } = duelScore(rounds);
    if (right[0] && right[1]) stair.children[team - 1]?.classList.add('on');
    const line = (p) => h(`div.duel-result${right[p] ? '.good' : '.bad'}`, {}, icon(right[p] ? 'check' : 'cross', 20), h('b', {}, names[p]), h('span', {}, right[p] ? tr('Right') : tr('Not quite')));
    const both = right[0] && right[1];
    announce(both ? tr('Both right: the team climbs a step.') : tr('Correct answer: {answer}', { answer: q.g }));
    show(
      h('div.prompt', {}, view.targetText(q.t, course)),
      view.meaningText('div.gloss', q.g),
      h('div.stack-sm', {}, line(0), line(1)),
      h('p.muted', {}, both ? tr('Both right: the team climbs a step.') : tr('The team climbs only when both are right.')));
    button(i + 1 < questions.length ? tr('Next sentence') : tr('See the result'), () => (i + 1 < questions.length ? round(i + 1) : end()));
  }

  // Who answers first swaps every sentence, so neither player always waits.
  function round(i) {
    const first = i % 2;
    const second = 1 - first;
    const right = [false, false];
    handoff(first, () => ask(i, first, (a) => {
      right[first] = a;
      handoff(second, () => ask(i, second, (b) => ((right[second] = b), reveal(i, right))));
    }));
  }

  function end() {
    const s = duelScore(rounds);
    const lead = s.p1 === s.p2 ? tr("It's a draw!") : tr('{player} wins!', { player: names[s.p1 > s.p2 ? 0 : 1] });
    show(h('div.complete', {},
      h('h1', {}, lead),
      h('div.stats', {},
        h('div.stat', {}, h('b.num', {}, String(s.p1)), h('span', {}, names[0])),
        h('div.stat', {}, h('b.num', {}, String(s.p2)), h('span', {}, names[1])),
        h('div.stat', {}, h('b.num', {}, `${s.team}/${questions.length}`), h('span', {}, tr('team steps')))),
      h('p.muted', {}, tr('Duels never change your progress or review dates.'))));
    button(tr('Done'), close);
  }

  show(h('div.duel-pass.stack', {},
    h('h1', {}, tr('Play with a friend')),
    h('p.muted', {}, tr('Take turns on the same {n} sentences. You each answer without seeing the other, then both answers are shown. When you are both right, the team climbs a step.', { n: questions.length }))));
  button(tr('Start'), () => round(0));
}
