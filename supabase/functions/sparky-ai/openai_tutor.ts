/**
 * OpenAI-compatible adapter for the Sparky tutor (`converse` action), for
 * example Groq with openai/gpt-oss-120b. Used only when the operator sets
 * SPARKY_CHAT_PROVIDER=openai_compatible; Claude (anthropic.ts) is the default.
 *
 * Same prompt, reply schema and validation as Claude, so the client contract
 * does not depend on the provider. Differences:
 * - Small per-minute token limits are common here, so less history and fewer
 *   known sentences are sent.
 * - Provider error text is never forwarded to clients or logs.
 */

import { HttpError } from "./errors.ts";
import type { ProviderConfig } from "./providers.ts";
import { providerHeaders } from "./providers.ts";
import {
  type ClaudeTurnMessage,
  type LearnerContext,
  normalizeTutorTurn,
  type ProviderFailure,
  renderLearnerContext,
  SPARKY_SYSTEM_PROMPT,
  TUTOR_TURN_SCHEMA,
  type TutorTurn,
} from "./anthropic.ts";

export const MAX_TUTOR_HISTORY_MESSAGES = 8;
export const MAX_TUTOR_HISTORY_CHARACTERS = 4_000;
export const MAX_TUTOR_KNOWN_SENTENCES = 20;
// Reasoning tokens count here too.
const MAX_COMPLETION_TOKENS = 2_500;

/** The newest messages that fit; the learner's latest one always does. */
export function fitMessages(messages: ClaudeTurnMessage[]): ClaudeTurnMessage[] {
  const recent = messages.slice(-MAX_TUTOR_HISTORY_MESSAGES);
  let total = 0;
  let start = recent.length;
  while (start > 0) {
    const length = recent[start - 1].content.length;
    if (start < recent.length && total + length > MAX_TUTOR_HISTORY_CHARACTERS) break;
    total += length;
    start -= 1;
  }
  return recent.slice(start);
}

export type OpenAiTutorOptions = {
  context: LearnerContext;
  messages: ClaudeTurnMessage[];
  provider: ProviderConfig;
  /** Injected fetch for tests. Defaults to the runtime fetch. */
  fetch?: typeof fetch;
  timeoutMs?: number;
  /** Privacy-safe failure hook (status/code only, never provider text). */
  onFailure?: (failure: ProviderFailure) => void;
};

const unavailable = (message = "AI practice is temporarily unavailable.") =>
  new HttpError(503, "ai_provider_unavailable", message);

function failureFor(status: number, onFailure?: (failure: ProviderFailure) => void): HttpError {
  if (status === 401 || status === 403) {
    onFailure?.({ code: "provider_auth_error", upstream_status: status });
    return new HttpError(503, "configuration_error", "AI service is temporarily unavailable.");
  }
  if (status === 404) {
    onFailure?.({ code: "provider_model_not_found", upstream_status: status });
    return new HttpError(503, "configuration_error", "AI service is temporarily unavailable.");
  }
  if (status === 413 || status === 429) {
    onFailure?.({ code: "provider_rate_limited", upstream_status: status });
    return unavailable("Sparky is busy right now. Please try again in a minute.");
  }
  if (status === 400 || status === 422) {
    onFailure?.({ code: "provider_bad_request", upstream_status: status });
    return new HttpError(502, "invalid_ai_response", "AI practice returned an invalid response.");
  }
  onFailure?.({ code: "provider_error", upstream_status: status });
  return unavailable();
}

function isRecord(value: unknown): value is Record<string, unknown> {
  return typeof value === "object" && value !== null && !Array.isArray(value);
}

/**
 * One Sparky turn. Throws HttpError only; the caller owns quota marking
 * (mark the provider submission immediately before calling this).
 */
export async function openAiTutorTurn(options: OpenAiTutorOptions): Promise<TutorTurn> {
  const { provider, onFailure } = options;
  const context: LearnerContext = {
    ...options.context,
    knownSentences: options.context.knownSentences.slice(0, MAX_TUTOR_KNOWN_SENTENCES),
  };
  const isGroq = new URL(provider.baseUrl).hostname === "api.groq.com";
  const isGptOss = provider.model.includes("gpt-oss");
  const invalid = (code = "invalid_provider_response") => {
    onFailure?.({ code });
    return new HttpError(502, "invalid_ai_response", "AI practice returned an invalid response.");
  };

  let response: Response;
  try {
    response = await (options.fetch ?? fetch)(`${provider.baseUrl}/chat/completions`, {
      method: "POST",
      headers: { ...providerHeaders(provider), "Content-Type": "application/json" },
      redirect: "error",
      signal: AbortSignal.timeout(options.timeoutMs ?? 30_000),
      body: JSON.stringify({
        model: provider.model,
        max_completion_tokens: MAX_COMPLETION_TOKENS,
        // "low" missed clear grammar mistakes in the first staging test (German, Portuguese).
        ...(isGptOss ? { reasoning_effort: "medium" } : {}),
        ...(isGroq ? { include_reasoning: false } : {}),
        response_format: {
          type: "json_schema",
          json_schema: { name: "sparky_turn", strict: true, schema: TUTOR_TURN_SCHEMA },
        },
        messages: [
          { role: "system", content: SPARKY_SYSTEM_PROMPT },
          { role: "user", content: renderLearnerContext(context) },
          ...fitMessages(options.messages),
        ],
      }),
    });
  } catch {
    onFailure?.({ code: "network_error" });
    throw unavailable();
  }
  if (!response.ok) {
    await response.body?.cancel().catch(() => {});
    throw failureFor(response.status, onFailure);
  }

  const payload: unknown = await response.json().catch(() => null);
  const choice = isRecord(payload) && Array.isArray(payload.choices) ? payload.choices[0] : null;
  const message = isRecord(choice) ? choice.message : null;
  if (!isRecord(choice) || !isRecord(message)) throw invalid();
  if (typeof message.refusal === "string" && message.refusal) {
    onFailure?.({ code: "provider_refusal" });
    throw new HttpError(
      422,
      "tutor_declined",
      "Sparky can't help with that one. Let's get back to practising!",
    );
  }
  if (choice.finish_reason === "length") throw invalid("provider_max_tokens");
  if (typeof message.content !== "string") throw invalid();

  let parsed: unknown;
  try {
    parsed = JSON.parse(message.content);
  } catch {
    throw invalid();
  }
  const turn = normalizeTutorTurn(parsed, context.register);
  if (!turn) throw invalid();
  return turn;
}
