// FSRS-4.5 memory model (Free Spaced Repetition Scheduler).
// Reference: https://github.com/open-spaced-repetition/fsrs4anki/wiki/The-Algorithm
// Pure functions, no DOM. Times are epoch milliseconds.

export const Rating = Object.freeze({ Again: 1, Hard: 2, Good: 3, Easy: 4 });

export const DEFAULT_W = Object.freeze([
  0.4872, 1.4003, 3.7145, 13.8206, 5.1618, 1.2298, 0.8975, 0.031, 1.6474,
  0.1367, 1.0461, 2.1072, 0.0793, 0.3246, 1.587, 0.2272, 2.8755,
]);

const DECAY = -0.5;
const FACTOR = 19 / 81; // makes R(S, S) = 0.9
const DAY = 86_400_000;
const MIN = 60_000;
const MAX_INTERVAL_DAYS = 36500;

// Bounded stability multipliers for a second review on the same day.
const SAME_DAY_GROWTH = { 1: 0.5, 2: 1, 3: 1.1, 4: 1.3 };

const clamp =(x, lo, hi) => Math.min(hi, Math.max(lo, x));

/** Probability of recall after `elapsedDays` for a memory of stability `s` days. */
export function retrievability(elapsedDays, s) {
  return Math.pow(1 + (FACTOR * Math.max(0, elapsedDays)) / s, DECAY);
}

/** Interval (days) at which recall probability drops to `retention`. */
export function intervalFor(s, retention = 0.9) {
  const days = (s / FACTOR) * (Math.pow(retention, 1 / DECAY) - 1);
  return clamp(Math.round(days), 1, MAX_INTERVAL_DAYS);
}

const initStability = (g, w) => Math.max(0.1, w[g - 1]);
const initDifficulty = (g, w) => clamp(w[4] - (g - 3) * w[5], 1, 10);

function nextDifficulty(d, g, w) {
  const next = d - w[6] * (g - 3);
  return clamp(w[7] * initDifficulty(Rating.Easy, w) + (1 - w[7]) * next, 1, 10);
}

function recallStability(d, s, r, g, w) {
  const hard = g === Rating.Hard ? w[15] : 1;
  const easy = g === Rating.Easy ? w[16] : 1;
  return s * (1 + Math.exp(w[8]) * (11 - d) * Math.pow(s, -w[9]) * (Math.exp(w[10] * (1 - r)) - 1) * hard * easy);
}

function forgetStability(d, s, r, w) {
  const next = w[11] * Math.pow(d, -w[12]) * (Math.pow(s + 1, w[13]) - 1) * Math.exp(w[14] * (1 - r));
  return Math.min(next, s);
}

/** A card the learner has never seen. */
export const newCard = () => ({ state: 'new', s: 0, d: 0, reps: 0, lapses: 0, due: 0, last: 0 });

/**
 * Schedule a review. Returns a new card object; the input is not mutated.
 * Reviews on the same day as the last one only nudge stability (short-term memory),
 * so cramming a card three times in one sitting cannot earn a 2-week interval.
 */
export function schedule(card, rating, now = Date.now(), { w = DEFAULT_W, retention = 0.9 } = {}) {
  if (![1, 2, 3, 4].includes(rating)) throw new RangeError(`rating must be 1-4, got ${rating}`);
  const c = { ...card };
  if (c.state === 'new' || !c.last) {
    c.s = initStability(rating, w);
    c.d = initDifficulty(rating, w);
  } else {
    const elapsed = (now - c.last) / DAY;
    const r = retrievability(elapsed, c.s);
    c.d = nextDifficulty(c.d, rating, w);
    if (elapsed < 1) {
      // Same-day review: short-term stability update (FSRS-5 style), never a big jump.
      c.s = Math.max(0.1, c.s * SAME_DAY_GROWTH[rating]);
    } else if (rating === Rating.Again) {
      c.s = Math.max(0.1, forgetStability(c.d, c.s, r, w));
    } else {
      c.s = recallStability(c.d, c.s, r, rating, w);
    }
  }
  c.reps += 1;
  if (rating === Rating.Again) {
    if (c.state === 'review') c.lapses += 1;
    c.state = c.state === 'new' || c.state === 'learning' ? 'learning' : 'relearning';
    c.due = now + 10 * MIN;
  } else {
    c.state = 'review';
    c.due = now + intervalFor(c.s, retention) * DAY;
  }
  c.last = now;
  return c;
}

/** Bucket for stats: new, learning (< 1 day stable), young (< 21 days), mature. */
export function maturity(card) {
  if (!card || card.state === 'new') return 'new';
  if (card.state !== 'review') return 'learning';
  return card.s >= 21 ? 'mature' : 'young';
}

export const isDue = (card, now = Date.now()) => card && card.state !== 'new' && card.due <= now;
