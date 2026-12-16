#!/usr/bin/env bash
# session-start.sh — SessionStart hook
#
# Reports two setup problems, and says nothing when there are none:
#   1. Docs in docs/*.md that name a file the repo no longer has.
#   2. A forked SHARED*.md in ~/.claude/skills, which silently splits the rule set in two.
#
# Reads stdin JSON (SessionStart event with cwd); writes hookSpecificOutput JSON.

set -euo pipefail

input=$(cat)

if command -v jq >/dev/null 2>&1; then
  cwd=$(echo "$input" | jq -r '.cwd // empty')
else
  cwd=$(echo "$input" | grep -oE '"cwd":"[^"]+"' | head -1 | cut -d'"' -f4)
fi

# 1. Docs naming deleted files. A failure here doesn't stop the next check.
# Only docs/*.md: feature folders and handoffs are work records, so they name old and planned files.
docs_msg=""
{
  for doc in "$cwd"/docs/*.md; do
    [ -n "$cwd" ] && [ -f "$doc" ] || continue
    missing=""
    while IFS= read -r path; do
      # A first folder this repo doesn't have means the path is in another repo.
      if [ -d "$cwd/${path%%/*}" ] && [ ! -e "$cwd/$path" ]; then missing="${missing:+$missing, }$path"; fi
    done < <(grep -oE '`[A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+\.[a-z]{2,4}(:[0-9-]+)?`' "$doc" | tr -d '`' | sed 's/:.*//' | sort -u)
    if [ -n "$missing" ]; then docs_msg="${docs_msg:+$docs_msg; }docs/${doc##*/} ($missing)"; fi
  done
  if [ -n "$docs_msg" ]; then docs_msg="These docs name files that no longer exist, so check them against the code before relying on them: $docs_msg."; fi
} || docs_msg=""

# 2. Shared rules fork.
fork_msg=""
{
  forked=""
  for name in SHARED.md SHARED-code.md SHARED-review.md; do
    shared="$HOME/.claude/skills/$name"
    if [ -e "$shared" ] && [ ! -L "$shared" ]; then forked="${forked:+$forked, }$name"; fi
  done
  if [ -n "$forked" ]; then
    fork_msg="Regular files in ~/.claude/skills, not symlinks to this plugin's skills/: $forked. Project skills reference them by absolute path, so they read that copy while the plugin's rules move on and neither side knows. Run team-setup:team-curate to reconcile."
  fi
} || fork_msg=""

msg="${docs_msg}${docs_msg:+${fork_msg:+ }}${fork_msg}"
[ -z "$msg" ] && exit 0

if command -v jq >/dev/null 2>&1; then
  jq -n --arg ctx "$msg" '{
    hookSpecificOutput: {
      hookEventName: "SessionStart",
      additionalContext: $ctx
    }
  }'
else
  printf '{"hookSpecificOutput":{"hookEventName":"SessionStart","additionalContext":"%s"}}\n' "$msg"
fi

exit 0
