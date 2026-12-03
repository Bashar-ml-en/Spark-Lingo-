import { tr } from './i18n.js';
import { animate, DUR } from './motion.js';

// Tiny DOM helpers. Content is always set with textContent, never innerHTML,
// so course text can never inject markup.

export function h(tag, props = {}, ...children) {
  const [name, ...classes] = tag.split('.');
  const el = document.createElement(name || 'div');
  if (classes.length) el.className = classes.join(' ');
  for (const [k, v] of Object.entries(props ?? {})) {
    if (v == null || v === false) continue;
    if (k === 'class') el.className += (el.className ? ' ' : '') + v;
    else if (k === 'style' && typeof v === 'object') Object.assign(el.style, v);
    else if (k.startsWith('on') && typeof v === 'function') el.addEventListener(k.slice(2).toLowerCase(), v);
    else if (k === 'text') el.textContent = v;
    else if (v === true) el.setAttribute(k, '');
    else el.setAttribute(k, v);
  }
  append(el, children);
  return el;
}

// Meanings are written in the learner's own language, which may read the other
// way or need its own letter shapes.
let meaningLang = { locale: 'und', dir: 'auto' };
export const setMeaningLang = (m) => (meaningLang = m);
export const meaningAttrs = () => ({ lang: meaningLang.locale, dir: meaningLang.dir });
export const meaningText = (tag, text) => (text ? h(tag, meaningAttrs(), text) : null);

function append(el, children) {
  for (const c of children.flat(Infinity)) {
    if (c == null || c === false) continue;
    el.append(c instanceof Node ? c : document.createTextNode(String(c)));
  }
}

