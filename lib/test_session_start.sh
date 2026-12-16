#!/usr/bin/env bash
# Tests for hooks-handlers/session-start.sh. Run: bash lib/test_session_start.sh
set -uo pipefail
HOOK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/hooks-handlers/session-start.sh"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

REPO="$WORK/spaced repo"
mkdir -p "$REPO/docs/features" "$REPO/app" "$WORK/home/.claude/skills"
touch "$REPO/app/live.py"
FAILURES=0

message() {
  jq -cn --arg cwd "$1" '{cwd: $cwd}' | HOME="$WORK/home" bash "$HOOK" | jq -r '.hookSpecificOutput.additionalContext // empty'
}

# expect <name> <text the message holds, or "" for no message> <doc body>
expect() {
  local name="$1" expected="$2" actual
  printf '%s\n' "$3" > "$REPO/docs/guide.md"
  actual="$(message "$REPO")"
  if { [ -z "$expected" ] && [ -z "$actual" ]; } || { [ -n "$expected" ] && [[ "$actual" == *"$expected"* ]]; }; then echo "ok   $name"
  else echo "FAIL $name -> expected '${expected:-no message}', got '${actual:-no message}'"; FAILURES=1
  fi
}

expect "a deleted file is named with its doc" "docs/guide.md (app/gone.py)" 'See `app/gone.py`.'
expect "a path with a line number counts" "docs/guide.md (app/gone.py)" 'See `app/gone.py:42`.'
expect "two deleted files in one doc" "docs/guide.md (app/gone.py, app/old.py)" '`app/old.py` and `app/gone.py`, then `app/gone.py` again'
expect "an existing file is fine" "" 'See `app/live.py:3`.'
expect "a path in another repo is ignored" "" 'See `other-repo/src/gone.py`.'
expect "a path outside backticks is ignored" "" 'See app/gone.py.'
expect "a doc without paths is fine" "" 'Plain text.'

touch -t 202001010000 "$REPO/docs/guide.md"
[ -z "$(message "$REPO")" ] && echo "ok   an old doc is fine" || { echo "FAIL an old doc is fine"; FAILURES=1; }

printf 'See `app/gone.py`.\n' > "$REPO/docs/features/plan.md"
[ -z "$(message "$REPO")" ] && echo "ok   subfolders are skipped" || { echo "FAIL subfolders are skipped"; FAILURES=1; }

ln -s "$REPO/docs/features/plan.md" "$REPO/docs/linked.md"
[[ "$(message "$REPO")" == *"docs/linked.md (app/gone.py)"* ]] && echo "ok   a linked doc is checked" || { echo "FAIL a linked doc is checked"; FAILURES=1; }

[ -z "$(message "$WORK")" ] && echo "ok   a folder without docs is fine" || { echo "FAIL a folder without docs is fine"; FAILURES=1; }

echo fork > "$WORK/home/.claude/skills/SHARED-code.md"
both="$(message "$REPO")"
[[ "$both" == *"app/gone.py"*"SHARED-code.md"* ]] && echo "ok   dead paths and a fork are both reported" || { echo "FAIL dead paths and a fork are both reported -> '$both'"; FAILURES=1; }

exit "$FAILURES"
