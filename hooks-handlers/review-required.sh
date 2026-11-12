#!/usr/bin/env bash
# review-required.sh — PostToolUse hook (HARD enforcement)
#
# Blocks the next Claude turn if a single write produced >= REVIEW_THRESHOLD lines of new
# content. Per ADR 0002 (layered enforcement, HARD level): substantial code changes need
# review before continuing.
#
# Counts only code files (.py, .ts, .tsx, .js, .jsx), and skips edits made while the file's repo is
# resolving a merge. A hook that fires on docs and merge resolutions gets ignored when it matters.
#
# Counts Bash writes too (heredocs, tee, in-place sed). Claude edits through Bash as often as
# through Write/Edit, and those edits used to pass the threshold unseen.
#
# Configurable via $REVIEW_THRESHOLD (default 50). Set to 0 to disable.
# Emits decision:block with a recommendation to run /team-setup:discipline-check.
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

# Only code needs the review: docs, examples and data files don't.
if [ "$tool" != "Bash" ]; then
  case "$file_path" in
    *.py|*.ts|*.tsx|*.js|*.jsx) ;;
    *) exit 0 ;;
  esac
fi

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
  if [ -n "$targets" ]; then
    file_path=$(printf '%s\n' "$targets" | grep -E "\.(py|ts|tsx|js|jsx)$" | head -1 || true)
  else
    # No redirect: the target is the path handed to sed -i, open() or Path().
    file_path=$(printf '%s' "$command_text" \
      | grep -oE "(sed -i[^|;&]*[[:space:]]|(open|Path)\(['\"])[A-Za-z0-9_./-]+\.(py|ts|tsx|js|jsx)" \
      | grep -oE "[A-Za-z0-9_./-]+\.(py|ts|tsx|js|jsx)$" \
      | head -1 || true)
  fi
  [ -z "$file_path" ] && exit 0
fi

# Resolving a merge rewrites lines both branches already had reviewed.
case "$file_path" in
  /*) file_dir=$(dirname "$file_path") ;;
  *) file_dir=$(dirname "$session_cwd/$file_path") ;;
esac
[ -d "$file_dir" ] || file_dir=$session_cwd
git_dir=$(git -C "$file_dir" rev-parse --absolute-git-dir 2>/dev/null || true)
[ -n "$git_dir" ] && [ -f "$git_dir/MERGE_HEAD" ] && exit 0

line_count=$(printf '%s' "$content" | awk 'END{print NR}')

if [ "$line_count" -ge "$threshold" ]; then
  cat <<EOF
{
  "decision": "block",
  "reason": "Substantial change to $file_path: $line_count lines. Per ADR 0002 (layered enforcement, HARD level), run /team-setup:discipline-check (or invoke the code-reviewer agent) before continuing. To disable: set REVIEW_THRESHOLD=0. To relax: raise the threshold."
}
EOF
fi

exit 0