const PATHS = {
  learn: 'M12 3 2 8l10 5 8-4v6h2V8L12 3Zm-6 9.2V16c0 2 2.7 4 6 4s6-2 6-4v-3.8l-6 3-6-3Z',
  review: 'M12 4a8 8 0 1 0 7.75 10h-2.1A6 6 0 1 1 12 6c1.66 0 3.14.69 4.22 1.78L13 11h7V4l-2.35 2.35A7.96 7.96 0 0 0 12 4Z',
  explore: 'M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm3.5 6.5-2 5-5 2 2-5 5-2Z',
  me: 'M12 12a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9Zm0 2c-4.4 0-8 2.2-8 5v2h16v-2c0-2.8-3.6-5-8-5Z',
  flame: 'M13.5 2s.9 3-1.4 5.6C10.4 9.5 8 10.8 8 14a4 4 0 0 0 8 0c0-1.3-.5-2.3-1-3 2.4.7 4 3 4 5.5A7 7 0 0 1 5 16c0-4.6 3.2-6.7 5.3-9C12.4 4.7 13.5 2 13.5 2Z',
  bolt: 'M13 2 4 14h6l-1 8 9-12h-6l1-8Z',
  close: 'M6.4 5 5 6.4 10.6 12 5 17.6 6.4 19l5.6-5.6 5.6 5.6 1.4-1.4-5.6-5.6L19 6.4 17.6 5 12 10.6 6.4 5Z',
  sound: 'M3 9v6h4l5 5V4L7 9H3Zm13.5 3A4.5 4.5 0 0 0 14 8v8a4.5 4.5 0 0 0 2.5-4ZM14 3.2v2.1a7 7 0 0 1 0 13.4v2.1a9 9 0 0 0 0-17.6Z',
  slow: 'M12 4a8 8 0 1 0 0 16 8 8 0 0 0 0-16Zm1 4v4.4l3.2 1.9-.8 1.3L11 13V8h2Z',
  check: 'M9 16.2 4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4L9 16.2Z',
  cross: 'M6.4 5 5 6.4 10.6 12 5 17.6 6.4 19l5.6-5.6 5.6 5.6 1.4-1.4-5.6-5.6L19 6.4 17.6 5 12 10.6 6.4 5Z',
  mic: 'M12 14a3 3 0 0 0 3-3V5a3 3 0 0 0-6 0v6a3 3 0 0 0 3 3Zm5-3a5 5 0 0 1-10 0H5a7 7 0 0 0 6 6.9V21h2v-3.1A7 7 0 0 0 19 11h-2Z',
  chevron: 'M9.3 6.7 10.7 5.3 17.4 12l-6.7 6.7-1.4-1.4 5.3-5.3-5.3-5.3Z',
  globe: 'M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm6.9 6h-3a15.6 15.6 0 0 0-1.4-3.6A8 8 0 0 1 18.9 8ZM12 4a14 14 0 0 1 1.9 4h-3.8A14 14 0 0 1 12 4ZM4.3 14a8 8 0 0 1 0-4h3.4a16 16 0 0 0 0 4H4.3Zm.8 2h3a15.6 15.6 0 0 0 1.4 3.6A8 8 0 0 1 5.1 16Zm3-8h-3a8 8 0 0 1 4.4-3.6A15.6 15.6 0 0 0 8.1 8ZM12 20a14 14 0 0 1-1.9-4h3.8A14 14 0 0 1 12 20Zm2.3-6H9.7a14.7 14.7 0 0 1 0-4h4.6a14.7 14.7 0 0 1 0 4Zm.2 5.6a15.6 15.6 0 0 0 1.4-3.6h3a8 8 0 0 1-4.4 3.6Zm1.8-5.6a16 16 0 0 0 0-4h3.4a8 8 0 0 1 0 4h-3.4Z',
  lock: 'M17 9h-1V7a4 4 0 0 0-8 0v2H7a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-9a2 2 0 0 0-2-2Zm-7-2a2 2 0 0 1 4 0v2h-4V7Z',
  star: 'M12 17.3 18.2 21l-1.6-7 5.4-4.7-7.2-.6L12 2 9.2 8.7 2 9.3 7.4 14l-1.6 7L12 17.3Z',
  backspace: 'M22 3H7c-.7 0-1.2.4-1.6.9L0 12l5.4 8.1c.4.5.9.9 1.6.9h15a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2Zm-3 12.6L17.6 17 14 13.4 10.4 17 9 15.6l3.6-3.6L9 8.4 10.4 7 14 10.6 17.6 7 19 8.4 15.4 12l3.6 3.6Z',
  info: 'M11 7h2v2h-2V7Zm0 4h2v6h-2v-6Zm1-9a10 10 0 1 0 0 20 10 10 0 0 0 0-20Z',
  flag: 'M5 21V4h9l.5 2H20v10h-7l-.5-2H7v7H5Z',
  book: 'M12 5.5C10.3 4.5 7.8 4 5 4H2v15h3c2.8 0 5.3.5 7 1.5 1.7-1 4.2-1.5 7-1.5h3V4h-3c-2.8 0-5.3.5-7 1.5Zm-1 12.2c-1.6-.5-3.7-.7-6-.7H4V6h1c2.6 0 4.7.5 6 1.2v10.5Zm9-.7h-1c-2.3 0-4.4.2-6 .7V7.2C14.3 6.500 16.400 6 19 6h1v11Z',
  pencil: 'M3 17.200V21h3.800L17.900 9.900l-3.800-3.800L3 17.200ZM20.700 7a1 1 0 0 0 0-1.400l-2.300-2.300a1 1 0 0 0-1.400 0l-1.800 1.800 3.800 3.800L20.700 7Z',
  send: 'M3 20.5v-6.2L11 12 3 9.7V3.5L21.5 12 3 20.5Z',
  // Unit icons (one consistent family; replaces emoji)
  basics: 'm12.9 15.1-2.5-2.5a17.4 17.4 0 0 0 3.7-6.6H17V4h-7V2H8v2H1v2h11.2A15.8 15.8 0 0 1 9 11.4 15.6 15.6 0 0 1 6.7 8h-2a17.6 17.6 0 0 0 2.9 4.5l-5.1 5L4 19l5-5 3.1 3.1.8-2ZM18.5 10h-2L12 22h2l1.1-3h4.8l1.1 3h2l-4.5-12Zm-2.6 7 1.6-4.3 1.6 4.3h-3.2Z',
  people: 'M16 11a3 3 0 1 0 0-6 3 3 0 0 0 0 6Zm-8 0a3 3 0 1 0 0-6 3 3 0 0 0 0 6Zm0 2c-2.7 0-8 1.3-8 4v3h16v-3c0-2.7-5.3-4-8-4Zm8 0c-.3 0-.7 0-1.1.1 1.2.9 2.1 2.1 2.1 3.9v3h7v-3c0-2.7-5.3-4-8-4Z',
  food: 'M20 3H4v10a4 4 0 0 0 4 4h6a4 4 0 0 0 4-4v-3h2a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2Zm0 5h-2V5h2v3ZM4 19h16v2H4v-2Z',
  home: 'M10 20v-6h4v6h5v-8h3L12 3 2 12h3v8h5Z',
  travel: 'M12 2c-4 0-8 .5-8 4v9.5A3.5 3.5 0 0 0 7.5 19L6 20.5v.5h2.2l2-2h3.6l2 2H18v-.5L16.5 19a3.5 3.5 0 0 0 3.5-3.5V6c0-3.5-3.6-4-8-4ZM7.5 17a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3Zm3.5-7H6V6h5v4Zm2 0V6h5v4h-5Zm3.5 7a1.5 1.5 0 1 1 0-3 1.5 1.5 0 0 1 0 3Z',
  shopping: 'M18 6h-2a4 4 0 0 0-8 0H6a2 2 0 0 0-2 2v12a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2Zm-6-2a2 2 0 0 1 2 2h-4a2 2 0 0 1 2-2Zm6 16H6V8h2v2h2V8h4v2h2V8h2v12Z',
  time: 'M6.8 4.8 5 3 3.6 4.4l1.8 1.8 1.4-1.4ZM4 10.5H1v2h3v-2Zm9-9.9h-2v3h2v-3Zm7.5 3.8L19 3l-1.8 1.8 1.4 1.4 1.9-1.8Zm-3.3 13.8 1.8 1.8 1.4-1.4-1.8-1.8-1.4 1.4ZM20 10.5v2h3v-2h-3Zm-8-5a6 6 0 1 0 0 12 6 6 0 0 0 0-12Zm-1 16.9h2v-3h-2v3Zm-7.5-3.8L5 20l1.8-1.8-1.4-1.4-1.9 1.8Z',
  work: 'M20 6h-4V4a2 2 0 0 0-2-2h-4a2 2 0 0 0-2 2v2H4a2 2 0 0 0-2 2v11a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V8a2 2 0 0 0-2-2Zm-6 0h-4V4h4v2Z',
  health: 'M12 21.4 10.6 20C5.4 15.4 2 12.3 2 8.5 2 5.4 4.4 3 7.5 3c1.7 0 3.4.8 4.5 2.1C13.1 3.8 14.8 3 16.5 3 19.6 3 22 5.4 22 8.5c0 3.8-3.4 6.9-8.6 11.5L12 21.4Z',
  feelings: 'M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm3.5 6a1.5 1.5 0 1 1 0 3 1.5 1.5 0 0 1 0-3Zm-7 0a1.5 1.5 0 1 1 0 3 1.5 1.5 0 0 1 0-3ZM12 17.5a5.5 5.5 0 0 1-5.1-3.5h10.2a5.5 5.5 0 0 1-5.1 3.5Z',
  conversation: 'M21 6h-2v9H6v2a1 1 0 0 0 1 1h11l4 4V7a1 1 0 0 0-1-1Zm-4 6V3a1 1 0 0 0-1-1H3a1 1 0 0 0-1 1v14l4-4h10a1 1 0 0 0 1-1Z',
  memory: 'M13 3a9 9 0 0 0-9 9H1l3.9 3.9.1.1L9 12H6a7 7 0 1 1 2.1 5l-1.4 1.4A9 9 0 1 0 13 3Zm-1 5v5l4.3 2.5.7-1.2-3.5-2.1V8H12Z',
  lockclosed: 'M17 9h-1V7a4 4 0 0 0-8 0v2H7a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-9a2 2 0 0 0-2-2Zm-7-2a2 2 0 0 1 4 0v2h-4V7Z',
};

