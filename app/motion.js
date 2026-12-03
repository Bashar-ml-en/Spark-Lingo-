// Native motion helpers (Web Animations API, no dependencies).
// Rules (Emil Kowalski / taste): ease-out under 300 ms for UI, animate only
// transform and opacity, never from scale(0), no animation for keyboard-driven
// changes, and under reduced motion movement becomes a plain fade.

export const EASE_OUT = 'cubic-bezier(0.23, 1, 0.32, 1)';
export const EASE_IN_OUT = 'cubic-bezier(0.77, 0, 0.175, 1)';
// `moment` is the one deliberate long animation (the script writing itself,
// once per course change). Everything else stays at or under 300 ms.
// `celebrate` is the expressive tier: only the climber and celebrations use it,
// through the helpers at the end of this file, and every celebration can be skipped.
export const DUR = Object.freeze({ press: 100, ui: 180, panel: 240, page: 280, moment: 750, celebrate: 900 });

const mq = typeof matchMedia === 'function' ? matchMedia('(prefers-reduced-motion: reduce)') : null;
/** The phone's own setting, or the app's "Reduce motion" switch (data-motion="calm"). */
export const prefersReducedMotion = () => !!mq?.matches || (typeof document !== 'undefined' && document.documentElement?.dataset?.motion === 'calm');

const MOVEMENT = /^(transform|translate|scale|rotate)$/;

/**
 * Keyframes to use under reduced motion: drop every movement property and keep
 * opacity so state changes are still visible. Returns null when nothing is left.
 */
export function reduceKeyframes(keyframes) {
  const out = keyframes.map((k) => Object.fromEntries(Object.entries(k).filter(([p]) => !MOVEMENT.test(p))));
  return out.some((k) => 'opacity' in k) ? out : null;
}

/** Animate an element. Resolves when finished (or immediately when skipped). */
export function animate(el, keyframes, { duration = DUR.ui, easing = EASE_OUT, delay = 0, fill = 'none', pseudoElement } = {}) {
  if (!el?.animate) return Promise.resolve();
  const frames = prefersReducedMotion() ? reduceKeyframes(keyframes) : keyframes;
  if (!frames) return Promise.resolve();
  const anim = el.animate(frames, pseudoElement ? { duration, easing, delay, fill, pseudoElement } : { duration, easing, delay, fill });
  // Never let UI flow wait on an animation that stalls (throttled tab, detached node).
  const safety = new Promise((resolve) => setTimeout(resolve, duration + delay + 150));
  return Promise.race([anim.finished.catch(() => {}), safety]);
}

/** Inverse transform that makes an element appear at `first` after it moved to `last`. */
export function flipDelta(first, last) {
  return { dx: first.left - last.left, dy: first.top - last.top };
}

/**
 * FLIP: record positions, run `mutate` (which moves elements in the DOM), then
 * animate each element from its old position to the new one.
 */
export function flip(elements, mutate, { duration = 220 } = {}) {
  const firsts = new Map(elements.map((el) => [el, el.getBoundingClientRect()]));
  mutate();
  if (prefersReducedMotion()) return Promise.resolve();
  return Promise.all(
    elements.map((el) => {
      if (!el.isConnected) return null;
      const { dx, dy } = flipDelta(firsts.get(el), el.getBoundingClientRect());
      if (!dx && !dy) return null;
      return animate(el, [{ transform: `translate(${dx}px, ${dy}px)` }, { transform: 'translate(0, 0)' }], { duration });
    }),
  );
}

/**
 * Replace a container's content with a short out/in transition. Instant on the
 * first render and when the change was triggered from the keyboard.
 */
export async function swap(container, build, { instant = false } = {}) {
  const hasContent = container.childElementCount > 0;
  if (hasContent && !instant) {
    await animate(container, [{ opacity: 1, transform: 'translateY(0)' }, { opacity: 0, transform: 'translateY(-6px)' }], { duration: 120 });
  }
  container.replaceChildren(...[build()].flat().filter(Boolean));
  if (hasContent && !instant) {
    await animate(container, [{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'translateY(0)' }], { duration: 200 });
  }
}

/**
 * The course name writes itself in its own script: the glyph outlines trace in
 * (SVG stroke dashes), then the soft fill settles and the outline fades. Runs
 * once per course change. Under reduced motion it is a plain fade.
 * Expects an <svg> holding a `.ink-fill` and an `.ink-stroke` <text>.
 */
