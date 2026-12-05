// Scoring rules of the exercise screens, kept apart from the DOM so the
// Flutter port can be checked against the very code the web app runs.
// Pure logic: no DOM, no storage.

import { shuffle } from './session.js';
import { gradeTyped, normalize } from './text.js';

/** How a round of several sentences counts: all right, at least half, or less. */
export const roundResult = (ok, n) => (ok === n ? 'correct' : ok * 2 >= n ? 'almost' : 'wrong');

/** A typed answer's grade as a session result. */
export const typedResult = (g) => (g === 'exact' ? 'correct' : g === 'wrong' ? 'wrong' : 'almost');

/** Character tiles put in order: right when they spell the sentence. */
export const spellCorrect = (mine, answer, code) => normalize(mine, code) === normalize(answer.join(''), code);

/** Order by ear: how many were put in the place they were heard. */
export const orderScore = (picked, heard) => picked.filter((c, i) => c === heard[i]).length;

/** True or false: another sentence whose meaning and text both differ, or null. */
export function otherSentence(pool, card, native, code, rand = Math.random) {
  return shuffle(pool.filter((c) => normalize(c.g, native) !== normalize(card.g, native) && normalize(c.t, code) !== normalize(card.t, code)), rand)[0] ?? null;
}

/** Finish it: accept only the rest, or the whole sentence. */
export function finishItGrade(value, rest, whole, code) {
  const g = gradeTyped(value, rest, code);
  return g !== 'wrong' ? g : gradeTyped(value, whole, code);
}

/** Fix it: leaving the wrong sentence unchanged can never pass as a typo. */
export const fixItGrade = (value, shown, whole, code) => (normalize(value, code) === normalize(shown, code) ? 'wrong' : gradeTyped(value, whole, code));
