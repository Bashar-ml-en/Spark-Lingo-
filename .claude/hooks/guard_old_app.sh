#!/usr/bin/env bash
# PreToolUse (Read|Grep|Glob): opening the old JS app is how copying starts.
# The new Flutter app is built from docs/SPEC.md, never from app/*.js, so the
# owner is asked each time the old app's code or course files are opened.
input="$(cat)"
target="$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.path // .tool_input.pattern // empty')"
[ -z "$target" ] && exit 0
root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
rel="${target#"$root"/}"
case "$rel" in
  app/*|app|content/[a-z][a-z].json|content/pairs*|content/words*|content/letters*)
    jq -n --arg r "This opens the old JS app ($rel). The new app is built from the research and docs/SPEC.md, not by copying the old one. Approve only if the owner asked to look at the old app." \
      '{hookSpecificOutput:{hookEventName:"PreToolUse",permissionDecision:"ask",permissionDecisionReason:$r}}' ;;
esac
exit 0