export async function writeScript(svg, { duration = DUR.moment } = {}) {
  const fill = svg.querySelector('.ink-fill');
  const stroke = svg.querySelector('.ink-stroke');
  if (!fill || !stroke) return;
  try {
    if (prefersReducedMotion() || !stroke.animate) {
      await animate(fill, [{ opacity: 0 }, { opacity: 0.12 }], { duration: DUR.panel });
      return;
    }
    // Longer than any single glyph contour at hero size, so every contour
    // starts hidden and draws from its own start point.
    const L = 1600;
    stroke.style.strokeDasharray = `${L} ${L}`;
    const trace = stroke.animate([
      { strokeDashoffset: L, opacity: 0.7 },
      { strokeDashoffset: 0, opacity: 0.7, offset: 0.8 },
      { strokeDashoffset: 0, opacity: 0 },
    ], { duration, easing: EASE_IN_OUT, fill: 'both' });
    const settle = fill.animate([{ opacity: 0 }, { opacity: 0.12 }], { duration: DUR.page, delay: duration * 0.6, easing: EASE_OUT, fill: 'both' });
    const safety = new Promise((resolve) => setTimeout(resolve, duration + 200));
    await Promise.race([Promise.all([trace.finished, settle.finished]).catch(() => {}), safety]);
    trace.cancel();
    settle.cancel();
  } finally {
    svg.classList.remove('writing');
  }
}

/**
 * Names fade in (opacity only) the first time they scroll into view, with a
 * short stagger. Elements are only hidden when IntersectionObserver exists.
 */
export function revealOnView(elements, { stagger = 30, max = 8 } = {}) {
  if (typeof IntersectionObserver !== 'function' || !elements.length) return;
  for (const el of elements) el.style.opacity = '0';
  const io = new IntersectionObserver((entries) => {
    let i = 0;
    for (const e of entries) {
      if (!e.isIntersecting) continue;
      io.unobserve(e.target);
      const el = e.target;
      animate(el, [{ opacity: 0 }, { opacity: 1 }], { duration: DUR.ui, delay: Math.min(i++, max) * stagger, fill: 'backwards' })
        .then(() => (el.style.opacity = ''));
    }
  });
  elements.forEach((el) => io.observe(el));
}

/** The picked card fills with the new course's accent, start to end. */
export function sweep(el, color) {
  const layer = document.createElement('span');
  layer.className = 'sweep';
  layer.style.background = color;
  el.append(layer);
  return animate(layer, [
    { clipPath: 'inset(0 100% 0 0)', opacity: 0.6 },
    { clipPath: 'inset(0 0 0 0)', opacity: 1 },
  ], { duration: DUR.ui, fill: 'forwards' });
}

// ---------- Expressive tier ----------

/**
 * Spring "pop" as keyframes (overshoot, settle), so it needs no spring
 * library and runs on every WebView. Used on tab and button presses.
 */
export const POP = [
  { transform: 'scale(0.92)' },
  { transform: 'scale(1.06)', offset: 0.55 },
  { transform: 'scale(0.99)', offset: 0.8 },
  { transform: 'scale(1)' },
];
export function pop(el, { duration = DUR.page } = {}) {
  return animate(el, POP, { duration, easing: EASE_OUT });
}

/** Strips a waving flag is cut into. More strips look smoother but cost more layers. */
export const WAVE_STRIPS = 12;

/**
 * Keyframes for strip `i` of `n`: each strip rises and catches the light a
 * little later than the one before, so one ripple runs across the cloth. Only
 * transform and filter change, so strips never open gaps between them.
 */
export function waveFrames(i, n = WAVE_STRIPS) {
  const lag = i / n;
  const at = (a) => ({ transform: `translateY(${(-2.4 * a).toFixed(2)}px) scaleY(${(1 + 0.04 * Math.abs(a)).toFixed(3)})`, filter: `brightness(${(1 + 0.22 * a).toFixed(3)})` });
  return [
    { ...at(0), offset: 0 },
    { ...at(1), offset: Math.min(0.12 + lag * 0.5, 0.58) },
    { ...at(-0.7), offset: Math.min(0.36 + lag * 0.5, 0.84) },
    { ...at(0), offset: 1 },
  ];
}

/**
 * Wave a flag once (when its language is chosen). `el` is a `.flag` holding an
 * <img>; the strips are temporary copies of that image. Under reduced motion it
 * only brightens for a moment.
 */
