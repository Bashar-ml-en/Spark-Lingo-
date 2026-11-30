// Sparky: an AI conversation partner (the AI runs on the server, via the sparky-ai
// Supabase function). Honest by construction: it says it is an AI, asks for
// consent before any chat or audio is sent, shows the real daily allowance,
// and labels pronunciation scores as Azure Speech estimates.

import { h, icon, toast, modal, announce, confirmDialog } from './ui.js';
import { animate, prefersReducedMotion, DUR, EASE_IN_OUT } from './motion.js';
import { SPARKY, sparkyConfigured } from './config.js';
import { createAuth, isOAuthReturn } from './auth.js';
import { createSparkyApi, explainError, knownSentences, toServerMessages, REPORT_REASONS, reportContent } from './sparky-api.js';
import { canRecord, startRecording } from './recorder.js';

export const AI_DISCLOSURE = 'Sparky is an AI, not a person. It can make mistakes; its corrections are suggestions.';
// Who writes the replies. Set at build time; must match the legal pages and the server.
const AI_COMPANY = { anthropic: 'Anthropic (Claude)', groq: 'Groq (an open AI model)' };
const VOICE_CONSENT_TEXT = 'Your recordings are sent to our server, then to a speech-to-text provider to transcribe them, or to Microsoft Azure Speech to assess pronunciation. We do not store the audio.';
export const PRONUNCIATION_LABEL = 'Estimated by Azure Speech, not an exam score.';

const SCENARIOS = [
  { id: 'free', label: 'Free chat' },
  { id: 'cafe', label: 'At a café' },
  { id: 'directions', label: 'Asking directions' },
  { id: 'meeting', label: 'Meeting someone' },
];
const DIALECTS = { ar: [['', 'Modern Standard'], ['levantine', 'Levantine'], ['egyptian', 'Egyptian']] };

let auth = null;
let api = null;
const threads = new Map(); // course code -> [{role, text, data}]
const drafts = new Map(); // course code -> message kept while signing in again
let threadsOwner = null; // account the two maps belong to
const prefs = { scenario: 'free', register: 'casual', dialect: '' };

function services() {
  if (!sparkyConfigured()) return null;
  auth ??= createAuth({ url: SPARKY.url, anonKey: SPARKY.anonKey });
  api ??= createSparkyApi({ url: SPARKY.url, anonKey: SPARKY.anonKey, getToken: () => auth.accessToken() });
  return { auth, api };
}

// Google refuses to sign in inside an app's web view, so Android cannot use it yet.
const isNative = () => !!globalThis.Capacitor?.isNativePlatform?.();
const signInMethods = () => (SPARKY.signIn ?? ['email']).filter((m) => m !== 'google' || !isNative());

/**
 * On start: finish a Google sign-in, if this page load is one. The one-time code
 * is removed from the address before anything else. Resolves to true when handled.
 */
export async function finishSignIn() {
  if (!isOAuthReturn(location.search) || isNative()) return false;
  const { search } = location;
  history.replaceState(null, '', `${location.pathname}#/sparky`);
  const svc = services();
  if (!svc) return false;
  const result = await svc.auth.finishOAuth(search);
  if (result !== 'ok') toast(result === 'cancelled' ? 'Google sign-in was cancelled.' : "Google sign-in didn't work. Please try again.");
  return true;
}

/** The server no longer accepts this sign-in: say so and show the sign-in form. */
async function signInAgain(auth, rerender) {
  await auth.signOut();
  toast(explainError({ code: 'unauthorized' }));
  rerender();
}

/**
 * The saved conversation, loaded once per course and account, so it is here
 * after a reload or on another device. Resolves to 'ok', 'failed' or 'signed_out'.
 */
async function loadThread({ api, auth }, course) {
  const owner = auth.session?.user_id ?? null;
  if (owner !== threadsOwner) {
    threads.clear();
    drafts.clear();
    threadsOwner = owner;
  }
  if (threads.get(course.code)?.length) return 'ok';
  try {
    const saved = await api.history(course.locale);
    if (threadsOwner === owner && !threads.get(course.code)?.length) threads.set(course.code, saved);
    return 'ok';
  } catch (err) {
    return err.code === 'unauthorized' ? 'signed_out' : 'failed';
  }
}

const vibrate = (ms, settings) => settings.haptics !== false && navigator.vibrate?.(ms);