/** Icon name for a course unit id like "es_food". */
export const unitIcon = (unitId) => {
  const key = String(unitId).split('_').slice(1).join('_');
  return key in PATHS ? key : 'conversation';
};

/**
 * The Spark Lingo mark ("Script burst"): eight strokes, each in a course
 * accent. Colours come from --burst-1..8 so dark mode uses the lighter set.
 * Geometry is shared with scripts/make_icons.py (BURST there).
 */
export const BURST = [
  [50, 34, 50, 6], [61.3, 38.7, 74, 26], [66, 50, 94, 50], [61.3, 61.3, 74, 74],
  [50, 66, 50, 94], [38.7, 61.3, 26, 74], [34, 50, 6, 50], [38.7, 38.7, 26, 26],
];
// Climber outfits (app/fun.js OUTFITS), drawn in the burst's 0–100 space.
// Parts above the burst overflow its box. Colours come from the stylesheet.
const OUTFIT_ART = {
  party: [['polygon', { points: '30,4 70,4 50,-40', class: 'o-violet' }], ['path', { d: 'M38 -14 H62 M44 -27 H56', class: 'o-stripe' }], ['circle', { cx: 50, cy: -42, r: 8, class: 'o-gold' }]],
  crown: [['polygon', { points: '26,6 26,-24 38,-10 50,-30 62,-10 74,-24 74,6', class: 'o-gold' }]],
  headphones: [['path', { d: 'M20 52 A30 32 0 0 1 80 52', class: 'o-line' }], ['rect', { x: 10, y: 40, width: 16, height: 24, rx: 5, class: 'o-ink' }], ['rect', { x: 74, y: 40, width: 16, height: 24, rx: 5, class: 'o-ink' }]],
  glasses: [['circle', { cx: 38, cy: 50, r: 11, class: 'o-line' }], ['circle', { cx: 62, cy: 50, r: 11, class: 'o-line' }], ['path', { d: 'M49 50 H51', class: 'o-line' }]],
  bow: [['polygon', { points: '50,76 30,64 30,88', class: 'o-main' }], ['polygon', { points: '50,76 70,64 70,88', class: 'o-main' }], ['circle', { cx: 50, cy: 76, r: 6, class: 'o-ink' }]],
  flower: [['circle', { cx: 78, cy: 12, r: 8, class: 'o-pink' }], ['circle', { cx: 92, cy: 22, r: 8, class: 'o-pink' }], ['circle', { cx: 64, cy: 22, r: 8, class: 'o-pink' }], ['circle', { cx: 72, cy: 36, r: 8, class: 'o-pink' }], ['circle', { cx: 86, cy: 36, r: 8, class: 'o-pink' }], ['circle', { cx: 78, cy: 25, r: 7, class: 'o-gold' }]],
  cap: [['path', { d: 'M26 6 A24 26 0 0 1 74 6 Z', class: 'o-violet' }], ['rect', { x: 60, y: 0, width: 34, height: 9, rx: 4, class: 'o-violet' }]],
  wizard: [['polygon', { points: '24,6 76,6 42,-50', class: 'o-violet' }], ['circle', { cx: 50, cy: -12, r: 6, class: 'o-gold' }]],
  scarf: [['path', { d: 'M28 68 Q50 82 72 68 L72 80 Q50 94 28 80 Z', class: 'o-main' }], ['rect', { x: 56, y: 78, width: 12, height: 22, rx: 4, class: 'o-main' }]],
  star: [['polygon', { points: '50,-44 57,-28 74,-28 60,-18 65,-2 50,-11 35,-2 40,-18 26,-28 43,-28', class: 'o-gold' }]],
};

