#!/usr/bin/env bash
# code-style-reminder.sh — PostToolUse hook (SOFT enforcement)
#
# Puts the house comment style in front of Claude the first time it writes code in a session.
#
# The rules already live in skills/SHARED.md and the per-language clean-code skills, but nothing
# loads those unless a prompt keyword happens to match a skill trigger. Writing code is not a
# trigger, so the rules were being missed for whole sessions and only caught later in review.
# This fires on the write itself.
#
# Claude edits files through Bash as often as through Write/Edit (heredocs, sed -i, small python
# scripts), so this matches Bash too. A session that edited 15 files through Bash used to get no
# reminder at all.
#
# Once per session per language family, so it does not become noise. Set $CODE_STYLE_REMINDER_OFF=1
# to disable. Reads stdin JSON (PostToolUse event); writes reminder text on stdout.

set -euo pipefail

[ "${CODE_STYLE_REMINDER_OFF:-0}" = "1" ] && exit 0

input=$(cat)

# Read every field the same way. The grep fallback needs the no-space spelling
# ("tool_name":"Bash"); a payload with a space after the colon leaves the field empty and
# set -e ends the hook before it says anything.
if command -v jq >/dev/null 2>&1; then
  tool=$(echo "$input" | jq -r '.tool_name // empty')
  file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')
  command_text=$(echo "$input" | jq -r '.tool_input.command // empty')
  session=$(echo "$input" | jq -r '.session_id // empty')
else
  tool=$(echo "$input" | grep -oE '"tool_name": ?"[^"]+"' | head -1 | cut -d'"' -f4 || true)
  file_path=$(echo "$input" | grep -oE '"file_path": ?"[^"]+"' | head -1 | cut -d'"' -f4 || true)
  command_text=$(echo "$input" | grep -oE '"command": ?"[^"]*"' | head -1 | cut -d'"' -f4 || true)
  session=$(echo "$input" | grep -oE '"session_id": ?"[^"]+"' | head -1 | cut -d'"' -f4 || true)
fi

case "$tool" in
  Write|Edit|Bash) ;;
  *) exit 0 ;;
esac

# A Bash call only counts when the command writes: a redirect, tee, an in-place sed, or a
# python/node snippet opening a file for writing. Reading a source file is not a write.
if [ -z "$file_path" ] && [ -n "$command_text" ]; then
  case "$command_text" in
    *">"*|*"tee "*|*"sed -i"*|*".write("*|*"writeFileSync"*|*"'w'"*|*'"w"'*) ;;
    *) exit 0 ;;
  esac
  # The write target is what follows the redirect or tee, not the first path the command
  # mentions - a heredoc writing docs can name code files in its prose. A shell redirect, not
  # an arrow in code (`=>`, `->`).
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
fi

[ -z "$file_path" ] && exit 0
case "$file_path" in
  *.py)                      family="python"; skill="Python clean-code" ;;
  *.ts|*.tsx|*.js|*.jsx)     family="frontend"; skill="frontend clean-code" ;;
  *) exit 0 ;;
esac

marker="${TMPDIR:-/tmp}/claude-style-reminder-${session:-$PPID}-${family}"
[ -f "$marker" ] && exit 0
touch "$marker"

cat <<REMINDER
House code style applies to this file (skills/SHARED.md; also the project's $skill skill):
- Simple beats clever. The reader should follow this file top to bottom without holding stack frames.
- A helper called once belongs inlined in its caller. Extracting it is only right when it stays on
  the entity it reads (a model or queryset method) - if extracting adds an import to the caller,
  write the body in the caller instead.
- Branching on a domain case? Lead-in line, then one bullet per case, naming the case in domain
  words rather than the isinstance/type check. Not a prose paragraph.
- Say "we", present tense. Not "the system", not passive.
- Human word first, model name in "(i.e. ...)": "a new teammate (i.e. a seat)".
- Quote a setting by its on-screen label, not its field name.
- Say when you don't know. An honest gap beats an invented rationale.
- Delete any comment that restates the symbol above it.
- No comment that argues for the design ("so X doesn't happen"). The test pins it instead.
- Editing a type, list or signature? Re-read the comment above it - a stale count or name there
  is the most common thing review catches.
REMINDER

case "$file_path" in
  *test*|*spec*)
    cat <<REMINDER
Test file (SHARED.md "Tests that actually pin behaviour"):
- Run every new test against the unfixed code and watch it fail first.
- A matcher that cannot fail on that node is not an assertion: toHaveText('') on an <input> always
  passes - assert what the user sees (toHaveValue).
- New surface the test asserts on gets a data-testid in the same change; match copy only to narrow.
REMINDER
    ;;
esac

exit 0