// ---------- Sparky character ----------
/** The animated spark mark. States: idle, listening (live level), thinking, speaking. */
export function sparkyAvatar(size = 56) {
  const ns = 'http://www.w3.org/2000/svg';
  const wrap = h('div.sparky-avatar', { 'data-state': 'idle', style: { width: `${size}px`, height: `${size}px` }, 'aria-hidden': 'true' });
  const ring = h('div.sparky-ring');
  const svg = document.createElementNS(ns, 'svg');
  svg.setAttribute('viewBox', '0 0 24 24');
  svg.setAttribute('class', 'sparky-mark');
  const path = document.createElementNS(ns, 'path');
  path.setAttribute('d', 'M13 2 4 14h6l-1 8 9-12h-6l1-8Z');
  svg.append(path);
  const dots = h('div.sparky-dots', {}, h('i'), h('i'), h('i'));
  wrap.append(ring, svg, dots);
  let raf = 0;
  wrap.setState = (state, levelFn) => {
    wrap.dataset.state = state;
    cancelAnimationFrame(raf);
    ring.style.transform = '';
    if (state === 'listening' && levelFn && !prefersReducedMotion()) {
      const tick = () => {
        ring.style.transform = `scale(${1 + levelFn() * 0.35})`;
        raf = requestAnimationFrame(tick);
      };
      raf = requestAnimationFrame(tick);
    }
  };
  // Breathing only while visible on screen.
  if ('IntersectionObserver' in window) {
    new IntersectionObserver(([e]) => wrap.classList.toggle('offscreen', !e.isIntersecting)).observe(wrap);
  }
  return wrap;
}

// ---------- Entry ----------
/**
 * ctx: { store, course, index, progress, speakDevice(text), onSaveCard({t, g}) , targetText(text) }
 * Returns the view element; re-renders itself as the state changes.
 */
export function sparkyView(ctx) {
  const root = h('div.stack.sparky-view');
  const render = () => {
    const svc = services();
    if (!svc) return root.replaceChildren(unavailable());
    if (!svc.auth.signedIn()) return root.replaceChildren(signIn(svc, render));
    root.replaceChildren(h('div.skeleton'));
    ensureConsent(svc, render).then(async (r) => {
      if (r.signedOut) return signInAgain(svc.auth, render);
      if (!r.ok) return root.replaceChildren(r.view);
      const loaded = await loadThread(svc, ctx.course);
      if (loaded === 'signed_out') return signInAgain(svc.auth, render);
      root.replaceChildren(conversation(svc, ctx, render, { historyFailed: loaded === 'failed' }));
    });
  };
  render();
  return root;
}

function intro(extra) {
  return h('section.hero.stack', {},
    h('div.stack', {}, sparkyAvatar(64), h('div.stack-sm', {}, h('h1', {}, 'Talk with Sparky'), h('p.lede', { style: { margin: 0 } }, 'Practise real conversations in your course language, using the sentences you have already learned.'))),
    h('p.notice', { role: 'note' }, icon('info', 18), h('span', {}, AI_DISCLOSURE)),
    extra,
  );
}

function unavailable() {
  return intro(h('p.muted', { style: { margin: 0 } }, "Sparky isn't available in this build yet. Lessons, reviews and Explore work without it."));
}

// ---------- Sign-in ----------
function signIn({ auth }, done) {
  const methods = signInMethods();
  const why = h('p.muted', { style: { margin: 0 } }, 'Sparky needs an account so your conversations and daily allowance follow you. Your lessons stay on this device either way.');
  if (!methods.length) return intro(h('p.muted', { style: { margin: 0 } }, 'Signing in to Sparky is not available in the Android app yet. You can use Sparky on the website.'));
  const google = !methods.includes('google') ? null : h('div.stack-sm', {},
    h('button.btn.primary.big.block', { type: 'button', onclick: async (e) => {
      const btn = e.currentTarget;
      btn.disabled = true;
      try {
        location.assign(await auth.googleUrl(`${location.origin}/`));
      } catch {
        toast("Google sign-in didn't work. Please try again.");
        btn.disabled = false;
      }
    } }, 'Continue with Google'),
    h('p.tiny.faint', { style: { margin: 0 } }, 'Google shares your name, email address and profile picture with our sign-in provider, Supabase.'));
  if (!methods.includes('email')) return intro(h('div.stack', {}, why, google));
  let step = 'email';
  let email = '';
  const body = h('div.stack');
  const draw = () => {
    if (step === 'email') {
      const input = h('input.text-input', { type: 'email', autocomplete: 'email', inputmode: 'email', placeholder: 'you@example.com', 'aria-label': 'Email address', value: email });
      const btn = h('button.btn.primary.big.block', { type: 'button', onclick: async () => {
        email = input.value.trim();
        if (!/^\S+@\S+\.\S+$/.test(email)) return toast('Enter a valid email address.');
        btn.disabled = true;
        try {
          await auth.requestCode(email);
          step = 'code';
          draw();
        } catch (err) {
          toast(err.message);
          btn.disabled = false;
        }
      } }, 'Email me a sign-in code');
      body.replaceChildren(...[why, google, input, btn].filter(Boolean));
      if (!google) input.focus();
    } else {
      const input = h('input.text-input', { type: 'text', inputmode: 'numeric', autocomplete: 'one-time-code', maxlength: '8', placeholder: '123456', 'aria-label': 'Sign-in code' });
      const btn = h('button.btn.primary.big.block', { type: 'button', onclick: async () => {
        btn.disabled = true;
        try {
          await auth.verifyCode(email, input.value);
          done();
        } catch (err) {
          toast(err.message);
          btn.disabled = false;
        }
      } }, 'Sign in');
      body.replaceChildren(
        h('p.muted', { style: { margin: 0 } }, `We sent a code to ${email}.`),
        input, btn,
        h('button.link-btn', { type: 'button', onclick: () => ((step = 'email'), draw()) }, 'Use a different email'),
      );
      input.focus();
    }
  };
  draw();
  return intro(body);
}