/** The brand burst, wearing an outfit when one is given. */
export function brandMark(size = 30, strokeWidth = 11, outfit = null) {
  const ns = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(ns, 'svg');
  svg.setAttribute('viewBox', '0 0 100 100');
  svg.setAttribute('width', size);
  svg.setAttribute('height', size);
  svg.setAttribute('aria-hidden', 'true');
  svg.setAttribute('class', 'burst');
  BURST.forEach(([x1, y1, x2, y2], i) => {
    const l = document.createElementNS(ns, 'line');
    for (const [k, v] of Object.entries({ x1, y1, x2, y2 })) l.setAttribute(k, v);
    l.setAttribute('stroke', `var(--burst-${i + 1})`);
    l.setAttribute('stroke-width', strokeWidth);
    l.setAttribute('stroke-linecap', 'round');
    svg.append(l);
  });
  if (OUTFIT_ART[outfit]) {
    svg.classList.add('dressed');
    const g = document.createElementNS(ns, 'g');
    g.setAttribute('class', `outfit o-${outfit}`);
    for (const [tag, attrs] of OUTFIT_ART[outfit]) {
      const el = document.createElementNS(ns, tag);
      for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v);
      g.append(el);
    }
    svg.append(g);
  }
  return svg;
}
export const OUTFIT_IDS = Object.keys(OUTFIT_ART);

