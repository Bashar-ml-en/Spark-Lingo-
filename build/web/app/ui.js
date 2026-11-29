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
};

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
export function modal(build, { label = 'Dialog', className = '' } = {}) {
  return new Promise((resolve) => {
    const dlg = h('dialog.sheet', { 'aria-label': label, class: className });
    let release = () => {};
    const close = (v) => {
      release();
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
  });
}

export function confirmDialog(title, body, okLabel = 'OK', danger = false) {
  return modal(
    (close) =>
      h('div.sheet-body', {},
        h('h2.sheet-title', { text: title }),
        h('p.muted', { text: body }),
        h('div.row.end', {},
          h('button.btn.ghost', { onclick: () => close(false) }, 'Cancel'),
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