// ---------- Consent ----------
const consentCache = { ai: null, voice: null };

/** Resolves to { ok: true }, { signedOut: true }, or { view } to show instead (consent screen or error). */
async function ensureConsent({ api, auth }, rerender) {
  try {
    const [ai, voice] = await Promise.all([api.consentStatus('ai_processing'), api.consentStatus('voice_processing')]);
    consentCache.ai = ai;
    consentCache.voice = voice;
  } catch (err) {
    if (err.code === 'unauthorized') return { signedOut: true };
    return { view: intro(h('p.muted', { style: { margin: 0 } }, explainError(err))) };
  }
  if (consentCache.ai?.has_consent) return { ok: true };
  return { view: consentScreen(api, auth, rerender) };
}

function consentScreen(api, auth, rerender) {
  const voiceBox = h('input.switch', { type: 'checkbox', id: 'consent-voice', role: 'switch' });
  const accept = h('button.btn.primary.big.block', { type: 'button', onclick: async () => {
    if (!consentCache.ai?.document_version) return toast('Sparky is not set up on the server yet.');
    accept.disabled = true;
    try {
      await api.recordConsent('ai_processing', consentCache.ai.document_version);
      if (voiceBox.checked && consentCache.voice?.document_version) await api.recordConsent('voice_processing', consentCache.voice.document_version);
      rerender();
    } catch (err) {
      if (err.code === 'unauthorized') return signInAgain(auth, rerender);
      toast(explainError(err));
      accept.disabled = false;
    }
  } }, 'Agree and start');
  return intro(h('div.stack', {},
    h('div.card.flat.stack-sm', {},
      h('b', {}, 'Before you start'),
      h('ul.small.muted.stack-sm', { style: { margin: 0, paddingLeft: '18px' } },
        h('li', {}, `Your messages are sent to our server and to ${AI_COMPANY[SPARKY.ai] ?? 'an AI company'} to write Sparky's replies.`),
        h('li', {}, 'Your conversations and the mistakes Sparky spots are saved to your account so it can help you improve. Deleting your Sparky account deletes them.'),
        h('li', {}, 'You can withdraw this permission in Profile.'),
      ),
      h('a.small', { href: 'legal/ai-notice.html' }, 'Read the AI notice'),
    ),
    h('div.setting', {},
      h('label', { for: 'consent-voice' }, 'Voice practice', h('small', {}, VOICE_CONSENT_TEXT)),
      voiceBox),
    accept,
  ));
}

