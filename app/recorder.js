// Microphone recorder producing 16 kHz mono 16-bit WAV (what speech services
// expect), plus a live input level for the "listening" animation. Works in
// browsers and the Android WebView (AudioWorklet + getUserMedia).

export const TARGET_RATE = 16000;
export const MAX_SECONDS = 30;

/** Linear-interpolation resample of mono Float32 samples. */
export function resample(samples, fromRate, toRate = TARGET_RATE) {
  if (fromRate === toRate) return samples;
  const ratio = fromRate / toRate;
  const out = new Float32Array(Math.floor(samples.length / ratio));
  for (let i = 0; i < out.length; i++) {
    const pos = i * ratio;
    const i0 = Math.floor(pos);
    const i1 = Math.min(i0 + 1, samples.length - 1);
    const t = pos - i0;
    out[i] = samples[i0] * (1 - t) + samples[i1] * t;
  }
  return out;
}

/** Encode mono Float32 samples [-1, 1] as a 16-bit PCM WAV ArrayBuffer. */
export function encodeWav(samples, rate = TARGET_RATE) {
  const buf = new ArrayBuffer(44 + samples.length * 2);
  const v = new DataView(buf);
  const str = (o, s) => [...s].forEach((c, i) => v.setUint8(o + i, c.charCodeAt(0)));
  str(0, 'RIFF');
  v.setUint32(4, 36 + samples.length * 2, true);
  str(8, 'WAVE');
  str(12, 'fmt ');
  v.setUint32(16, 16, true);
  v.setUint16(20, 1, true); // PCM
  v.setUint16(22, 1, true); // mono
  v.setUint32(24, rate, true);
  v.setUint32(28, rate * 2, true);
  v.setUint16(32, 2, true);
  v.setUint16(34, 16, true);
  str(36, 'data');
  v.setUint32(40, samples.length * 2, true);
  for (let i = 0; i < samples.length; i++) {
    const s = Math.max(-1, Math.min(1, samples[i]));
    v.setInt16(44 + i * 2, s < 0 ? s * 0x8000 : s * 0x7fff, true);
  }
  return buf;
}

export const canRecord = () =>
  typeof navigator !== 'undefined' && !!navigator.mediaDevices?.getUserMedia && typeof AudioWorkletNode === 'function';

/**
 * Start recording. Returns { stop(): Promise<Blob>, cancel(), level(): 0..1 }.
 * Stops on its own after MAX_SECONDS (onAutoStop is called).
 */
export async function startRecording({ onAutoStop } = {}) {
  const stream = await navigator.mediaDevices.getUserMedia({ audio: { channelCount: 1, echoCancellation: true, noiseSuppression: true } });
  const ctx = new (window.AudioContext || window.webkitAudioContext)();
  await ctx.audioWorklet.addModule(new URL('./recorder-worklet.js', import.meta.url));
  const source = ctx.createMediaStreamSource(stream);
  const node = new AudioWorkletNode(ctx, 'spark-capture');
  const analyser = ctx.createAnalyser();
  analyser.fftSize = 512;
  const chunks = [];
  let length = 0;
  node.port.onmessage = (e) => {
    chunks.push(e.data);
    length += e.data.length;
  };
  source.connect(analyser);
  source.connect(node);
  const levelBuf = new Float32Array(analyser.fftSize);
  let done = false;

  const cleanup = () => {
    done = true;
    clearTimeout(timer);
    node.port.onmessage = null;
    source.disconnect();
    node.disconnect();
    stream.getTracks().forEach((t) => t.stop());
    ctx.close().catch(() => {});
  };

  const finish = () => {
    const all = new Float32Array(length);
    let o = 0;
    for (const c of chunks) {
      all.set(c, o);
      o += c.length;
    }
    const rate = ctx.sampleRate;
    cleanup();
    return new Blob([encodeWav(resample(all, rate))], { type: 'audio/wav' });
  };

  const timer = setTimeout(() => !done && onAutoStop?.(), MAX_SECONDS * 1000);

  return {
    level() {
      if (done) return 0;
      analyser.getFloatTimeDomainData(levelBuf);
      let sum = 0;
      for (const x of levelBuf) sum += x * x;
      return Math.min(1, Math.sqrt(sum / levelBuf.length) * 4);
    },
    seconds: () => length / ctx.sampleRate,
    async stop() {
      return done ? null : finish();
    },
    cancel() {
      if (!done) cleanup();
    },
  };
}
