#!/usr/bin/env bash
# PreToolUse (Edit|Write|MultiEdit|NotebookEdit): protects files that only scripts
# or people may change. Exit 2 blocks the edit and tells Claude why.
input="$(cat)"
file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_input.notebook_path // empty')"
[ -z "$file" ] && exit 0
root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
rel="${file#"$root"/}"
base="$(basename "$file")"

block() { echo "Blocked by .claude/hooks/guard_edit.sh: $1" >&2; exit 2; }

case "$rel" in
  build/web/*) block "build/web holds the tracked JS web build. Build Flutter web with scripts/build_flutter_web.sh (writes build/flutter_web)." ;;
esac
case "$base" in
  .env|.env.*|key.properties|*.jks|*.keystore|google-services.json|GoogleService-Info.plist)
    block "$base can hold secrets. The owner edits it by hand." ;;
esac
exit 0