// ---------- Conversation ----------
function conversation({ api, auth }, ctx, rerender, { historyFailed = false } = {}) {
  const { course, store } = ctx;
  const settings = store.get().settings;
  const thread = threads.get(course.code) ?? [];
  threads.set(course.code, thread);
  const voiceOk = !!consentCache.voice?.has_consent;
  let busy = false;
  let allowance = null;

  const avatar = sparkyAvatar(44);
  const list = h('div.chat', { role: 'log', 'aria-live': 'polite', 'aria-label': 'Conversation' });
  const meter = h('span.tiny.faint.num', { 'aria-live': 'polite' });
  const suggestions = h('div.chips', { 'aria-label': 'Suggested replies' });
  const input = h('textarea.chat-input', { rows: '1', lang: course.locale, dir: course.dir, placeholder: `Write in ${course.name}`, 'aria-label': `Message in ${course.name}` });
  input.value = drafts.get(course.code) ?? '';
  drafts.delete(course.code);
  // Sign in again without losing what is being written.
  const signedOut = (text = input.value) => {
    if (text.trim()) drafts.set(course.code, text);
    return signInAgain(auth, rerender);
  };
  const sendBtn = h('button.icon-btn.send', { type: 'button', 'aria-label': 'Send', onclick: () => send(input.value) }, icon('send', 22));
  const micBtn = h('button.mic', { type: 'button', 'aria-label': voiceOk ? 'Hold to talk' : 'Voice practice is off. You can turn it on in Profile', disabled: !voiceOk || !canRecord() }, icon('mic', 26));

  const setMeter = () => {
    if (!allowance) return (meter.textContent = '');
    const left = Math.max(0, allowance.limit - allowance.used);
    meter.textContent = `${left} of ${allowance.limit} Sparky turns left today`;
  };

  const scenarioSeg = h('div.chips', { role: 'group', 'aria-label': 'Scenario' },
    SCENARIOS.map((s) => h('button.chip', { type: 'button', 'aria-pressed': String(prefs.scenario === s.id), onclick: (e) => {
      prefs.scenario = s.id;
      e.currentTarget.parentElement.querySelectorAll('.chip').forEach((c) => c.setAttribute('aria-pressed', String(c === e.currentTarget)));
    } }, s.label)));
  const registerSeg = h('div.seg', { role: 'group', 'aria-label': 'Register' },
    [['casual', 'Casual'], ['formal', 'Formal']].map(([v, l]) => h('button', { type: 'button', 'aria-pressed': String(prefs.register === v), onclick: (e) => {
      prefs.register = v;
      e.currentTarget.parentElement.querySelectorAll('button').forEach((b) => b.setAttribute('aria-pressed', String(b === e.currentTarget)));
    } }, l)));
  const dialectSel = DIALECTS[course.code]
    ? h('select.select', { 'aria-label': 'Dialect', onchange: (e) => (prefs.dialect = e.target.value) },
      DIALECTS[course.code].map(([v, l]) => h('option', { value: v, selected: prefs.dialect === v }, l)))
    : null;

  function bubble(msg, { animateIn = true } = {}) {
    let el;
    if (msg.role === 'user') {
      el = h('div.msg.user', {}, h('div.bubble.target', { lang: course.locale, dir: course.dir }, msg.text));
    } else if (msg.role === 'assistant') {
      const d = msg.data ?? {};
      const play = h('button.icon-btn.plain.small-btn', { type: 'button', 'aria-label': 'Play reply', onclick: () => playReply(msg.text, d.register) }, icon('sound', 20));
      const report = h('button.report-btn', { type: 'button', 'aria-label': 'Report this reply', onclick: () => reportReply(msg, report) }, icon('flag', 16), 'Report');
      const chips = h('div.row.wrap.meta', {},
        d.register ? h('span.tag', {}, d.register === 'formal' ? 'Formal' : 'Casual') : null,
        d.new_word ? h('span.tag.accent', { lang: course.locale }, `New: ${d.new_word.word} · ${d.new_word.gloss}`) : null,
        play,
        msg.reported ? reportedTag() : report);
      el = h('div.msg.sparky', {}, h('div.bubble', {}, h('div.target', { lang: course.locale, dir: course.dir }, msg.text), chips), d.correction ? correctionCard(d.correction) : null);
    } else {
      el = h('div.msg.system', {}, h('span.small.muted', {}, msg.text));
    }
    list.append(el);
    if (animateIn) animate(el, [{ opacity: 0, transform: 'translateY(8px)' }, { opacity: 1, transform: 'translateY(0)' }], { duration: 200 });
    el.scrollIntoView({ block: 'end', behavior: prefersReducedMotion() ? 'auto' : 'smooth' });
    return el;
  }

  function reportedTag() {
    return h('span.tiny.faint', { tabindex: '-1' }, 'Reported');
  }

  async function reportReply(msg, button) {
    const outcome = await reportDialog(api, course, msg);
    if (outcome === 'signed_out') return signedOut();
    if (!msg.reported || !button.isConnected) return;
    const tag = reportedTag();
    button.replaceWith(tag);
    tag.focus({ preventScroll: true });
  }

  function correctionCard(c) {
    const save = h('button.btn.ghost.small-btn', { type: 'button', onclick: (e) => {
      const ok = ctx.onSaveCard({ t: c.natural, g: c.why || `Instead of “${c.said}”` });
      if (!ok) return;
      vibrate(8, settings);
      flyToReview(e.currentTarget);
      save.disabled = true;
      save.textContent = 'Saved to reviews';
    } }, icon('review', 18), 'Save to reviews');
    const card = h('div.correction', { role: 'group', 'aria-label': 'Correction' },
      h('div.small.muted', {}, 'You said'),
      h('div.target.strike', { lang: course.locale, dir: course.dir }, c.said),
      h('div.small.muted', {}, 'More natural'),
      h('div.target.better', { lang: course.locale, dir: course.dir }, c.natural),
      c.why ? h('p.small', { style: { margin: 0 } }, c.why) : null,
      save);
    // Expand in (height via FLIP-free scale on Y keeps it transform-only).
    animate(card, [{ opacity: 0, transform: 'scaleY(0.92)' }, { opacity: 1, transform: 'scaleY(1)' }], { duration: DUR.panel });
    return card;
  }

  // A mini card flies from the button to the Review tab (transform only).
  function flyToReview(from) {
    const target = document.querySelector('.tab[href="#/review"]');
    if (!target || prefersReducedMotion()) return;
    const a = from.getBoundingClientRect();
    const b = target.getBoundingClientRect();
    const chip = h('div.fly-card');
    document.body.append(chip);
    chip.style.left = `${a.left + a.width / 2 - 14}px`;
    chip.style.top = `${a.top}px`;
    animate(chip, [
      { transform: 'translate(0, 0) scale(1)', opacity: 1 },
      { transform: `translate(${b.left + b.width / 2 - (a.left + a.width / 2)}px, ${b.top - a.top}px) scale(0.4)`, opacity: 0.2 },
    ], { duration: 300, easing: EASE_IN_OUT }).then(() => chip.remove());
  }

  async function playReply(text, register) {
    avatar.setState('speaking');
    try {
      if (!voiceOk) throw new Error('voice off');
      const blob = await api.speak({ targetLanguage: course.locale, text, register });
      const audio = new Audio(URL.createObjectURL(blob));
      audio.onended = () => (avatar.setState('idle'), URL.revokeObjectURL(audio.src));
      await audio.play();
    } catch (err) {
      if (err.code === 'unauthorized') return signedOut();
      // Fall back to the device voice, and say so only when there is none.
      if (!ctx.speakDevice(text)) toast('No voice available for this language on this device.');
      setTimeout(() => avatar.setState('idle'), 1200);
    }
  }

  function setSuggestions(items = []) {
    suggestions.replaceChildren(...items.slice(0, 3).map((s) =>
      h('button.chip.target', { type: 'button', lang: course.locale, dir: course.dir, onclick: () => send(s) }, s)));
  }

  async function send(text) {
    text = String(text ?? '').trim();
    if (!text || busy) return;
    busy = true;
    input.value = '';
    setSuggestions([]);
    thread.push({ role: 'user', text });
    bubble(thread.at(-1));
    avatar.setState('thinking');
    try {
      const reply = await api.converse({
        targetLanguage: course.locale,
        messages: toServerMessages(thread),
        mode: prefs.scenario === 'free' ? 'free_chat' : 'roleplay',
        scenario: prefs.scenario,
        register: prefs.register,
        ...(prefs.dialect ? { dialect: prefs.dialect } : {}),
        knownSentences: knownSentences(ctx.index, ctx.progress()),
      });
      allowance = reply.allowance ?? allowance;
      setMeter();
      thread.push({ role: 'assistant', text: reply.reply, data: reply });
      bubble(thread.at(-1));
      setSuggestions(reply.suggestions);
      if (settings.sparkyVoice !== false && voiceOk) playReply(reply.reply, reply.register);
      else avatar.setState('idle');
    } catch (err) {
      avatar.setState('idle');
      thread.pop();
      list.lastElementChild?.remove();
      input.value = text;
      if (err.code === 'unauthorized') return signedOut(text);
      thread.push({ role: 'system', text: explainError(err) });
      bubble(thread.at(-1));
    } finally {
      busy = false;
    }
  }

  // Hold to talk (pointer), or tap to start/stop (keyboard and screen readers).
  let rec = null;
  let starting = false;
  let releaseDuringStart = false;
  async function startMic() {
    if (rec || starting || busy) return;
    starting = true;
    releaseDuringStart = false;
    micBtn.classList.add('recording');
    try {
      rec = await startRecording({ onAutoStop: () => stopMic() });
      starting = false;
      // The finger lifted while the microphone was still starting: stop now.
      if (releaseDuringStart) return stopMic();
      vibrate(8, settings);
      micBtn.classList.add('recording');
      micBtn.setAttribute('aria-label', 'Recording. Release or press again to send');
      avatar.setState('listening', () => rec?.level() ?? 0);
      announce('Listening');
    } catch (err) {
      rec = null;
      starting = false;
      micBtn.classList.remove('recording');
      toast(err?.name === 'NotAllowedError' ? 'Microphone permission was denied.' : 'Could not start the microphone.');
    }
  }
  async function stopMic() {
    if (starting) {
      releaseDuringStart = true;
      return;
    }
    if (!rec) return;
    const r = rec;
    rec = null;
    micBtn.classList.remove('recording');
    micBtn.setAttribute('aria-label', 'Hold to talk');
    vibrate(8, settings);
    if (r.seconds() < 0.4) {
      r.cancel();
      avatar.setState('idle');
      return toast('Hold the button while you speak.');
    }
    const wav = await r.stop();
    avatar.setState('thinking');
    try {
      const said = await api.transcribe(wav, course.locale);
      if (!said.trim()) {
        avatar.setState('idle');
        return toast("Sparky didn't catch that. Try again.");
      }
      await send(said);
    } catch (err) {
      avatar.setState('idle');
      if (err.code === 'unauthorized') return signedOut();
      toast(explainError(err));
    }
  }
  micBtn.addEventListener('pointerdown', (e) => (e.preventDefault(), startMic()));
  micBtn.addEventListener('pointerup', () => stopMic());
  micBtn.addEventListener('pointerleave', () => rec && stopMic());
  micBtn.addEventListener('keydown', (e) => {
    if (e.key === ' ' || e.key === 'Enter') {
      e.preventDefault();
      rec ? stopMic() : startMic();
    }
  });
  input.addEventListener('keydown', (e) => {
    if (e.key === 'Enter' && !e.shiftKey) {
      e.preventDefault();
      send(input.value);
    }
  });

  const drillBtn = h('button.btn.ghost', { type: 'button', disabled: !voiceOk || !canRecord(), onclick: async () => (await pronunciationDrill(api, ctx, thread)) === 'signed_out' && signedOut() }, icon('mic', 18), 'Pronunciation drill');

  // Restore or open the conversation.
  if (thread.length) thread.forEach((m) => bubble(m, { animateIn: false }));
  else {
    const opener = { role: 'system', text: `Say hello to Sparky in ${course.name}, or pick a scenario. Sparky uses the sentences you've learned.` };
    bubble(opener, { animateIn: false });
    if (historyFailed) bubble({ role: 'system', text: "Your earlier conversation couldn't be loaded right now." }, { animateIn: false });
  }

  return h('div.stack.sparky-chat', {},
    h('section.card.stack', {},
      h('div.row', {}, avatar, h('div.grow.stack-sm', {}, h('h1.card-title', {}, `Sparky · ${course.name}`), meter)),
      h('p.tiny.faint', { style: { margin: 0 } }, AI_DISCLOSURE),
      scenarioSeg,
      h('div.row.wrap', {}, registerSeg, dialectSel, h('span.grow'), drillBtn),
    ),
    list,
    suggestions,
    h('div.composer', {}, micBtn, input, sendBtn),
  );
}

