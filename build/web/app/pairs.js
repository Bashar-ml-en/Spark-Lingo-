// Language pairs: pure logic, no DOM, no storage.
//
// A course is a pair: the language a learner speaks (native) and the one they
// learn (target). No language is a default on either side.

/** Where a course's progress is kept. Saves made before pairs existed used the
 * target alone, so those two kinds of pair keep their old key. */
export function courseKey(native, target) {
  if (!native || !target) return null;
  return legacyNative(target) === native ? target : `${target}-${native}`;
}

/** The only language a target could be learned from before pairs existed. */
export const legacyNative = (target) => (target === 'en' ? 'ms' : 'en');

export function parseKey(key) {
  const [target, native] = key.split('-');
  return { target, native: native ?? legacyNative(target) };
}

export const isPair = (native, target, codes) => native !== target && codes.includes(native) && codes.includes(target);

/** Sentence lessons for a pair ({ units, lessons, cards }), or null when it has words only. */
export const sentenceCourse = (catalog, native, target) => catalog.courses[`${native}-${target}`] ?? null;

export const courseUrl = (native, target) => (legacyNative(target) === native ? `content/${target}.json` : `content/pairs/${native}-${target}.json`);

/** A course with the facts every screen needs, whatever the file contains. */
export function makeCourse(catalog, native, target, file) {
  const meta = catalog.languages.find((l) => l.code === target);
  const from = catalog.languages.find((l) => l.code === native);
  return { ...meta, source: file?.source, key: courseKey(native, target), native, meaning: { locale: from.locale, dir: from.dir }, units: file?.units ?? [] };
}

/** Letter notes carry word meanings in one language; hide them from everyone else. */
export function lettersFor(letters, native) {
  if (!letters || native === legacyNative(letters.code)) return letters;
  return {
    ...letters,
    words: letters.words.map((w) => ({ ...w, g: '' })),
    groups: letters.groups.map((g) => ({ ...g, items: g.items.map((i) => (i.ex ? { ...i, ex: { ...i.ex, g: '' } } : i)) })),
  };
}
