#!/usr/bin/env bash
# session-start.sh — SessionStart hook
#
# Reports two setup problems, and says nothing when there are none:
#   1. Docs nobody has touched for STALE_DAYS (default 90).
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

# 1. Stale docs. A failure here doesn't stop the next check.
audit_msg=""
{
  if [ -n "$cwd" ] && [ -d "$cwd/docs" ]; then
    stale_threshold=${STALE_DAYS:-90}
    now=$(date +%s)
    stale_count=0

    while IFS= read -r f; do
      if mtime=$(stat -f %m "$f" 2>/dev/null) || mtime=$(stat -c %Y "$f" 2>/dev/null); then
        age_days=$(( (now - mtime) / 86400 ))
        if [ "$age_days" -gt "$stale_threshold" ]; then
          stale_count=$((stale_count + 1))
        fi
      fi
    done < <(find "$cwd/docs" -type f -name "*.md" 2>/dev/null || true)

    if [ "$stale_count" -gt 0 ]; then
      audit_msg="doc-audit found $stale_count stale doc(s) (>$stale_threshold days untouched). Run team-setup:doc-audit for the full drift report."
    fi
  fi
} || audit_msg=""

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

msg="${audit_msg}${audit_msg:+${fork_msg:+ }}${fork_msg}"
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
