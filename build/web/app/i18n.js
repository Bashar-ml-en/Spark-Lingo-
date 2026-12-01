// The app's own text in the learner's language.
//
// The English text is the key, so missing text always falls back to English.
//   tr('Text {name}', { name })        a sentence
//   trn(n, 'one {n} thing', '{n} things')  counted text (Intl.PluralRules)
//   trx('Text {name}', { name: node }) a sentence around elements
//   N('Text')                          marks text that is translated later
// Course sentences, words, letters and the Explore guides are never put
// through here. Translations live in content/ui/<code>.json.

const ui = { code: 'en', dir: 'ltr', strings: {} };
let plural = new Intl.PluralRules('en');

export const N = (s) => s;
export const uiLang = () => ui.code;
export const isRtl = () => ui.dir === 'rtl';

/** Use a dictionary ({ code, dir, strings }), or English when there is none. */
export function setUi(dict) {
  Object.assign(ui, { code: 'en', dir: 'ltr', strings: {} }, dict ?? {});
  plural = new Intl.PluralRules(ui.code);
}

// Names and numbers inside a right-to-left sentence keep their own direction.
const isolate = (v) => (ui.dir === 'rtl' ? `⁨${v}⁩` : String(v));
const fill = (text, vars) => text.replace(/\{(\w+)\}/g, (m, k) => (k in vars ? isolate(vars[k]) : m));

export function tr(text, vars = {}) {
  const s = ui.strings[text];
  return fill(typeof s === 'string' ? s : text, vars);
}

export function trn(n, one, other, vars = {}) {
  const s = ui.strings[other];
  const form = plural.select(n);
  return fill(s && typeof s === 'object' ? s[form] ?? s.other : n === 1 ? one : other, { n, ...vars });
}

/** Text with elements in it: an array of strings and nodes. */
export function trx(text, nodes) {
  const s = ui.strings[text] ?? text;
  return s.split(/(\{\w+\})/).map((p) => (/^\{\w+\}$/.test(p) && p.slice(1, -1) in nodes ? nodes[p.slice(1, -1)] : p));
}

const COMMA = { ar: '، ', ja: '、', zh: '、' };
export const comma = () => COMMA[ui.code] ?? ', ';

/** A language's name in the app's language, from the browser's own data. */
export function langName(meta) {
  if (ui.code === 'en') return meta.name;
  try {
    const name = new Intl.DisplayNames([ui.code], { type: 'language', fallback: 'none' }).of(meta.code === 'tl' ? 'fil' : meta.code);
    if (name) return name[0].toLocaleUpperCase(ui.code) + name.slice(1);
  } catch { /* old device: fall through */ }
  return meta.nativeName;
}

/** The app's language before anyone has chosen: the device's, if we have it. */
export function deviceLang(codes, wanted = globalThis.navigator?.languages ?? []) {
  for (const l of wanted) {
    const c = l.toLowerCase().split('-')[0];
    const code = c === 'fil' ? 'tl' : c;
    if (codes.includes(code)) return code;
  }
  return 'en';
}
