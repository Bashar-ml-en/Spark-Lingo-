/**
 * Unit tests for the Claude adapter (anthropic.ts).
 *
 * Run locally:
 *   deno test --allow-env --allow-read supabase/functions/sparky-ai/anthropic_test.ts
 *
 * No network: a mock fetch is injected into the Anthropic SDK client and
 * captures the outgoing request so the request contract (pinned model,
 * cached system prompt, structured-output schema, effort, refusal fallback)
 * and the stop_reason handling can be asserted.
 */

import { assert, assertEquals, assertRejects } from "https://deno.land/std@0.224.0/assert/mod.ts";
import { HttpError } from "./errors.ts";
import { resolveAnthropicChatProvider } from "./providers.ts";
import {
  claudeTurn,
  type LearnerContext,
  normalizeTutorTurn,
  SPARKY_SYSTEM_PROMPT,
  TUTOR_TURN_SCHEMA,
} from "./anthropic.ts";
import { ERROR_CLASSES } from "./error_patterns.ts";

type Captured = { url: string; body: Record<string, unknown>; headers: Headers };

const context: LearnerContext = {
  locale: "es-ES",
  mode: "roleplay",
  scenario: "cafe",
  register: "formal",
  dialect: null,
  level: "A2",
  focusAreas: ["grammar_accuracy"],
  knownSentences: ["Quiero un café, por favor.", "¿Cuánto cuesta?"],
};

const goodTurn = {
  reply: "¡Claro! ¿Lo quiere con leche?",
  register: "formal",
  correction: {
    said: "Yo quiero una café",
    natural: "Quiero un café",
    why: "Café is masculine, so it takes 'un'.",
    error_class: "grammar_accuracy",
  },
  new_word: { word: "leche", gloss: "milk" },
  suggestions: ["Sí, con leche.", "No, gracias.", "¿Tiene leche de avena?", "extra"],
};

function anthropicMessage(
  model: string,
  stopReason: string,
  content: unknown[],
): Record<string, unknown> {
  return {
    id: "msg_test",
    type: "message",
    role: "assistant",
    model,
    content,
    stop_reason: stopReason,
    stop_sequence: null,
    stop_details: stopReason === "refusal"
      ? { type: "refusal", category: null, explanation: null }
      : null,
    usage: { input_tokens: 10, output_tokens: 10 },
  };
}

function mockFetch(
  captured: Captured[],
  respond: (body: Record<string, unknown>) => Response,
): typeof fetch {
  return (async (input: RequestInfo | URL, init?: RequestInit) => {
    const url = input instanceof Request ? input.url : String(input);
    const rawBody = init?.body ?? (input instanceof Request ? await input.text() : "");
    const body = JSON.parse(typeof rawBody === "string" ? rawBody : new TextDecoder().decode(rawBody as Uint8Array));
    const headers = new Headers(init?.headers ?? (input instanceof Request ? input.headers : undefined));
    captured.push({ url, body, headers });
    return respond(body);
  }) as typeof fetch;
}

function jsonReply(payload: unknown, status = 200): Response {
  return new Response(JSON.stringify(payload), {
    status,
    headers: { "content-type": "application/json", "request-id": "req_test" },
  });
}

function withModelEnv(): { apiKey: string; model: string } {
  Deno.env.set("ANTHROPIC_API_KEY", "test-anthropic-key");
  Deno.env.set("ANTHROPIC_CHAT_MODEL", "claude-opus-5-5");
  const provider = resolveAnthropicChatProvider();
  Deno.env.delete("ANTHROPIC_API_KEY");
  Deno.env.delete("ANTHROPIC_CHAT_MODEL");
  return provider;
}

Deno.test("claudeTurn sends the pinned model, cached system prompt, schema and effort", async () => {
  const provider = withModelEnv();
  const captured: Captured[] = [];
  const turn = await claudeTurn({
    context,
    messages: [{ role: "user", content: "Yo quiero una café" }],
    model: provider.model,
    apiKey: provider.apiKey,
    maxRetries: 0,
    fetch: mockFetch(captured, (body) =>
      jsonReply(anthropicMessage(String(body.model), "end_turn", [
        { type: "text", text: JSON.stringify(goodTurn) },
      ]))),
  });

  assertEquals(captured.length, 1);
  const { body, url, headers } = captured[0];
  assert(url.endsWith("/v1/messages") || url.includes("/v1/messages?"), url);
  assertEquals(body.model, "claude-opus-5-5");
  // The SDK sends the key as x-api-key or as an Authorization bearer
  // depending on version; either way it must be the configured key.
  assert(
    headers.get("x-api-key") === "test-anthropic-key" ||
      (headers.get("authorization") ?? "").endsWith("test-anthropic-key"),
  );
  assert((headers.get("anthropic-beta") ?? "").includes("server-side-fallback-2026-07-01"));
  assertEquals(body.fallbacks, "default");

  const system = body.system as Array<Record<string, unknown>>;
  assertEquals(system.length, 1);
  assertEquals(system[0].text, SPARKY_SYSTEM_PROMPT);
  assertEquals(system[0].cache_control, { type: "ephemeral" });

  const outputConfig = body.output_config as Record<string, unknown>;
  assertEquals(outputConfig.effort, "low");
  assertEquals(outputConfig.format, { type: "json_schema", schema: JSON.parse(JSON.stringify(TUTOR_TURN_SCHEMA)) });

  // Learner context is the FIRST block of the first user message, not system.
  const messages = body.messages as Array<{ role: string; content: Array<{ type: string; text: string }> }>;
  assertEquals(messages[0].role, "user");
  assert(messages[0].content[0].text.startsWith("<learner_context>"));
  assert(messages[0].content[0].text.includes("Quiero un café, por favor."));
  assertEquals(messages[0].content[1].text, "Yo quiero una café");
  assert(!SPARKY_SYSTEM_PROMPT.includes("Quiero un café"));

  assertEquals(turn.reply, goodTurn.reply);
  assertEquals(turn.register, "formal");
  assertEquals(turn.correction?.error_class, "grammar_accuracy");
  assertEquals(turn.new_word, { word: "leche", gloss: "milk" });
  assertEquals(turn.suggestions.length, 3);
});

