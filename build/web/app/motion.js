// Native motion helpers (Web Animations API, no dependencies).
// Rules (Emil Kowalski / taste): ease-out under 300 ms for UI, animate only
// transform and opacity, never from scale(0), no animation for keyboard-driven
// changes, and under reduced motion movement becomes a plain fade.

export const EASE_OUT = 'cubic-bezier(0.23, 1, 0.32, 1)';
export const EASE_IN_OUT = 'cubic-bezier(0.77, 0, 0.175, 1)';
// `moment` is the one deliberate long animation (the script writing itself,
// once per course change). Everything else stays at or under 300 ms.
export const DUR = Object.freeze({ press: 100, ui: 180, panel: 240, page: 280, moment: 750 });

const mq = typeof matchMedia === 'function' ? matchMedia('(prefers-reduced-motion: reduce)') : null;
export const prefersReducedMotion = () => !!mq?.matches;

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