// ---------- Reporting a reply ----------
/** Reason picker. Sets msg.reported once the server confirms; resolves to 'signed_out' when the session expired. */
function reportDialog(api, course, msg) {
  let reason = null;
  let sending = false;
  return modal((close) => {
    const error = h('p.small.form-error', { role: 'alert', style: { margin: 0 } });
    const submit = h('button.btn.primary', { type: 'button', disabled: true, onclick: send }, 'Send report');
    const options = REPORT_REASONS.map((r) => h('button.option', { type: 'button', 'aria-pressed': 'false', onclick: (e) => {
      if (sending) return;
      reason = r.id;
      options.forEach((o) => o.setAttribute('aria-pressed', String(o === e.currentTarget)));
      submit.disabled = false;
    } }, r.label));
    async function send() {
      if (!reason || sending) return;
      sending = true;
      submit.disabled = true;
      error.textContent = '';
      try {
        const status = await api.reportReply({ targetLanguage: course.locale, reason, content: reportContent(msg) });
        msg.reported = true;
        toast(status === 'already_reported' ? 'You already reported this reply.' : 'Report sent. Thank you.');
        close('sent');
      } catch (err) {
        if (err.code === 'unauthorized') return close('signed_out');
        sending = false;
        submit.disabled = false;
        if (error.isConnected) error.textContent = explainError(err);
        else toast(explainError(err));
      }
    }
    return h('div.sheet-body', {},
      h('h2.sheet-title', {}, 'Report this reply'),
      h('p.small.muted', { style: { margin: 0 } }, "We save Sparky's reply and your reason with your account, so we can look into it. Your own message is not included, though a correction may quote words from it."),
      h('div.options', { role: 'group', 'aria-label': 'Reason' }, options),
      error,
      h('div.row.end', {},
        h('button.btn.ghost', { type: 'button', onclick: () => close() }, 'Cancel'),
        submit));
  }, { label: 'Report this reply' });
}

