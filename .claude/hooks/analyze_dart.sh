#!/usr/bin/env bash
# PostToolUse (Edit|Write|MultiEdit): analyzes the changed Dart file and feeds
# problems back to Claude (exit 2) so they are fixed per edit.
file="$(jq -r '.tool_input.file_path // empty')"
case "$file" in *.dart) ;; *) exit 0 ;; esac
[ -f "$file" ] || exit 0
if [ -x "$HOME/development/flutter/bin/dart" ]; then
  DART="$HOME/development/flutter/bin/dart"
else
  DART="$(command -v dart || true)"
fi
[ -n "$DART" ] || exit 0
cd "${CLAUDE_PROJECT_DIR:-$(pwd)}" || exit 0
out="$("$DART" analyze --fatal-infos "$file" 2>&1)" && exit 0
printf 'dart analyze found problems in %s:\n%s\n' "$file" "$out" >&2
exit 2