export function icon(name, size = 22, label) {
  const ns = 'http://www.w3.org/2000/svg';
  const svg = document.createElementNS(ns, 'svg');
  svg.setAttribute('viewBox', '0 0 24 24');
  svg.setAttribute('width', size);
  svg.setAttribute('height', size);
  svg.setAttribute('fill', 'currentColor');
  if (label) {
    svg.setAttribute('role', 'img');
    svg.setAttribute('aria-label', label);
  } else svg.setAttribute('aria-hidden', 'true');
  const p = document.createElementNS(ns, 'path');
  p.setAttribute('d', PATHS[name] ?? PATHS.info);
  svg.append(p);
  return svg;
}

/** Announce a message to screen readers. */
export function announce(text) {
  const live = document.getElementById('live');
  if (!live) return;
  live.textContent = '';
  requestAnimationFrame(() => (live.textContent = text));
}

export function toast(text, ms = 2600) {
  const t = h('div.toast', { role: 'status' }, text);
  document.body.append(t);
  requestAnimationFrame(() => t.classList.add('show'));
  setTimeout(() => {
    t.classList.remove('show');
    setTimeout(() => t.remove(), 300);
  }, ms);
}

// ---------- Back button (Android system back, browser back) ----------
// Overlays (lesson screen, dialogs) push a history entry so the back gesture
// closes the overlay instead of leaving the app.
const backHandlers = [];
let ignorePops = 0;
if (typeof window !== 'undefined') {
  window.addEventListener('popstate', () => {
    if (ignorePops > 0) return void ignorePops--;
    const top = backHandlers[backHandlers.length - 1];
    if (!top) return;
    history.pushState({ overlay: true }, ''); // keep an entry until the overlay closes itself
    top.fn();
  });
}

/** Register a back handler; returns release() to call when the overlay closes. */
export function onBack(fn) {
  history.pushState({ overlay: true }, '');
  const entry = { fn };
  backHandlers.push(entry);
  let released = false;
  return () => {
    if (released) return;
    released = true;
    const i = backHandlers.indexOf(entry);
    if (i >= 0) backHandlers.splice(i, 1);
    ignorePops++;
    history.back();
  };
}

