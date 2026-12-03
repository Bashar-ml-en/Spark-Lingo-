// Script-first theme: one culturally grounded accent per course, and the
// language's own name in its own script for the Learn hero.
// Every accent must reach WCAG AA (4.5:1) on the light surface; the dark-theme
// variant is derived by lightening until it reaches 4.5:1 on the dark surface.
// tests/design.test.mjs enforces both.

// The Airmail letter paper: the lightest surface in each theme (app/styles.css).
export const SURFACE_LIGHT = '#FBF8F1';
export const SURFACE_DARK = '#1F222B';

export const ACCENTS = {
  es: '#B54708', // Spanish: amber-red of the flag
  fr: '#2F55C4', // French: bleu
  de: '#8A5A00', // German: deep gold
  it: '#0E7490', // Italian: Mediterranean teal-blue
  pt: '#9A5B00', // Portuguese: Brazilian ochre
  ar: '#0F766E', // Arabic: deep teal
  ja: '#C2410C', // Japanese: vermilion (shu-iro)
  zh: '#A3122F', // Mandarin: lacquer crimson
  ko: '#1D4ED8', // Korean: cobalt (cheong)
  ru: '#3F4FA0', // Russian: Gzhel blue
  hi: '#AC4F08', // Hindi: saffron (deep enough for the Airmail paper)
  th: '#8A6100', // Thai: temple gold
  ms: '#1F5FA8', // Malay: Jalur Gemilang blue
  tl: '#2549B8', // Tagalog: Philippine blue
  en: '#334155', // English: slate
};

/** The language's name as written in its own script (hero typography). */
export const SCRIPT_NAME = {
  es: 'Español', fr: 'Français', de: 'Deutsch', it: 'Italiano', pt: 'Português',
  ar: 'العربية', ja: '日本語', zh: '中文', ko: '한국어', ru: 'Русский',
  hi: 'हिन्दी', th: 'ไทย', ms: 'Melayu', tl: 'Tagalog', en: 'English',
};

const hexToRgb = (hex) => {
  const n = parseInt(hex.replace('#', ''), 16);
  return [(n >> 16) & 255, (n >> 8) & 255, n & 255];
};
const rgbToHex = (rgb) => '#' + rgb.map((v) => Math.round(v).toString(16).padStart(2, '0')).join('').toUpperCase();

function luminance(hex) {
  const [r, g, b] = hexToRgb(hex).map((v) => {
    const c = v / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  });
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

export function contrast(a, b) {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (hi + 0.05) / (lo + 0.05);
}

/** Mix toward white until the colour reaches `target` contrast on `surface`. */
export function lightenFor(hex, surface = SURFACE_DARK, target = 4.5) {
  const base = hexToRgb(hex);
  for (let t = 0; t <= 1; t += 0.02) {
    const mixed = rgbToHex(base.map((v) => v + (255 - v) * t));
    if (contrast(mixed, surface) >= target) return mixed;
  }
  return '#FFFFFF';
}

export function accentFor(code, dark = false) {
  const base = ACCENTS[code] ?? ACCENTS.en;
  return dark ? lightenFor(base) : base;
}

/** Soft tint of the accent for backgrounds (alpha over the surface). */
export const tint = (hex, alpha) => {
  const [r, g, b] = hexToRgb(hex);
  return `rgba(${r}, ${g}, ${b}, ${alpha})`;
};
