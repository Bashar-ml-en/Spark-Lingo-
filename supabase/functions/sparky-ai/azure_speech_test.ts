/**
 * Unit tests for the Azure Speech adapters (azure_speech.ts).
 *
 * Run locally:
 *   deno test supabase/functions/sparky-ai/azure_speech_test.ts
 *
 * No network: fetch is injected. Pins the locale/voice table, SSML
 * escaping, WAV validation, the Pronunciation-Assessment header, and the
 * response parsing used by the `speak` and `assess` actions.
 */

import { assert, assertEquals, assertRejects, assertThrows } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { HttpError } from "./errors.ts";
import {
  assertAssessableWav,
  assessPronunciation,
  buildSsml,
  courseLocale,
  NEURAL_VOICES,
  parseAssessment,
  PRONUNCIATION_LOCALES,
  pronunciationAssessmentHeader,
  synthesizeSpeech,
} from "./azure_speech.ts";

const config = { key: "test-azure-key", region: "westeurope" };
const noop = () => Promise.resolve();

function wav(seconds: number, sampleRate = 16_000, channels = 1): ArrayBuffer {
  const dataBytes = Math.round(seconds * sampleRate * channels * 2);
  const buffer = new ArrayBuffer(44 + dataBytes);
  const view = new DataView(buffer);
  const ascii = (offset: number, text: string) => {
    for (let i = 0; i < text.length; i++) view.setUint8(offset + i, text.charCodeAt(i));
  };
  ascii(0, "RIFF");
  view.setUint32(4, 36 + dataBytes, true);
  ascii(8, "WAVE");
  ascii(12, "fmt ");
  view.setUint32(16, 16, true);
  view.setUint16(20, 1, true);
  view.setUint16(22, channels, true);
  view.setUint32(24, sampleRate, true);
  view.setUint32(28, sampleRate * channels * 2, true);
  view.setUint16(32, channels * 2, true);
  view.setUint16(34, 16, true);
  ascii(36, "data");
  view.setUint32(40, dataBytes, true);
  return buffer;
}

Deno.test("all 15 course locales have a voice; 14 support pronunciation assessment", () => {
  assertEquals(Object.keys(NEURAL_VOICES).length, 15);
  assertEquals(PRONUNCIATION_LOCALES.size, 14);
  assert(!PRONUNCIATION_LOCALES.has("fil-PH"));
  for (const locale of PRONUNCIATION_LOCALES) assert(NEURAL_VOICES[locale], locale);
});

Deno.test("courseLocale maps base codes and fails closed", () => {
  assertEquals(courseLocale("es"), "es-ES");
  assertEquals(courseLocale("pt"), "pt-BR");
  assertEquals(courseLocale("tl"), "fil-PH");
  assertEquals(courseLocale("fil"), "fil-PH");
  assertEquals(courseLocale("es-MX"), "es-ES");
  assertEquals(courseLocale("zh-cn"), "zh-CN");
  assertThrows(() => courseLocale("xx"), HttpError);
});

Deno.test("SSML escapes learner-visible text", () => {
  const ssml = buildSsml("fr-FR", `<b>Tom & "Jerry"</b>`);
  assert(ssml.includes('<voice name="fr-FR-DeniseNeural">'));
  assert(ssml.includes("&lt;b&gt;Tom &amp; &quot;Jerry&quot;&lt;/b&gt;"));
});

Deno.test("synthesizeSpeech posts SSML with the MP3 output format after marking", async () => {
  const order: string[] = [];
  const seen: Array<{ url: string; headers: Headers; body: string }> = [];
  const audio = await synthesizeSpeech(
    config,
    "ja-JP",
    "こんにちは",
    () => {
      order.push("mark");
      return Promise.resolve();
    },
    () => {},
    (async (input: RequestInfo | URL, init?: RequestInit) => {
      order.push("fetch");
      seen.push({ url: String(input), headers: new Headers(init?.headers), body: String(init?.body) });
      return new Response(new Uint8Array([1, 2, 3]), { status: 200 });
    }) as typeof fetch,
  );
  assertEquals(order, ["mark", "fetch"]);
  assertEquals(audio.byteLength, 3);
  assertEquals(seen.length, 1);
  const request = seen[0];
  assertEquals(request.url, "https://westeurope.tts.speech.microsoft.com/cognitiveservices/v1");
  assertEquals(request.headers.get("X-Microsoft-OutputFormat"), "audio-24khz-48kbitrate-mono-mp3");
  assertEquals(request.headers.get("Ocp-Apim-Subscription-Key"), "test-azure-key");
  assert(request.body.includes("ja-JP-NanamiNeural"));
});

Deno.test("WAV validation accepts 16 kHz mono PCM up to 30 s only", () => {
  assertAssessableWav(wav(2));
  assertAssessableWav(wav(30));
  assertThrows(() => assertAssessableWav(wav(31)), HttpError);
  assertThrows(() => assertAssessableWav(wav(2, 44_100)), HttpError);
  assertThrows(() => assertAssessableWav(wav(2, 16_000, 2)), HttpError);
  assertThrows(() => assertAssessableWav(new ArrayBuffer(64)), HttpError);
});

Deno.test("assessment header enables prosody only for en-US", () => {
  const decode = (value: string) =>
    JSON.parse(new TextDecoder().decode(Uint8Array.from(atob(value), (c) => c.charCodeAt(0))));
  const english = decode(pronunciationAssessmentHeader("en-US", "Hello there"));
  assertEquals(english.ReferenceText, "Hello there");
  assertEquals(english.GradingSystem, "HundredMark");
  assertEquals(english.Granularity, "Phoneme");
  assertEquals(english.EnableProsodyAssessment, true);
  const spanish = decode(pronunciationAssessmentHeader("es-ES", "¿Qué tal?"));
  assertEquals(spanish.ReferenceText, "¿Qué tal?");
  assertEquals(spanish.EnableProsodyAssessment, undefined);
});

Deno.test("parseAssessment reads nested and flat score shapes", () => {
  const nested = parseAssessment({
    RecognitionStatus: "Success",
    DisplayText: "Hola.",
    NBest: [{
      Display: "Hola.",
      PronunciationAssessment: { AccuracyScore: 91.24, FluencyScore: 80, CompletenessScore: 100 },
      Words: [{ Word: "hola", PronunciationAssessment: { AccuracyScore: 91, ErrorType: "None" } }],
    }],
  });
  assert(nested);
  assertEquals(nested.accuracy, 91.2);
  assertEquals(nested.prosody, null);
  assertEquals(nested.words, [{ word: "hola", accuracy: 91, error_type: "None" }]);

  const flat = parseAssessment({
    RecognitionStatus: "Success",
    NBest: [{ Display: "Hi", AccuracyScore: 50, FluencyScore: 60, CompletenessScore: 70, ProsodyScore: 40, Words: [] }],
  });
  assertEquals(flat?.prosody, 40);
  assertEquals(parseAssessment({ RecognitionStatus: "NoMatch" }), null);
});

Deno.test("assessPronunciation refuses unsupported locales before any fetch", async () => {
  let fetched = false;
  await assertRejects(
    () =>
      assessPronunciation(config, "fil-PH", "Kumusta", wav(1), noop, () => {}, (() => {
        fetched = true;
        return Promise.resolve(new Response("{}"));
      }) as typeof fetch),
    HttpError,
  );
  assertEquals(fetched, false);
});