Deno.test("schema error_class enum is exactly ERROR_CLASSES", () => {
  const correction = TUTOR_TURN_SCHEMA.properties.correction.anyOf[1];
  assertEquals([...correction.properties.error_class.enum], [...ERROR_CLASSES]);
});

Deno.test("assistant-first history gets a context-only user turn in front", async () => {
  const captured: Captured[] = [];
  await claudeTurn({
    context,
    messages: [
      { role: "assistant", content: "¡Hola! ¿Qué desea?" },
      { role: "user", content: "Un café, por favor." },
    ],
    model: "claude-opus-5-5",
    apiKey: "k",
    maxRetries: 0,
    fetch: mockFetch(captured, (body) =>
      jsonReply(anthropicMessage(String(body.model), "end_turn", [
        { type: "text", text: JSON.stringify({ ...goodTurn, correction: null }) },
      ]))),
  });
  const messages = captured[0].body.messages as Array<{ role: string; content: unknown }>;
  assertEquals(messages.map((m) => m.role), ["user", "assistant", "user"]);
});

Deno.test("refusal becomes a friendly 422 without reading content", async () => {
  const failures: Array<{ code?: string }> = [];
  const error = await assertRejects(
    () =>
      claudeTurn({
        context,
        messages: [{ role: "user", content: "hola" }],
        model: "claude-opus-5-5",
        apiKey: "k",
        maxRetries: 0,
        onFailure: (failure) => failures.push(failure),
        fetch: mockFetch([], (body) => jsonReply(anthropicMessage(String(body.model), "refusal", []))),
      }),
    HttpError,
  );
  assertEquals(error.status, 422);
  assertEquals(error.code, "tutor_declined");
  assertEquals(failures[0].code, "provider_refusal");
});

Deno.test("max_tokens stop reason is an incomplete-response 502", async () => {
  const error = await assertRejects(
    () =>
      claudeTurn({
        context,
        messages: [{ role: "user", content: "hola" }],
        model: "claude-opus-5-5",
        apiKey: "k",
        maxRetries: 0,
        fetch: mockFetch([], (body) =>
          jsonReply(anthropicMessage(String(body.model), "max_tokens", [
            { type: "text", text: '{"reply":"Hol' },
          ]))),
      }),
    HttpError,
  );
  assertEquals(error.status, 502);
  assertEquals(error.code, "invalid_ai_response");
});

Deno.test("typed SDK errors map to public-safe HttpErrors", async () => {
  const rateLimited = await assertRejects(
    () =>
      claudeTurn({
        context,
        messages: [{ role: "user", content: "hola" }],
        model: "claude-opus-5-5",
        apiKey: "k",
        maxRetries: 0,
        fetch: mockFetch([], () =>
          jsonReply({ type: "error", error: { type: "rate_limit_error", message: "secret detail" } }, 429)),
      }),
    HttpError,
  );
  assertEquals(rateLimited.status, 503);
  assertEquals(rateLimited.code, "ai_provider_unavailable");
  assert(!rateLimited.publicMessage.includes("secret detail"));

  const unauthorized = await assertRejects(
    () =>
      claudeTurn({
        context,
        messages: [{ role: "user", content: "hola" }],
        model: "claude-opus-5-5",
        apiKey: "k",
        maxRetries: 0,
        fetch: mockFetch([], () =>
          jsonReply({ type: "error", error: { type: "authentication_error", message: "bad key" } }, 401)),
      }),
    HttpError,
  );
  assertEquals(unauthorized.status, 503);
  assertEquals(unauthorized.code, "configuration_error");
});

Deno.test("non-JSON text is an invalid response", async () => {
  const error = await assertRejects(
    () =>
      claudeTurn({
        context,
        messages: [{ role: "user", content: "hola" }],
        model: "claude-opus-5-5",
        apiKey: "k",
        maxRetries: 0,
        fetch: mockFetch([], (body) =>
          jsonReply(anthropicMessage(String(body.model), "end_turn", [{ type: "text", text: "not json" }]))),
      }),
    HttpError,
  );
  assertEquals(error.code, "invalid_ai_response");
});

Deno.test("normalizeTutorTurn drops unknown error classes and caps suggestions", () => {
  const turn = normalizeTutorTurn(
    {
      ...goodTurn,
      register: "shouty",
      correction: { ...goodTurn.correction, error_class: "made_up" },
      new_word: { word: "", gloss: "x" },
      suggestions: ["a", "a", "b", "c", "d"],
    },
    "casual",
  );
  assert(turn);
  assertEquals(turn.register, "casual");
  assertEquals(turn.correction, null);
  assertEquals(turn.new_word, null);
  assertEquals(turn.suggestions, ["a", "b", "c"]);
  assertEquals(normalizeTutorTurn({ reply: "   " }, "casual"), null);
});
