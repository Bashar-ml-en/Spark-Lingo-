/**
 * Unit tests for the OpenAI-compatible tutor adapter (no network).
 *   deno test --node-modules-dir=none --allow-env supabase/functions/sparky-ai/openai_tutor_test.ts
 */

import { assert, assertEquals, assertRejects } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { HttpError } from "./errors.ts";
import { type LearnerContext, SPARKY_SYSTEM_PROMPT, TUTOR_TURN_SCHEMA } from "./anthropic.ts";
import { fitMessages, MAX_TUTOR_HISTORY_CHARACTERS, openAiTutorTurn } from "./openai_tutor.ts";
import { type ProviderConfig, resolveConverseProvider } from "./providers.ts";

const context: LearnerContext = {
  locale: "es-ES",
  mode: "free_chat",
  scenario: null,
  register: "casual",
  dialect: null,
  level: null,
  focusAreas: [],
  knownSentences: Array.from({ length: 40 }, (_, i) => `frase ${i}`),
};
const provider: ProviderConfig = {
  kind: "openai_compatible",
  baseUrl: "https://api.groq.com/openai/v1",
  apiKey: "test-key",
  model: "openai/gpt-oss-120b",
};
const good = { reply: "¡Hola! ¿Qué tal?", register: "casual", correction: null, new_word: null, suggestions: ["Bien."] };
const completion = (content: unknown, extra: Record<string, unknown> = {}) =>
  new Response(JSON.stringify({ choices: [{ finish_reason: "stop", message: { role: "assistant", content }, ...extra }] }));

function turn(respond: () => Response | Promise<Response>, override: Partial<ProviderConfig> = {}) {
  const calls: { url: string; init: RequestInit }[] = [];
  const failures: (string | undefined)[] = [];
  const result = openAiTutorTurn({
    context,
    messages: [{ role: "assistant", content: "¡Hola!" }, { role: "user", content: "Hola, yo es Ana" }],
    provider: { ...provider, ...override },
    fetch: ((url: string, init: RequestInit) => {
      calls.push({ url, init });
      return Promise.resolve(respond());
    }) as unknown as typeof fetch,
    onFailure: (failure) => failures.push(failure.code),
  });
  return { result, calls, failures };
}

Deno.test("sends the pinned model, strict schema, shared prompt and a bounded context", async () => {
  const { result, calls } = turn(() => completion(JSON.stringify(good)));
  assertEquals(await result, good as Awaited<typeof result>);
  assertEquals(calls.length, 1);
  assertEquals(calls[0].url, "https://api.groq.com/openai/v1/chat/completions");
  assertEquals((calls[0].init.headers as Record<string, string>).Authorization, "Bearer test-key");
  const body = JSON.parse(String(calls[0].init.body));
  assertEquals(body.model, "openai/gpt-oss-120b");
  assertEquals(body.response_format.json_schema.strict, true);
  assertEquals(body.response_format.json_schema.schema, JSON.parse(JSON.stringify(TUTOR_TURN_SCHEMA)));
  assertEquals(body.reasoning_effort, "medium");
  assertEquals(body.include_reasoning, false);
  assertEquals(body.messages[0], { role: "system", content: SPARKY_SYSTEM_PROMPT });
  assertEquals(body.messages.at(-1), { role: "user", content: "Hola, yo es Ana" });
  assertEquals(body.messages[1].content.match(/- frase/g).length, 20);
});

Deno.test("provider-specific fields are not sent to other servers", async () => {
  const { result, calls } = turn(() => completion(JSON.stringify(good)), { baseUrl: "https://llm.example/v1", model: "other" });
  await result;
  const body = JSON.parse(String(calls[0].init.body));
  assert(!("reasoning_effort" in body) && !("include_reasoning" in body));
});

Deno.test("history keeps the newest messages and always the latest one", () => {
  const long = Array.from({ length: 20 }, (_, i) => ({ role: i % 2 ? "assistant" as const : "user" as const, content: `${i}`.padEnd(900, "x") }));
  const fitted = fitMessages(long);
  assertEquals(fitted.at(-1), long.at(-1));
  assert(fitted.reduce((n, m) => n + m.content.length, 0) <= MAX_TUTOR_HISTORY_CHARACTERS);
  const huge = { role: "user" as const, content: "y".repeat(9_000) };
  assertEquals(fitMessages([long[0], huge]), [huge]);
});