// ---------- Pronunciation drill ----------
async function pronunciationDrill(api, ctx, thread) {
  const { course } = ctx;
  const pool = [
    ...thread.filter((m) => m.role === 'assistant').map((m) => m.text).reverse(),
    ...knownSentences(ctx.index, ctx.progress(), 12),
  ].filter((t) => t && t.length <= 120);
  if (!pool.length) return toast('Learn a few sentences or chat with Sparky first.');
  let i = 0;
  return modal((close) => {
    const sentence = h('div.target.drill-sentence', { lang: course.locale, dir: course.dir });
    const result = h('div.stack-sm', { 'aria-live': 'polite' });
    const mic = h('button.mic', { type: 'button', 'aria-label': 'Hold and read the sentence aloud' }, icon('mic', 26));
    const draw = () => {
      sentence.textContent = pool[i];
      result.replaceChildren();
    };
    let rec = null;
    let starting = false;
    let early = false;
    const start = async () => {
      if (rec || starting) return;
      starting = true;
      early = false;
      mic.classList.add('recording');
      try {
        rec = await startRecording({ onAutoStop: () => stop() });
        starting = false;
        if (early) stop();
      } catch {
        starting = false;
        mic.classList.remove('recording');
        toast('Could not start the microphone.');
      }
    };
    const stop = async () => {
      if (starting) return void (early = true);
      if (!rec) return;
      const r = rec;
      rec = null;
      mic.classList.remove('recording');
      const wav = await r.stop();
      result.replaceChildren(h('span.small.muted', {}, 'Checking…'));
      try {
        const a = await api.assess(wav, pool[i], course.locale);
        result.replaceChildren(...renderAssessment(a, course));
      } catch (err) {
        if (err.code === 'unauthorized') return close('signed_out');
        result.replaceChildren(h('span.small.muted', {}, explainError(err)));
      }
    };
    mic.addEventListener('pointerdown', (e) => (e.preventDefault(), start()));
    mic.addEventListener('pointerup', stop);
    mic.addEventListener('keydown', (e) => (e.key === ' ' || e.key === 'Enter') && (e.preventDefault(), rec ? stop() : start()));
    draw();
    return h('div.sheet-body', {},
      h('h2.sheet-title', {}, 'Repeat after Sparky'),
      h('div.row', {}, sentence, h('button.icon-btn', { type: 'button', 'aria-label': 'Hear it', onclick: () => ctx.speakDevice(pool[i]) }, icon('sound', 20))),
      h('div.row', { style: { justifyContent: 'center' } }, mic),
      result,
      h('div.row.end', {},
        h('button.btn.ghost', { type: 'button', onclick: () => ((i = (i + 1) % pool.length), draw()) }, 'Next sentence'),
        h('button.btn.primary', { type: 'button', onclick: () => close() }, 'Done')),
    );
  }, { label: 'Pronunciation drill' });
}