export async function wave(el) {
  const img = el?.querySelector?.('img');
  if (!img) return;
  // A new <img> may still be decoding: wait briefly, never block on it.
  if (!img.complete || !img.naturalWidth) {
    await Promise.race([img.decode?.().catch(() => {}), new Promise((r) => setTimeout(r, 250))]);
    if (!img.isConnected || !img.naturalWidth) return;
  }
  if (prefersReducedMotion()) {
    await animate(el, [{ opacity: 0.6 }, { opacity: 1 }], { duration: DUR.ui });
    return;
  }
  const strips = document.createElement('span');
  strips.className = 'flag-strips';
  for (let i = 0; i < WAVE_STRIPS; i++) {
    const s = document.createElement('span');
    s.style.backgroundImage = `url("${img.getAttribute('src')}")`;
    s.style.backgroundPosition = `${(i / (WAVE_STRIPS - 1)) * 100}% 0`;
    strips.append(s);
  }
  el.classList.add('waving');
  el.append(strips);
  try {
    await Promise.all([
      // The flag lifts toward you while the ripple runs, then settles.
      animate(el, [{ transform: 'scale(1)' }, { transform: 'scale(1.3) translateY(-1px)', offset: 0.3 }, { transform: 'scale(1)' }], { duration: DUR.celebrate, easing: EASE_IN_OUT }),
      ...[...strips.children].map((s, i) => animate(s, waveFrames(i), { duration: DUR.celebrate, easing: EASE_IN_OUT })),
    ]);
  } finally {
    strips.remove();
    el.classList.remove('waving');
  }
}

/** What the moving part of each tab icon does on a tap. */
export const TAB_MOTION = Object.freeze({
  learn: [{ transform: 'rotate(0)' }, { transform: 'rotate(-14deg)', offset: 0.45 }, { transform: 'rotate(5deg)', offset: 0.75 }, { transform: 'rotate(0)' }],
  review: [{ transform: 'rotate(0)' }, { transform: 'rotate(-360deg)' }],
  bolt: [{ opacity: 1, transform: 'scale(1)' }, { opacity: 0.35, transform: 'scale(1.12)', offset: 0.3 }, { opacity: 1, offset: 0.55 }, { opacity: 0.6, offset: 0.75 }, { opacity: 1, transform: 'scale(1)' }],
  explore: [{ transform: 'rotate(0)' }, { transform: 'rotate(400deg)', offset: 0.7 }, { transform: 'rotate(360deg)' }],
  me: [{ transform: 'translateY(0)' }, { transform: 'translateY(-2.5px)', offset: 0.35 }, { transform: 'translateY(1px)', offset: 0.7 }, { transform: 'translateY(0)' }],
});

/** A tapped tab: the icon pops like a spring and its one part moves. */
export function tabTap(svg) {
  if (!svg) return Promise.resolve();
  const name = [...svg.classList].find((c) => c.startsWith('ti-'))?.slice(3);
  const part = svg.querySelector('.part');
  return Promise.all([pop(svg), part && TAB_MOTION[name] ? animate(part, TAB_MOTION[name], { duration: DUR.page }) : null]);
}

/** Pieces in a celebration burst. */
export const BURST_PIECES = 14;

/**
 * Lesson-end celebration: pieces in the course colour burst from `el` and fall
 * away. It never blocks: Continue works at once, and the pieces ignore taps.
 * `big` (a new streak day) adds more pieces. Nothing moves under reduced motion.
 */
export function celebrate(el, color, { big = false } = {}) {
  if (!el || prefersReducedMotion()) return Promise.resolve();
  const layer = document.createElement('span');
  layer.className = 'burst-layer';
  layer.setAttribute('aria-hidden', 'true');
  el.append(layer);
  const n = big ? BURST_PIECES * 2 : BURST_PIECES;
  const runs = [];
  for (let i = 0; i < n; i++) {
    const p = document.createElement('i');
    p.style.background = i % 3 === 2 ? 'var(--ink)' : color;
    layer.append(p);
    const a = (i / n) * Math.PI * 2 + (i % 2 ? 0.2 : -0.1);
    const r = (big ? 120 : 90) + (i % 4) * 18;
    const x = Math.cos(a) * r;
    const y = Math.sin(a) * r * 0.7;
    runs.push(animate(p, [
      { transform: 'translate(0, 0) rotate(0) scale(0.4)', opacity: 1 },
      { transform: `translate(${x.toFixed(1)}px, ${y.toFixed(1)}px) rotate(${i * 47}deg) scale(1)`, opacity: 1, offset: 0.45 },
      { transform: `translate(${(x * 1.1).toFixed(1)}px, ${(y + 60).toFixed(1)}px) rotate(${i * 90}deg) scale(0.8)`, opacity: 0 },
    ], { duration: DUR.celebrate, easing: EASE_OUT, delay: (i % 5) * 18 }));
  }
  return Promise.all(runs).finally(() => layer.remove());
}

/** The climber jumps for joy (lesson end). */
export function jump(el) {
  return animate(el, [
    { transform: 'translateY(0) scale(1, 1)' },
    { transform: 'translateY(2px) scale(1.12, 0.86)', offset: 0.15 },
    { transform: 'translateY(-26px) scale(0.92, 1.1)', offset: 0.45 },
    { transform: 'translateY(0) scale(1.08, 0.92)', offset: 0.75 },
    { transform: 'translateY(0) scale(1, 1)' },
  ], { duration: DUR.celebrate, easing: EASE_IN_OUT });
}
