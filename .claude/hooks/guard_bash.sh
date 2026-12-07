#!/usr/bin/env bash
# PreToolUse (Bash): a Flutter web build must bundle CanvasKit locally and must
# never write to build/web (the tracked JS build).
cmd="$(jq -r '.tool_input.command // empty')"
case "$cmd" in
  *"flutter build web"*) ;;
  *) exit 0 ;;
esac
reason=""
case "$cmd" in *--no-web-resources-cdn*) ;; *) reason="it lacks --no-web-resources-cdn (CanvasKit would load from gstatic)" ;; esac
if ! printf '%s' "$cmd" | grep -Eq -- '(-o|--output)[ =]+build/flutter_web'; then
  reason="${reason:+$reason; }it does not write to build/flutter_web (the default build/web holds the tracked JS build)"
fi
if [ -n "$reason" ]; then
  echo "Blocked by .claude/hooks/guard_bash.sh: $reason. Use scripts/build_flutter_web.sh." >&2
  exit 2
fi
exit 0