/** Render an Azure assessment honestly (or the word-match fallback). */
export function renderAssessment(a, course) {
  if (!a || a.supported === false) {
    return [h('p.small.muted', { style: { margin: 0 } }, 'Detailed pronunciation feedback is not available for this language yet.')];
  }
  const words = h('div.row.wrap', { lang: course.locale, dir: course.dir },
    (a.words ?? []).map((w) => h(`span.word-score.${w.error_type && w.error_type !== 'None' ? 'miss' : w.accuracy >= 80 ? 'good' : w.accuracy >= 60 ? 'ok' : 'low'}`, { title: `${Math.round(w.accuracy)}/100` }, w.word)));
  const stat = (label, v) => (v == null ? null : h('div.stat', {}, h('b.num', {}, String(Math.round(v))), h('span', {}, label)));
  return [
    words,
    h('div.stats', {}, stat('accuracy', a.accuracy), stat('fluency', a.fluency), stat('completeness', a.completeness)),
    h('p.tiny.faint', { style: { margin: 0 } }, PRONUNCIATION_LABEL),
  ];
}

// Last answer from the server, so the switch does not flicker when Profile redraws.
let voiceKnown = { user: null, on: false };

/**
 * Voice consent on its own, so a learner who started text-only can add voice
 * later, or stop it and keep typing. The switch shows what the server holds.
 */
