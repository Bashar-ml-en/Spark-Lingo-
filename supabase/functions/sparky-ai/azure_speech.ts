/**
 * Azure Speech adapters for the Sparky tutor:
 * - `speak`: neural text-to-speech over the TTS REST API (SSML in, MP3 out).
 * - `assess`: scripted pronunciation assessment over the short-audio
 *   speech-to-text REST API with the `Pronunciation-Assessment` header.
 *
 * Voices and pronunciation-assessment locales were checked against
 * Microsoft's language-support page (TTS and pronunciation-assessment tabs)
 * on 2026-11-29. Filipino (fil-PH) has a TTS voice but is NOT a supported
 * pronunciation-assessment locale, so `assess` answers {supported:false}
 * for it without contacting Azure. Prosody assessment is documented as
 * en-US only, so it is requested (and reported) only for en-US.
 *
 * Fail closed: a locale without a vetted voice is a 400, and missing Azure
 * configuration is a 503 from providers.ts before any quota is reserved.
 * Audio is forwarded to Azure and never stored.
 */

import { HttpError } from "./errors.ts";
import type { AzureSpeechConfig } from "./providers.ts";

export type ProviderFailure = { code?: string; upstream_status?: number };

/** The 15 course locales and their vetted neural voices. */
export const NEURAL_VOICES: Readonly<Record<string, string>> = {
  "es-ES": "es-ES-ElviraNeural",
  "fr-FR": "fr-FR-DeniseNeural",
  "de-DE": "de-DE-KatjaNeural",
  "it-IT": "it-IT-ElsaNeural",
  "pt-BR": "pt-BR-FranciscaNeural",
  "ar-SA": "ar-SA-ZariyahNeural",
  "ja-JP": "ja-JP-NanamiNeural",
  "zh-CN": "zh-CN-XiaoxiaoNeural",
  "ko-KR": "ko-KR-SunHiNeural",
  "ru-RU": "ru-RU-SvetlanaNeural",
  "hi-IN": "hi-IN-SwaraNeural",
  "th-TH": "th-TH-PremwadeeNeural",
  "ms-MY": "ms-MY-YasminNeural",
  "fil-PH": "fil-PH-BlessicaNeural",
  "en-US": "en-US-JennyNeural",
};

/** Course locales supported by Azure pronunciation assessment (14 of 15). */
export const PRONUNCIATION_LOCALES: ReadonlySet<string> = new Set([
  "es-ES", "fr-FR", "de-DE", "it-IT", "pt-BR", "ar-SA", "ja-JP", "zh-CN",
  "ko-KR", "ru-RU", "hi-IN", "th-TH", "ms-MY", "en-US",
]);

const PROSODY_LOCALES: ReadonlySet<string> = new Set(["en-US"]);

const BASE_LANGUAGE_LOCALES: Readonly<Record<string, string>> = {
  es: "es-ES", fr: "fr-FR", de: "de-DE", it: "it-IT", pt: "pt-BR",
  ar: "ar-SA", ja: "ja-JP", zh: "zh-CN", ko: "ko-KR", ru: "ru-RU",
  hi: "hi-IN", th: "th-TH", ms: "ms-MY", fil: "fil-PH", tl: "fil-PH",
  en: "en-US",
};

/**
 * Maps a validated targetLanguage ("es", "es-ES", "fil", "tl") onto one of
 * the 15 course locales. Region variants outside the course (e.g. "es-MX")
 * map to the course locale for their base language. Unknown languages fail
 * closed with 400 unsupported_language.
 */
export function courseLocale(targetLanguage: string): string {
  const [rawBase, rawRegion] = targetLanguage.split("-");
  const base = rawBase.toLowerCase();
  if (rawRegion) {
    const exact = `${base}-${rawRegion.toUpperCase()}`;
    if (NEURAL_VOICES[exact]) return exact;
  }
  const mapped = BASE_LANGUAGE_LOCALES[base];
  if (!mapped || !NEURAL_VOICES[mapped]) {
    throw new HttpError(400, "unsupported_language", "This language is not available for Sparky yet.");
  }
  return mapped;
}

export function voiceForLocale(locale: string): string {
  const voice = NEURAL_VOICES[locale];
  if (!voice) {
    throw new HttpError(400, "unsupported_language", "This language is not available for Sparky yet.");
  }
  return voice;
}

