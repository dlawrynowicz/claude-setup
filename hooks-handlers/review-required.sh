#!/usr/bin/env bash
# review-required.sh — PostToolUse hook (HARD enforcement)
#
# Tells Claude a review is due when a single write adds >= REVIEW_THRESHOLD lines of code.
#
# Counts only code files (.py, .ts, .tsx, .js, .jsx) that belong to a repo. Skips:
# - scratch files outside any repo
# - helper scripts under docs/ and .planning/
# - edits made while the repo is resolving a merge
#
# Counts Bash writes too (heredocs, tee, in-place sed). Claude edits through Bash as often as
# through Write/Edit, and those edits used to pass the threshold unseen.
#
# Configurable via $REVIEW_THRESHOLD (default 50). Set to 0 to disable.
# Emits decision:block asking for a review-pr run in a fresh subagent.
# Reads stdin JSON (PostToolUse event); writes JSON directive on stdout if blocking.

set -euo pipefail

threshold=${REVIEW_THRESHOLD:-50}
[ "$threshold" -le 0 ] && exit 0

input=$(cat)

tool=$(echo "$input" | grep -oE '"tool_name":"[^"]+"' | head -1 | cut -d'"' -f4)
case "$tool" in
  Write|Edit|Bash) ;;
  *) exit 0 ;;
esac

# Get new content + file path. Prefer jq when available; fall back to crude grep.
if command -v jq >/dev/null 2>&1; then
  content=$(echo "$input" | jq -r '.tool_input.content // .tool_input.new_string // empty')
  file_path=$(echo "$input" | jq -r '.tool_input.file_path // "(unknown)"')
  command_text=$(echo "$input" | jq -r '.tool_input.command // empty')
  session_cwd=$(echo "$input" | jq -r '.cwd // empty')
else
  content=$(echo "$input" | grep -oE '"(content|new_string)":"[^"]*"' | head -1 | cut -d'"' -f4)
  file_path=$(echo "$input" | grep -oE '"file_path":"[^"]+"' | head -1 | cut -d'"' -f4)
  file_path=${file_path:-"(unknown)"}
  command_text=$(echo "$input" | grep -oE '"command":"[^"]*"' | head -1 | cut -d'"' -f4)
  session_cwd=$(echo "$input" | grep -oE '"cwd":"[^"]+"' | head -1 | cut -d'"' -f4)
fi
session_cwd=${session_cwd:-$PWD}

# Where a relative path in a Bash command starts: the session folder, moved by each cd before the write.
write_dir() {
  local before="${command_text%%"$1"*}" dir="$session_cwd" step
  while IFS= read -r step; do
    step=$(printf '%s' "$step" | sed -E "s/^[;&|(]?[[:space:]]*cd[[:space:]]+//; s/^[\"']//; s/[\"']$//")
    case "$step" in
      "~"*) dir="$HOME${step#\~}" ;;
      /*) dir=$step ;;
      *) dir="$dir/$step" ;;
    esac
  done < <(printf '%s\n' "$before" \
    | grep -oE "(^|[;&|(])[[:space:]]*cd[[:space:]]+(\"[^\"]+\"|'[^']+'|[^\"';&|()[:space:]]+)" || true)
  printf '%s' "$dir"
}

# True for a code file in a repo, outside docs/ and .planning/, when no merge is being resolved.
needs_review() {
  local path="$1" dir git_dir
  case "$path" in
    *.py|*.ts|*.tsx|*.js|*.jsx) ;;
    *) return 1 ;;
  esac
  case "$path" in
    /*) ;;
    *) path="$(write_dir "$path")/$path" ;;
  esac
  dir=$(dirname "$path")
  [ -d "$dir" ] || dir=$session_cwd
  git_dir=$(git -C "$dir" rev-parse --absolute-git-dir 2>/dev/null) || return 1
  case "$(git -C "$dir" rev-parse --show-prefix)" in
    docs/*|.planning/*) return 1 ;;
  esac
  [ ! -f "$git_dir/MERGE_HEAD" ]
}

targets=$file_path
# A Bash write carries its payload in the command itself, so the command is what gets counted.
if [ "$tool" = "Bash" ]; then
  case "$command_text" in
    *">"*|*"tee "*|*"sed -i"*|*".write("*|*"writeFileSync"*|*"'w'"*|*'"w"'*) ;;
    *) exit 0 ;;
  esac
  content=$command_text
  # The write target is what follows the redirect or tee, not the first path the command
  # mentions - a heredoc writing docs can name code files in its prose.
  # A shell redirect, not an arrow in code (`=>`, `->`).
  targets=$(printf '%s' "$command_text" \
    | grep -oE "(^|[^=<>-])(>>?|tee( -a)?)[[:space:]]*[A-Za-z0-9_./-]+" \
    | sed -E 's/^.?(>>?|tee( -a)?)[[:space:]]*//' || true)
  if [ -z "$targets" ]; then
    # No redirect: the target is the path handed to sed -i, open() or Path().
    targets=$(printf '%s' "$command_text" \
      | grep -oE "(sed -i[^|;&]*[[:space:]]|(open|Path)\(['\"])[A-Za-z0-9_./-]+\.(py|ts|tsx|js|jsx)" \
      | grep -oE "[A-Za-z0-9_./-]+\.(py|ts|tsx|js|jsx)$" || true)
  fi
fi

file_path=""
while IFS= read -r target; do
  if needs_review "$target"; then file_path=$target; break; fi
done <<< "$targets"
[ -z "$file_path" ] && exit 0

line_count=$(printf '%s' "$content" | awk 'END{print NR}')

if [ "$line_count" -ge "$threshold" ]; then
  cat <<EOF
{
  "decision": "block",
  "reason": "Review due: $file_path got $line_count new lines. Finish the change, then before handing it over start a fresh general-purpose subagent that runs team-setup:review-pr on our local diff as the reviewer. One review covers the whole change. To disable: set REVIEW_THRESHOLD=0."
}
EOF
fi

exit 0
