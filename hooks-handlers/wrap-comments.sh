#!/usr/bin/env bash
# wrap-comments.sh — PostToolUse hook (SOFT enforcement)
#
# Rewraps comments and docstrings in a file Claude just wrote so every line ends at a clause
# boundary, per skills/SHARED-code.md "Comments and docstrings". Handles Python, TypeScript and
# JavaScript.
#
# Runs silently and never blocks: it rewrites the file the way `ruff --fix` does. The rule is
# purely mechanical, so applying it beats reporting it.
#
# Only comments next to lines that differ from git HEAD are touched, so editing one function
# never reflows comments elsewhere in the file.
#
# Width comes from the repo's ruff line-length (pyproject.toml), else 99; $WRAP_COMMENTS_WIDTH
# overrides it. Set $WRAP_COMMENTS_OFF=1 to disable.
# Reads stdin JSON (PostToolUse event).

set -euo pipefail

[ "${WRAP_COMMENTS_OFF:-0}" = "1" ] && exit 0

input=$(cat)

if command -v jq >/dev/null 2>&1; then
  tool=$(echo "$input" | jq -r '.tool_name // empty')
  file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
  command_text=$(echo "$input" | jq -r '.tool_input.command // empty')
else
  tool=$(echo "$input" | grep -oE '"tool_name": ?"[^"]+"' | head -1 | cut -d'"' -f4 || true)
  file_path=$(echo "$input" | grep -oE '"file_path": ?"[^"]+"' | head -1 | cut -d'"' -f4 || true)
  command_text=$(echo "$input" | grep -oE '"command": ?"[^"]*"' | head -1 | cut -d'"' -f4 || true)
fi

case "$tool" in
  Write|Edit|Bash) ;;
  *) exit 0 ;;
esac

# Claude edits through Bash as often as through Write/Edit (heredocs, sed -i, small python
# scripts), so a Bash call that writes gets the same treatment. Reading a file is not a write.
files="$file_path"
if [ -z "$files" ] && [ -n "$command_text" ]; then
  case "$command_text" in
    *">"*|*"tee "*|*"sed -i"*|*".write("*|*"writeFileSync"*|*"'w'"*|*'"w"'*) ;;
    *) exit 0 ;;
  esac
  files=$(printf '%s' "$command_text" \
    | grep -oE "[A-Za-z0-9_./-]+\.(py|ts|tsx|js|jsx)" \
    | sort -u || true)
fi

[ -z "$files" ] && exit 0

for file_path in $files; do
  [ -f "$file_path" ] || continue
  case "$file_path" in
    *.py|*.ts|*.tsx|*.js|*.jsx) ;;
    *) continue ;;
  esac

  python3 "${CLAUDE_PLUGIN_ROOT}/lib/wrap_comments.py" \
    "$file_path" ${WRAP_COMMENTS_WIDTH:+--width "$WRAP_COMMENTS_WIDTH"} >/dev/null 2>&1 || true

  # The wrapping above is mechanical, so it is applied. Deleting a comment is not, so it is reported.
  redundant=$(python3 "${CLAUDE_PLUGIN_ROOT}/lib/wrap_comments.py" \
    "$file_path" --redundant 2>/dev/null || true)

  if [ -n "$redundant" ]; then
    cat <<REPORT
Redundant comments in $file_path (skills/SHARED-code.md, "Comments and docstrings"):
$redundant
Naming the predicate is the documentation. Delete the header, or if the name really needs a
paragraph to explain, the name is wrong - rename it instead.
REPORT
  fi
done

exit 0