Deno.test("upstream failures become public-safe errors and never leak provider text", async () => {
  for (
    const [status, code, publicStatus, failure] of [
      [401, "configuration_error", 503, "provider_auth_error"],
      [404, "configuration_error", 503, "provider_model_not_found"],
      [413, "ai_provider_unavailable", 503, "provider_rate_limited"],
      [429, "ai_provider_unavailable", 503, "provider_rate_limited"],
      [400, "invalid_ai_response", 502, "provider_bad_request"],
      [500, "ai_provider_unavailable", 503, "provider_error"],
    ] as const
  ) {
    const { result, failures } = turn(() => new Response('{"error":{"message":"SECRET DETAIL"}}', { status }));
    const error = await assertRejects(() => result, HttpError);
    assertEquals([error.code, error.status], [code, publicStatus]);
    assert(!error.publicMessage.includes("SECRET"));
    assertEquals(failures, [failure]);
  }
  const network = turn(() => Promise.reject(new TypeError("SECRET HOST")));
  const error = await assertRejects(() => network.result, HttpError);
  assertEquals(error.code, "ai_provider_unavailable");
});

Deno.test("cut-off, refused and malformed replies fail the turn", async () => {
  assertEquals((await assertRejects(() => turn(() => completion("{", { finish_reason: "length" })).result, HttpError)).code, "invalid_ai_response");
  assertEquals((await assertRejects(() => turn(() => completion("not json")).result, HttpError)).code, "invalid_ai_response");
  assertEquals((await assertRejects(() => turn(() => completion(JSON.stringify({ ...good, reply: "" }))).result, HttpError)).code, "invalid_ai_response");
  assertEquals((await assertRejects(() => turn(() => new Response("{}")).result, HttpError)).code, "invalid_ai_response");
  const refused = turn(() => completion(null, { message: { role: "assistant", content: null, refusal: "no" } }));
  assertEquals((await assertRejects(() => refused.result, HttpError)).code, "tutor_declined");
});

Deno.test("SPARKY_CHAT_PROVIDER is explicit: Claude by default, unknown names fail closed", async () => {
  const names = ["SPARKY_CHAT_PROVIDER", "AI_PROVIDER", "AI_PROVIDER_BASE_URL", "AI_PROVIDER_API_KEY", "AI_PROVIDER_CHAT_MODEL", "ANTHROPIC_API_KEY", "ANTHROPIC_CHAT_MODEL"];
  const set = (values: Record<string, string>) => {
    names.forEach((name) => Deno.env.delete(name));
    Object.entries(values).forEach(([name, value]) => Deno.env.set(name, value));
  };
  const groq = { AI_PROVIDER: "openai_compatible", AI_PROVIDER_BASE_URL: "https://api.groq.com/openai/v1", AI_PROVIDER_API_KEY: "k", AI_PROVIDER_CHAT_MODEL: "openai/gpt-oss-120b" };
  try {
    set({ ...groq, SPARKY_CHAT_PROVIDER: "openai_compatible" });
    assertEquals(resolveConverseProvider().kind, "openai_compatible");
    // Having a key for another provider never selects it silently.
    set(groq);
    assertEquals((await assertRejects(() => Promise.resolve().then(resolveConverseProvider), HttpError)).code, "configuration_error");
    set({ ...groq, ANTHROPIC_API_KEY: "a", ANTHROPIC_CHAT_MODEL: "claude-opus-5-5" });
    assertEquals(resolveConverseProvider().kind, "anthropic");
    set({ ...groq, SPARKY_CHAT_PROVIDER: "other" });
    assertEquals((await assertRejects(() => Promise.resolve().then(resolveConverseProvider), HttpError)).code, "configuration_error");
  } finally {
    names.forEach((name) => Deno.env.delete(name));
  }
});
