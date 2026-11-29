// Native motion helpers (Web Animations API, no dependencies).
// Rules (Emil Kowalski / taste): ease-out under 300 ms for UI, animate only
// transform and opacity, never from scale(0), no animation for keyboard-driven
// changes, and under reduced motion movement becomes a plain fade.

export const EASE_OUT = 'cubic-bezier(0.23, 1, 0.32, 1)';
export const EASE_IN_OUT = 'cubic-bezier(0.645, 0.045, 0.355, 1)';
export const DUR = Object.freeze({ press: 100, ui: 180, panel: 240, page: 320 });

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

/** Count a number up in an element (tabular figures keep the width steady). */
export function countUp(el, to, { from = 0, duration = 700, format = (n) => String(n) } = {}) {
  if (prefersReducedMotion() || typeof requestAnimationFrame !== 'function') {
    el.textContent = format(to);
    return;
  }
  const start = performance.now();
  const step = (now) => {
    const t = Math.min(1, (now - start) / duration);
    const eased = 1 - (1 - t) ** 4; // ease-out quart
    el.textContent = format(Math.round(from + (to - from) * eased));
    if (t < 1) requestAnimationFrame(step);
  };
  requestAnimationFrame(step);
}
