// The stairs: a climb shown as steps you tap. Used for lessons, vocabulary
// topics and letter groups. The first step is at the bottom; passing one moves
// the climber up. Only the part around the climber is shown, so the page stays
// short however long the climb is.

import { h, icon, brandMark } from './ui.js';
import { animate, DUR, EASE_OUT } from './motion.js';
import { tr, trn } from './i18n.js';

/** Steps per flight; each flight climbs the other way. */
export const FLIGHT = 5;

/** Steps kept in view below and above the climber. */
const BEHIND = 3;
const AHEAD = 2;
/** A climb this short is shown whole. */
const FEW = 5;

/**
 * The steps to show around the climber; everything else is folded into a count.
 * Pure, so it can be tested.
 */
export function visibleSteps(total, at, { all = false } = {}) {
  if (all || total <= FEW) return { from: 0, to: total, below: 0, above: 0 };
  const from = Math.max(0, at - BEHIND);
  const to = Math.min(total, Math.max(at + AHEAD + 1, FEW - 1));
  return { from, to, below: from, above: total - to };
}

/**
 * steps: [{ id, title, text, textAttrs, state: 'done'|'current'|'open'|'locked', label, onTap }]
 * in climbing order. `key` names the climb, so the climber only hops within it.
 */
export function stairs({ key, label, steps, outfit = null, landings = [] }) {
  const root = h('div.stairs', { 'data-climb': key });
  const cur = steps.findIndex((s) => s.state === 'current');
  const at = cur >= 0 ? cur : steps.every((s) => s.state === 'done') ? steps.length - 1 : 0;

  const step = (s, i) => h(`li.s${i % FLIGHT}`, {},
    h(`button.step.${s.state}`, {
      type: 'button', 'data-step': s.id, 'aria-label': s.label,
      'aria-current': s.state === 'current' ? 'step' : null,
      'aria-disabled': s.state === 'locked' ? 'true' : null,
      onclick: s.onTap,
    },
    s.state === 'current' ? h('span.climber', { 'data-at': s.id, 'aria-hidden': 'true' }, brandMark(24, 12, outfit)) : null,
    h('span.step-mark', { 'aria-hidden': 'true' }, s.state === 'done' ? icon('check', 20) : s.state === 'locked' ? icon('lockclosed', 15) : h('span.num', {}, String(i + 1))),
    h('span.step-text', {}, h('b', {}, s.title), s.text ? h('small', s.textAttrs ?? {}, s.text) : null),
    s.state === 'current' ? h('span.step-go', { 'aria-hidden': 'true' }, icon('chevron', 22)) : null));

  function draw(all) {
    const v = visibleSteps(steps.length, at, { all });
    const flights = [];
    for (let f = Math.floor(v.from / FLIGHT); f * FLIGHT < v.to; f++) {
      const first = Math.max(v.from, f * FLIGHT);
      const last = Math.min(v.to, (f + 1) * FLIGHT);
      // The climber stands above its step: leave room when nothing narrower is there.
      const top = cur === last - 1 && (cur % FLIGHT === FLIGHT - 1 || cur === v.to - 1);
      flights.push(h(`ol.flight${f % 2 ? '.back' : ''}${top ? '.top' : ''}`, { start: String(first + 1) }, steps.slice(first, last).map((s, k) => step(s, first + k))));
      // A landing sits at the top of a whole flight: a short test, never a gate.
      const land = landings[f];
      if (land && last === Math.min(steps.length, (f + 1) * FLIGHT)) {
        flights.push(h(`button.landing.${land.state}`, { type: 'button', 'aria-label': land.label, 'aria-disabled': land.state === 'locked' ? 'true' : null, onclick: land.onTap },
          h('span.landing-mark', { 'aria-hidden': 'true' }, icon(land.state === 'done' ? 'check' : land.state === 'locked' ? 'lockclosed' : 'flag', 18)),
          h('span.step-text', {}, h('b', {}, land.title), land.text ? h('small', {}, land.text) : null)));
      }
    }
    const fold = (n, text) => (n ? h('button.fold', { type: 'button', onclick: () => draw(true) }, text) : null);
    root.replaceChildren(...[
      fold(v.above, trn(v.above, '{n} more step above', '{n} more steps above')),
      h('div.flights', { role: 'group', 'aria-label': label }, flights),
      fold(v.below, trn(v.below, '{n} step below', '{n} steps below')),
    ].filter(Boolean));
  }
  draw(false);
  return root;
}

/** Remember where the climber stands before the page is drawn again. */
export function climberSpot() {
  const el = document.querySelector('.climber');
  if (!el) return null;
  return { climb: el.closest('.stairs').dataset.climb, at: el.dataset.at, rect: el.getBoundingClientRect() };
}

/** After drawing: hop from the old step to the new one, and bring it into view. */
export function climb(before) {
  const el = document.querySelector('.climber');
  if (!el || !before || before.climb !== el.closest('.stairs').dataset.climb || before.at === el.dataset.at) return;
  const button = el.closest('.step');
  const r = button.getBoundingClientRect();
  if (r.top < 80 || r.bottom > innerHeight - 90) button.scrollIntoView({ block: 'center' });
  const now = el.getBoundingClientRect();
  const dx = before.rect.left - now.left;
  const dy = before.rect.top - now.top;
  if (Math.abs(dy) > innerHeight) return;
  animate(el, [
    { transform: `translate(${dx}px, ${dy}px)` },
    { transform: `translate(${dx / 2}px, ${dy / 2 - 26}px)`, offset: 0.55 },
    { transform: 'translate(0, 0)' },
  ], { duration: DUR.page, easing: EASE_OUT });
  animate(button, [{ opacity: 0.4 }, { opacity: 1 }], { duration: DUR.page });
}

/** Round buttons to the other things to learn. items: [{ id, icon, label, count, total, onTap, due }] */
export function quickButtons(items) {
  return h('div.quick', { role: 'group', 'aria-label': tr('More to learn') }, items.map((q) =>
    h(`button.quick-btn${q.due ? '.due' : ''}`, { type: 'button', onclick: q.onTap },
      h('span.quick-icon', { 'aria-hidden': 'true' }, icon(q.icon, 24)),
      h('b', {}, q.label),
      h('small.num', {}, q.note))));
}

/** Two views of one page, one at a time. views: [{ label, build() }] */
export function switcher(label, views) {
  const body = h('div.stack');
  const bar = h('div.seg', { role: 'group', 'aria-label': label });
  const show = (at) => {
    bar.replaceChildren(...views.map((v, i) => h('button', { type: 'button', 'aria-pressed': String(i === at), onclick: () => (show(i), bar.children[i].focus()) }, v.label)));
    body.replaceChildren(views[at].build());
  };
  show(0);
  return h('div.stack', {}, h('div.row', {}, bar), body);
}

/** A row of small buttons, one thing shown under it. items: [{ label, build() }] */
export function picks(label, items, start = 0) {
  const body = h('div.stack');
  const row = h(`div.${items.length > 12 ? 'rail' : 'picks'}`, { role: 'group', 'aria-label': label });
  const show = (at, focus) => {
    row.replaceChildren(...items.map((c, i) => h('button.pick', { type: 'button', 'aria-pressed': String(i === at), onclick: () => show(i, true) }, c.label)));
    body.replaceChildren(items[at].build());
    if (focus) row.children[at].focus({ preventScroll: true });
    requestAnimationFrame(() => items.length > 12 && row.scrollTo?.({ left: row.children[at].offsetLeft - (row.clientWidth - row.children[at].offsetWidth) / 2 }));
  };
  show(start);
  return h('div.stack', {}, row, body);
}
