#!/bin/bash
# Stop hook (owner, 2026-12-22): Claude cannot end a turn while the analyzer or
# the fast tests fail. Runs only when Dart code or tests have uncommitted
# changes, so chat-only turns stay quick. Exit 2 sends the failure back to Claude.
input=$(cat)
# A second stop in a row after a block: let it through, so the hook never loops.
if printf '%s' "$input" | grep -q '"stop_hook_active"[[:space:]]*:[[:space:]]*true'; then
  exit 0
fi

cd "${CLAUDE_PROJECT_DIR:-.}" || exit 0
changed=$(git status --porcelain -- lib test pubspec.yaml 2>/dev/null)
[ -z "$changed" ] && exit 0

export PATH="$HOME/development/flutter/bin:$PATH"
command -v flutter >/dev/null 2>&1 || exit 0

if ! out=$(flutter analyze 2>&1); then
  printf 'Stop check: flutter analyze failed. Fix it before finishing.\n%s\n' "$(printf '%s' "$out" | tail -25)" >&2
  exit 2
fi
if ! out=$(flutter test test/engine test/core test/data test/app 2>&1); then
  printf 'Stop check: fast tests failed. Fix them before finishing.\n%s\n' "$(printf '%s' "$out" | tail -40)" >&2
  exit 2
fi
exit 0