export function escapeXml(text: string): string {
  return text
    .replace(/&/g, "&amp;")
    .replace(/</g, "&lt;")
    .replace(/>/g, "&gt;")
    .replace(/"/g, "&quot;")
    .replace(/'/g, "&apos;");
}

export function buildSsml(locale: string, text: string): string {
  const voice = voiceForLocale(locale);
  return `<speak version="1.0" xmlns="http://www.w3.org/2001/10/synthesis" xml:lang="${locale}">` +
    `<voice name="${voice}">${escapeXml(text)}</voice></speak>`;
}

/**
 * Synthesises `text` and returns the MP3 bytes. `beforeSend` must be the
 * quota provider-submission marker; it runs immediately before the fetch.
 */
export async function synthesizeSpeech(
  config: AzureSpeechConfig,
  locale: string,
  text: string,
  beforeSend: () => Promise<void>,
  onFailure: (failure: ProviderFailure) => void,
  fetchImpl: typeof fetch = fetch,
): Promise<ArrayBuffer> {
  const ssml = buildSsml(locale, text);
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 20_000);
  try {
    await beforeSend();
    const response = await fetchImpl(
      `https://${config.region}.tts.speech.microsoft.com/cognitiveservices/v1`,
      {
        method: "POST",
        signal: controller.signal,
        headers: {
          "Ocp-Apim-Subscription-Key": config.key,
          "Content-Type": "application/ssml+xml",
          "X-Microsoft-OutputFormat": "audio-24khz-48kbitrate-mono-mp3",
          "User-Agent": "spark-lingo-sparky",
        },
        body: ssml,
      },
    );
    if (!response.ok) {
      onFailure({ upstream_status: response.status });
      throw new HttpError(503, "ai_provider_unavailable", "Sparky's voice is temporarily unavailable.");
    }
    const audio = await response.arrayBuffer();
    if (audio.byteLength === 0) {
      onFailure({ code: "invalid_provider_response" });
      throw new HttpError(502, "invalid_ai_response", "Sparky's voice returned no audio.");
    }
    return audio;
  } catch (error) {
    if (error instanceof HttpError) throw error;
    onFailure({ code: "network_error" });
    throw new HttpError(503, "ai_provider_unavailable", "Sparky's voice is temporarily unavailable.");
  } finally {
    clearTimeout(timeout);
  }
}

// ---------------------------------------------------------------------------
// Pronunciation assessment
// ---------------------------------------------------------------------------

export const MAX_ASSESS_SECONDS = 30;
const WAV_BYTES_PER_SECOND = 16_000 * 2; // 16 kHz, 16-bit, mono
export const MAX_ASSESS_FILE_BYTES = MAX_ASSESS_SECONDS * WAV_BYTES_PER_SECOND + 4_096;

function readAscii(bytes: Uint8Array, offset: number, length: number): string {
  return String.fromCharCode(...bytes.subarray(offset, offset + length));
}

/**
 * Validates a RIFF/WAVE PCM upload: 16 kHz, mono, 16-bit, at most 30 s.
 * Walks the chunk list so files with LIST/fact chunks are accepted.
 */
export function assertAssessableWav(wav: ArrayBuffer): void {
  const bytes = new Uint8Array(wav);
  const invalid = () =>
    new HttpError(400, "invalid_audio", "Record a 16 kHz mono WAV clip no longer than 30 seconds.");
  if (bytes.byteLength < 44 || bytes.byteLength > MAX_ASSESS_FILE_BYTES) throw invalid();
  if (readAscii(bytes, 0, 4) !== "RIFF" || readAscii(bytes, 8, 4) !== "WAVE") throw invalid();
  const view = new DataView(wav);

  let offset = 12;
  let sawFormat = false;
  let dataBytes = -1;
  while (offset + 8 <= bytes.byteLength) {
    const id = readAscii(bytes, offset, 4);
    const size = view.getUint32(offset + 4, true);
    const body = offset + 8;
    if (id === "fmt ") {
      if (size < 16 || body + 16 > bytes.byteLength) throw invalid();
      const format = view.getUint16(body, true);
      const channels = view.getUint16(body + 2, true);
      const sampleRate = view.getUint32(body + 4, true);
      const bitsPerSample = view.getUint16(body + 14, true);
      // 1 = PCM, 0xFFFE = WAVE_FORMAT_EXTENSIBLE (PCM subformat in practice).
      if ((format !== 1 && format !== 0xfffe) || channels !== 1 ||
        sampleRate !== 16_000 || bitsPerSample !== 16) {
        throw invalid();
      }
      sawFormat = true;
    } else if (id === "data") {
      // Streaming encoders may write 0 or 0xFFFFFFFF; trust the file size.
      dataBytes = Math.min(size, bytes.byteLength - body);
      break;
    }
    offset = body + size + (size % 2);
  }
  if (!sawFormat || dataBytes <= 0) throw invalid();
  if (dataBytes / WAV_BYTES_PER_SECOND > MAX_ASSESS_SECONDS) throw invalid();
}

export function base64Json(value: unknown): string {
  const utf8 = new TextEncoder().encode(JSON.stringify(value));
  let binary = "";
  for (const byte of utf8) binary += String.fromCharCode(byte);
  return btoa(binary);
}

export function pronunciationAssessmentHeader(locale: string, referenceText: string): string {
  return base64Json({
    ReferenceText: referenceText,
    GradingSystem: "HundredMark",
    Granularity: "Phoneme",
    Dimension: "Comprehensive",
    EnableMiscue: true,
    ...(PROSODY_LOCALES.has(locale) ? { EnableProsodyAssessment: true } : {}),
  });
}

export type AssessmentWord = { word: string; accuracy: number | null; error_type: string };

export type AssessmentResult = {
  supported: true;
  source: "azure-pronunciation-assessment";
  recognized: string;
  accuracy: number | null;
  fluency: number | null;
  completeness: number | null;
  prosody: number | null;
  words: AssessmentWord[];
};

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

function score(value: unknown): number | null {
  return typeof value === "number" && Number.isFinite(value)
    ? Math.max(0, Math.min(100, Math.round(value * 10) / 10))
    : null;
}

/**
 * Parses Azure's detailed short-audio response. Scores may sit under
 * `NBest[0].PronunciationAssessment` (current docs) or directly on
 * `NBest[0]` (older REST shape); both are accepted. Returns null when the
 * response is not a successful recognition.
 */
export function parseAssessment(data: unknown): AssessmentResult | null {
  if (!isRecord(data) || data.RecognitionStatus !== "Success") return null;
  const best = Array.isArray(data.NBest) && isRecord(data.NBest[0]) ? data.NBest[0] : null;
  if (!best) return null;
  const scores = isRecord(best.PronunciationAssessment) ? best.PronunciationAssessment : best;
  const words: AssessmentWord[] = [];
  if (Array.isArray(best.Words)) {
    for (const entry of best.Words.slice(0, 200)) {
      if (!isRecord(entry) || typeof entry.Word !== "string") continue;
      const wordScores = isRecord(entry.PronunciationAssessment) ? entry.PronunciationAssessment : entry;
      words.push({
        word: entry.Word.slice(0, 80),
        accuracy: score(wordScores.AccuracyScore),
        error_type: typeof wordScores.ErrorType === "string" ? wordScores.ErrorType.slice(0, 32) : "None",
      });
    }
  }
  const recognized = typeof best.Display === "string"
    ? best.Display
    : typeof data.DisplayText === "string"
    ? data.DisplayText
    : "";
  return {
    supported: true,
    source: "azure-pronunciation-assessment",
    recognized: recognized.slice(0, 1_000),
    accuracy: score(scores.AccuracyScore),
    fluency: score(scores.FluencyScore),
    completeness: score(scores.CompletenessScore),
    prosody: score(scores.ProsodyScore),
    words,
  };
}

/** Runs one scripted pronunciation assessment. Locale must be supported. */
export async function assessPronunciation(
  config: AzureSpeechConfig,
  locale: string,
  referenceText: string,
  wav: ArrayBuffer,
  beforeSend: () => Promise<void>,
  onFailure: (failure: ProviderFailure) => void,
  fetchImpl: typeof fetch = fetch,
): Promise<AssessmentResult> {
  if (!PRONUNCIATION_LOCALES.has(locale)) {
    throw new HttpError(400, "unsupported_language", "Pronunciation scoring is not available for this language.");
  }
  const endpoint = new URL(
    `https://${config.region}.stt.speech.microsoft.com/speech/recognition/conversation/cognitiveservices/v1`,
  );
  endpoint.searchParams.set("language", locale);
  endpoint.searchParams.set("format", "detailed");

  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), 30_000);
  try {
    await beforeSend();
    const response = await fetchImpl(endpoint.toString(), {
      method: "POST",
      signal: controller.signal,
      headers: {
        "Ocp-Apim-Subscription-Key": config.key,
        "Content-Type": "audio/wav; codecs=audio/pcm; samplerate=16000",
        "Accept": "application/json",
        "Pronunciation-Assessment": pronunciationAssessmentHeader(locale, referenceText),
        "User-Agent": "spark-lingo-sparky",
      },
      body: wav,
    });
    if (!response.ok) {
      onFailure({ upstream_status: response.status });
      throw new HttpError(503, "ai_provider_unavailable", "Pronunciation scoring is temporarily unavailable.");
    }
    const parsed = parseAssessment(await response.json());
    if (!parsed) {
      onFailure({ code: "no_speech_recognized" });
      throw new HttpError(422, "no_speech_recognized", "We couldn't hear that clearly. Please try again closer to the microphone.");
    }
    return parsed;
  } catch (error) {
    if (error instanceof HttpError) throw error;
    onFailure({ code: "network_error" });
    throw new HttpError(503, "ai_provider_unavailable", "Pronunciation scoring is temporarily unavailable.");
  } finally {
    clearTimeout(timeout);
  }
}
