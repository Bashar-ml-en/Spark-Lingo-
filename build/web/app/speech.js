// Text-to-speech and (opt-in) speech recognition, using the browser's own engines.
// We only claim what the device can actually do: if no voice exists for a
// language we say so instead of reading it in the wrong accent.

const synth = typeof window !== 'undefined' ? window.speechSynthesis : null;

// Inside the Android app (Capacitor) the WebView has no speechSynthesis, so we
// use Android's own TextToSpeech engine through a native plugin.
const cap = typeof window !== 'undefined' ? window.Capacitor : null;
const native = cap?.isNativePlatform?.() ? cap.registerPlugin?.('TextToSpeech') ?? cap.Plugins?.TextToSpeech : null;

let voices = [];
const ready = new Promise((resolve) => {
  if (native) {
    native
      .getSupportedLanguages()
      .then(({ languages }) => (voices = (languages ?? []).map((lang) => ({ lang, name: 'Android', localService: true }))))
      .catch(() => (voices = []))
      .finally(() => resolve(voices));
    return;
  }
  if (!synth) return resolve([]);
  const load = () => {
    voices = synth.getVoices();
    if (voices.length) resolve(voices);
  };
  load();
  synth.addEventListener?.('voiceschanged', load);
  setTimeout(() => resolve(voices), 1500);
});

export const voicesReady = () => ready;

/** Best voice for a BCP-47 locale, or null. Prefers exact region, then language. */
export function voiceFor(locale) {
  if (!voices.length) return null;
  const want = locale.toLowerCase().replace('_', '-');
  const lang = want.split('-')[0];
  const alias = { fil: ['fil', 'tl'], tl: ['fil', 'tl'] }[lang] ?? [lang];
  const norm = (v) => v.lang.toLowerCase().replace('_', '-');
  const exact = voices.filter((v) => norm(v) === want);
  const same = voices.filter((v) => alias.includes(norm(v).split('-')[0]));
  // Prefer voices that run on the device: online voices (e.g. Chrome's "Google …")
  // send the sentence text to the browser vendor. Fall back to them only when no
  // local voice exists for the language.
  const local = (list) => list.filter((v) => v.localService);
  const best = (list) => list.find((v) => /natural|premium|enhanced|neural/i.test(v.name)) ?? list[0];
  const pick = (list) => (list.length ? best(local(list)) ?? best(list) : undefined);
  return pick(exact) ?? pick(same) ?? null;
}

export const canSpeak = (locale) => (!!synth || !!native) && !!voiceFor(locale);

export function speak(text, locale, { rate = 0.9, onend } = {}) {
  const voice = voiceFor(locale);
  if (!voice) return false;
  if (native) {
    native.stop().catch(() => {});
    native.speak({ text, lang: voice.lang, rate, queueStrategy: 0 }).then(() => onend?.(), () => {});
    return true;
  }
  if (!synth) return false;
  synth.cancel();
  const u = new SpeechSynthesisUtterance(text);
  u.voice = voice;
  u.lang = voice.lang;
  u.rate = rate;
  if (onend) u.onend = onend;
  synth.speak(u);
  return true;
}

export const stopSpeaking = () => (native ? native.stop().catch(() => {}) : synth?.cancel());

const Recognition = typeof window !== 'undefined' ? window.SpeechRecognition || window.webkitSpeechRecognition : null;
export const canListen = () => !!Recognition;

/** Listen once. Resolves with the recogniser's single best transcript, rejects on error.
 * Never merge alternatives: that would credit words the learner may not have said. */
export function listen(locale, { timeoutMs = 8000 } = {}) {
  return new Promise((resolve, reject) => {
    if (!Recognition) return reject(new Error('unsupported'));
    const r = new Recognition();
    r.lang = locale;
    r.interimResults = false;
    r.maxAlternatives = 1;
    let settled = false;
    const finish = (fn, v) => {
      if (settled) return;
      settled = true;
      clearTimeout(timer);
      try {
        r.stop();
      } catch {}
      fn(v);
    };
    const timer = setTimeout(() => finish(reject, new Error('timeout')), timeoutMs);
    r.onresult = (e) => finish(resolve, e.results[0][0].transcript);
    r.onerror = (e) => finish(reject, new Error(e.error || 'error'));
    r.onend = () => finish(reject, new Error('no-speech'));
    r.start();
  });
}

// Short UI sounds made with WebAudio so there are no audio files to load.
let ctx;
export function chime(kind) {
  try {
    ctx ??= new (window.AudioContext || window.webkitAudioContext)();
    const notes = { good: [660, 880], done: [523, 659, 784], combo: [784, 988, 1175], milestone: [523, 659, 784, 1047] }[kind] ?? [220, 180];
    notes.forEach((f, i) => {
      const o = ctx.createOscillator();
      const g = ctx.createGain();
      o.type = kind === 'bad' ? 'triangle' : 'sine';
      o.frequency.value = f;
      const t = ctx.currentTime + i * 0.09;
      g.gain.setValueAtTime(0.0001, t);
      g.gain.exponentialRampToValueAtTime(0.12, t + 0.02);
      g.gain.exponentialRampToValueAtTime(0.0001, t + 0.22);
      o.connect(g).connect(ctx.destination);
      o.start(t);
      o.stop(t + 0.25);
    });
  } catch {
    /* audio unavailable */
  }
}