/** Accessible modal dialog using <dialog>. Resolves with the value passed to close(). */
export function modal(build, { label = tr('Dialog'), className = '', onOpen } = {}) {
  return new Promise((resolve) => {
    const dlg = h('dialog.sheet', { 'aria-label': label, class: className });
    let release = () => {};
    let closing = false;
    const sheetMode = () => matchMedia('(max-width: 600px)').matches;
    const close = async (v) => {
      if (closing) return;
      closing = true;
      release();
      // Exits are quicker and subtler than entrances.
      await Promise.all([
        animate(dlg, sheetMode()
          ? [{ transform: 'translateY(0)', opacity: 1 }, { transform: 'translateY(24px)', opacity: 0 }]
          : [{ transform: 'scale(1)', opacity: 1 }, { transform: 'scale(0.98)', opacity: 0 }], { duration: 150 }),
        animate(dlg, [{ opacity: 1 }, { opacity: 0 }], { duration: 150, pseudoElement: '::backdrop' }),
      ]);
      dlg.close();
      dlg.remove();
      resolve(v);
    };
    dlg.append(build(close));
    dlg.addEventListener('cancel', (e) => (e.preventDefault(), close(undefined)));
    dlg.addEventListener('click', (e) => e.target === dlg && close(undefined));
    document.body.append(dlg);
    dlg.showModal();
    release = onBack(() => close(undefined));
    onOpen?.(dlg);
    animate(dlg, sheetMode()
      ? [{ transform: 'translateY(100%)' }, { transform: 'translateY(0)' }]
      : [{ transform: 'scale(0.96)', opacity: 0 }, { transform: 'scale(1)', opacity: 1 }], { duration: DUR.panel });
    animate(dlg, [{ opacity: 0 }, { opacity: 1 }], { duration: DUR.panel, pseudoElement: '::backdrop' });
  });
}

export function confirmDialog(title, body, okLabel = 'OK', danger = false) {
  return modal(
    (close) =>
      h('div.sheet-body', {},
        h('h2.sheet-title', { text: title }),
        h('p.muted', { text: body }),
        h('div.row.end', {},
          h('button.btn.ghost', { onclick: () => close(false) }, tr('Cancel')),
          h(`button.btn${danger ? '.danger' : '.primary'}`, { onclick: () => close(true) }, okLabel),
        ),
      ),
    { label: title },
  );
}

/** Ring progress indicator (0..1). */
export function ring(value, size = 44, stroke = 5, label = '') {
  const ns = 'http://www.w3.org/2000/svg';
  const r = (size - stroke) / 2;
  const c = 2 * Math.PI * r;
  const svg = document.createElementNS(ns, 'svg');
  svg.setAttribute('width', size);
  svg.setAttribute('height', size);
  svg.setAttribute('viewBox', `0 0 ${size} ${size}`);
  svg.setAttribute('class', 'ring');
  svg.setAttribute('role', 'img');
  svg.setAttribute('aria-label', label);
  const mk = (cls, dash) => {
    const el = document.createElementNS(ns, 'circle');
    el.setAttribute('cx', size / 2);
    el.setAttribute('cy', size / 2);
    el.setAttribute('r', r);
    el.setAttribute('stroke-width', stroke);
    el.setAttribute('class', cls);
    if (dash != null) {
      el.setAttribute('stroke-dasharray', `${dash} ${c}`);
      el.setAttribute('transform', `rotate(-90 ${size / 2} ${size / 2})`);
    }
    return el;
  };
  svg.append(mk('ring-track'), mk('ring-fill', Math.max(0.001, Math.min(1, value)) * c));
  return svg;
}

// ---------- Flags ----------

/**
 * Flag artwork per language, self-hosted in app/flags (flag-icons, MIT). A
 * language is not a country, so the language name always stays next to it,
 * and Arabic, spoken in over twenty countries, gets its own script as a badge.
 */
