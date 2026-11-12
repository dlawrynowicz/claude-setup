#!/usr/bin/env bash
# Tests for hooks-handlers/review-required.sh. Run: bash lib/test_review_required.sh
set -uo pipefail
HOOK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/hooks-handlers/review-required.sh"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

git -C "$WORK" init -q clean_repo
git -C "$WORK" init -q merging_repo
touch "$(git -C "$WORK/merging_repo" rev-parse --absolute-git-dir)/MERGE_HEAD"

LINES=$(seq 1 60 | sed 's/^/x = /')
FAILURES=0

event() {
  local tool="$1" path="$2" cwd="$3"
  jq -cn --arg tool "$tool" --arg path "$path" --arg cwd "$cwd" --arg body "$LINES" \
    '{tool_name: $tool, cwd: $cwd, tool_input: {file_path: $path, content: $body, new_string: $body}}'
}

expect() {
  local name="$1" expected="$2" input="$3" actual
  if printf '%s' "$input" | bash "$HOOK" | grep -q '"decision": "block"'; then actual=block; else actual=pass; fi
  if [ "$actual" = "$expected" ]; then echo "ok   $name -> $expected"
  else echo "FAIL $name -> expected $expected, got $actual"; FAILURES=1
  fi
}

expect "60-line Python write" block "$(event Write "$WORK/clean_repo/app.py" "$WORK/clean_repo")"
expect "60-line Python edit" block "$(event Edit "$WORK/clean_repo/app.py" "$WORK/clean_repo")"
expect "60-line Markdown write" pass "$(event Write "$WORK/clean_repo/SKILL.md" "$WORK/clean_repo")"
expect "60-line JSON write" pass "$(event Write "$WORK/clean_repo/data.json" "$WORK/clean_repo")"
expect "60-line Python edit while resolving a merge" pass "$(event Edit "$WORK/merging_repo/app.py" "$WORK/merging_repo")"

exit "$FAILURES"
