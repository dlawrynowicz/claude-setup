#!/usr/bin/env bash
# Tests for hooks-handlers/review-required.sh. Run: bash lib/test_review_required.sh
set -uo pipefail
HOOK="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/hooks-handlers/review-required.sh"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

git -C "$WORK" init -q clean_repo
git -C "$WORK" init -q merging_repo
git -C "$WORK" init -q "spaced repo"
git -C "$WORK" init -q "abcd repo"
touch "$(git -C "$WORK/merging_repo" rev-parse --absolute-git-dir)/MERGE_HEAD"
mkdir -p "$WORK/scratch" "$WORK/clean_repo/src" "$WORK/clean_repo/docs/qa" "$WORK/clean_repo/.planning/reviews"

LINES=$(seq 1 60 | sed 's/^/x = /')
FAILURES=0

event() {
  local tool="$1" path="$2" cwd="$3"
  jq -cn --arg tool "$tool" --arg path "$path" --arg cwd "$cwd" --arg body "$LINES" \
    '{tool_name: $tool, cwd: $cwd, tool_input: {file_path: $path, content: $body, new_string: $body}}'
}

bash_event() {
  local command="$1" cwd="$2"
  jq -cn --arg command "$command" --arg cwd "$cwd" '{tool_name: "Bash", cwd: $cwd, tool_input: {command: $command}}'
}

heredoc() {
  printf "cat > %s <<'EOF'\n%s\nEOF" "$1" "$LINES"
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
expect "scratch file outside any repo" pass "$(event Write "$WORK/scratch/mine.py" "$WORK/clean_repo")"
expect "QA helper under docs/" pass "$(event Write "$WORK/clean_repo/docs/qa/helpers.py" "$WORK/clean_repo")"
expect "review helper under .planning/" pass "$(event Write "$WORK/clean_repo/.planning/reviews/helpers.py" "$WORK/clean_repo")"
expect "heredoc into the repo" block "$(bash_event "$(heredoc src/app.py)" "$WORK/clean_repo")"
expect "heredoc after cd to scratch" pass "$(bash_event "cd $WORK/scratch && $(heredoc mine.py)" "$WORK/clean_repo")"
expect "heredoc after mkdir and cd to scratch" pass "$(bash_event "mkdir -p $WORK/scratch && cd \"$WORK/scratch\" && $(heredoc mine.py)" "$WORK/clean_repo")"
expect "heredoc after cd to a repo folder" block "$(bash_event "cd src && $(heredoc app.py)" "$WORK/clean_repo")"
expect "heredoc after cd to the repo from elsewhere" block "$(bash_event "cd $WORK/clean_repo && $(heredoc src/app.py)" "$WORK/scratch")"

expect "cd to the repo on a later line" block "$(bash_event "set -e
cd $WORK/clean_repo
$(heredoc src/app.py)" "$WORK/scratch")"
expect "cd to scratch on a later line" pass "$(bash_event "# build the report
cd $WORK/scratch
$(heredoc mine.py)" "$WORK/clean_repo")"
expect "cd to a quoted path with a space" block "$(bash_event "cd \"$WORK/spaced repo\" && $(heredoc app.py)" "$WORK/scratch")"
expect "cd to a folder name containing cd and a space" block "$(bash_event "cd \"$WORK/abcd repo\" && $(heredoc app.py)" "$WORK/scratch")"
expect "cd to scratch in a subshell" pass "$(bash_event "(cd $WORK/scratch && $(heredoc mine.py)
)" "$WORK/clean_repo")"
expect "two cds in a row" block "$(bash_event "cd $WORK && cd clean_repo && $(heredoc src/app.py)" "$WORK/scratch")"
expect "cd to a folder we can't read from the command" block "$(bash_event "cd \$TARGET && $(heredoc app.py)" "$WORK/clean_repo")"
expect "scratch file, then a repo file" block "$(bash_event "$(heredoc "$WORK/scratch/a.py")
$(heredoc src/app.py)" "$WORK/clean_repo")"
expect "two scratch files" pass "$(bash_event "$(heredoc "$WORK/scratch/a.py")
$(heredoc "$WORK/scratch/b.py")" "$WORK/clean_repo")"
expect "code under a nested docs folder" block "$(event Write "$WORK/clean_repo/static/docs/app.py" "$WORK/clean_repo")"

exit "$FAILURES"