export const FLAG_FILE = Object.freeze({ ms: 'my', de: 'de', en: 'gb', es: 'es', fr: 'fr', it: 'it', pt: 'br', tl: 'ph', ru: 'ru', hi: 'in', th: 'th', ko: 'kr', zh: 'cn', ja: 'jp' });
export const FLAG_BADGE = Object.freeze({ ar: 'عربي' });

/** A flag for language `l` ({ code, flag }); the emoji is the fallback if the image fails. */
export function flag(l, cls = '') {
  const badge = FLAG_BADGE[l.code];
  if (badge) return h(`span.flag.script${cls}`, { 'aria-hidden': 'true', lang: l.code, dir: 'rtl' }, badge);
  const file = FLAG_FILE[l.code];
  if (!file) return h(`span.flag.emoji${cls}`, { 'aria-hidden': 'true' }, l.flag ?? '');
  const img = h('img', { src: `app/flags/${file}.svg`, alt: '', draggable: 'false', decoding: 'async' });
  const box = h(`span.flag${cls}`, { 'aria-hidden': 'true' }, img);
  img.addEventListener('error', () => {
    box.classList.add('emoji');
    box.replaceChildren(l.flag ?? '');
  }, { once: true });
  return box;
}

// ---------- Tab icons ----------

/**
 * The five tab icons, drawn in layers so they read as small 3D objects: a soft
 * shadow below, the body in the current colour, a light highlight on top, and
 * one part (`.part`) that moves when the tab is tapped.
 */
const TAB_ICONS = {
  learn: { body: PATHS.learn, part: 'body' },
  review: { body: PATHS.review, part: 'body' },
  bolt: { body: PATHS.bolt, part: 'body' },
  explore: { body: 'M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm0 2.2a7.8 7.8 0 1 1 0 15.6 7.8 7.8 0 0 1 0-15.6Z', part: 'M15.5 8.5l-2 5-5 2 2-5 5-2Z' },
  me: { body: 'M12 14c-4.4 0-8 2.2-8 5v2h16v-2c0-2.8-3.6-5-8-5Z', part: 'M12 12a4.5 4.5 0 1 0 0-9 4.5 4.5 0 0 0 0 9Z' },
};
// Highlight: the top-left half of the icon, lit.
const LIT = 'M0 0h24L0 24Z';

export function tabIcon(name, size = 26) {
  const def = TAB_ICONS[name];
  if (!def) return icon(name, size);
  const ns = 'http://www.w3.org/2000/svg';
  const el = (tag, attrs) => {
    const e = document.createElementNS(ns, tag);
    for (const [k, v] of Object.entries(attrs)) e.setAttribute(k, v);
    return e;
  };
  const svg = el('svg', { viewBox: '0 0 24 24', width: size, height: size, fill: 'currentColor', 'aria-hidden': 'true', class: `tab-icon ti-${name}` });
  const shapes = [def.body, def.part === 'body' ? null : def.part].filter(Boolean);
  const clipId = `ti-${name}-${Math.random().toString(36).slice(2, 7)}`;
  const clip = el('clipPath', { id: clipId });
  shapes.forEach((d) => clip.append(el('path', { d })));
  const defs = el('defs', {});
  defs.append(clip);
  svg.append(defs);
  const shadow = el('g', { class: 'ti-shadow' });
  shapes.forEach((d) => shadow.append(el('path', { d })));
  // The lit layer rides with the body, so the light stays on it while it moves.
  const main = el('g', { class: def.part === 'body' ? 'ti-main part' : 'ti-main' });
  main.append(el('path', { d: def.body }));
  if (def.part !== 'body') {
    const part = el('g', { class: 'part' });
    part.append(el('path', { d: def.part }));
    main.append(part);
  }
  main.append(el('path', { d: LIT, class: 'ti-lit', 'clip-path': `url(#${clipId})` }));
  svg.append(shadow, main);
  return svg;
}

/** A short vibration, where the device has one and the learner keeps it on. */
export const buzz = (pattern, settings) => settings?.haptics !== false && navigator.vibrate?.(pattern);