function voiceSetting(svc, rerender) {
  const VOICE = 'voice_processing';
  let version = null;
  const note = h('small', { role: 'status' });
  const box = h('input.switch', { type: 'checkbox', id: 'sparky-voice-consent', role: 'switch', disabled: true, checked: voiceKnown.on && voiceKnown.user === svc.auth.session?.user_id, onchange: async () => {
    const on = box.checked;
    box.disabled = true;
    try {
      if (on) await svc.api.recordConsent(VOICE, version);
      else await svc.api.withdrawConsent(VOICE, version);
      toast(on ? 'Voice practice is on.' : 'Voice practice is off.');
    } catch (err) {
      if (err.code === 'unauthorized') return signInAgain(svc.auth, rerender);
      toast(explainError(err));
    }
    refresh();
  } });
  async function refresh() {
    try {
      const [ai, voice] = await Promise.all([svc.api.consentStatus('ai_processing'), svc.api.consentStatus(VOICE)]);
      version = voice?.document_version ?? null;
      box.checked = !!voice?.has_consent;
      voiceKnown = { user: svc.auth.session?.user_id, on: box.checked };
      // Voice can always be switched off; switching it on needs Sparky's own permission first.
      box.disabled = !version || (!ai?.has_consent && !box.checked);
      note.textContent = !version ? 'Voice practice is not available yet.' : box.disabled ? 'Open Sparky and agree to start first.' : '';
    } catch (err) {
      if (err.code === 'unauthorized') return signInAgain(svc.auth, rerender);
      box.disabled = true;
      note.textContent = explainError(err);
    }
  }
  refresh();
  const el = h('div.setting', {}, h('label', { for: 'sparky-voice-consent' }, 'Voice practice with Sparky', h('small', {}, VOICE_CONSENT_TEXT), note), box);
  return { el, refresh };
}

/** Profile section: account + consent controls for Sparky. */
export function sparkySettings(rerender) {
  const svc = services();
  if (!svc || !svc.auth.signedIn()) return null;
  const voice = voiceSetting(svc, rerender);
  return h('section.card.stack', { 'aria-labelledby': 'sparky-acc' },
    h('h2.card-title', { id: 'sparky-acc' }, 'Sparky account'),
    h('p.small.muted', { style: { margin: 0 } }, `Signed in as ${svc.auth.email ?? 'your account'}.`),
    voice.el,
    h('div.row.wrap', {},
      h('button.btn.ghost', { type: 'button', onclick: async () => {
        try {
          const st = await svc.api.consentStatus('ai_processing');
          if (st?.has_consent) await svc.api.withdrawConsent('ai_processing', st.document_version);
          const vs = await svc.api.consentStatus('voice_processing');
          if (vs?.has_consent) await svc.api.withdrawConsent('voice_processing', vs.document_version);
          toast('Sparky permissions withdrawn.');
          voice.refresh();
        } catch (err) {
          if (err.code === 'unauthorized') return signInAgain(svc.auth, rerender);
          toast(explainError(err));
        }
      } }, 'Withdraw Sparky permissions'),
      h('button.btn.ghost', { type: 'button', onclick: async () => (await svc.auth.signOut(), rerender()) }, 'Sign out of Sparky'),
      h('button.btn.ghost', { type: 'button', style: { color: 'var(--bad)' }, onclick: async () => {
        const ok = await confirmDialog('Delete your Sparky account?', 'This permanently deletes your Sparky account, conversations, saved mistakes and reports from our server. Lessons and progress on this device are not affected. This cannot be undone.', 'Delete account', true);
        if (!ok) return;
        try {
          await svc.api.deleteAccount();
          await svc.auth.signOut();
          threads.clear();
          toast('Your Sparky account was deleted.');
          rerender();
        } catch (err) {
          if (err.code === 'unauthorized') return signInAgain(svc.auth, rerender);
          toast(explainError(err));
        }
      } }, 'Delete Sparky account'),
    ),
  );
}
