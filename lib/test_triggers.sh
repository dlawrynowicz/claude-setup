#!/usr/bin/env bash
# Tests for match_skill in triggers.sh. Run: bash lib/test_triggers.sh
set -uo pipefail
source "$(dirname "${BASH_SOURCE[0]}")/triggers.sh"

FAILURES=0
expect() {
  local prompt="$1" expected="$2" actual
  actual="$(match_skill "$prompt" | cut -f1)"
  if [ "$actual" = "$expected" ]; then echo "ok   '$prompt' -> ${expected:-none}"
  else echo "FAIL '$prompt' -> expected ${expected:-none}, got ${actual:-none}"; FAILURES=1
  fi
}

expect "my e2e spec is failing on the payment step" "debug"
expect "spec files fail on ci" "debug"
expect "the login test fails locally" "debug"
expect "fix the broken invoice modal" "debug"
expect "write a spec for the login page" ""
expect "implementation plan please" "plan"
expect "write a plan from the spec" "plan"
expect "plan this" "plan"
expect "add a feature for pets" "brainstorm"
expect "write a ticket for the fee bug" "write-ticket"
expect "reply to the reviewer" "reply-to-qa"
expect "learn from this so we don't repeat it" "harvest"
expect "review pr https://github.com/acme/api/pull/101" "review-pr"
expect "can you review the pr for abc-123" "review-pr"
expect "review tom's pull request" "review-pr"
expect "review my changes" "discipline-check"
expect "now feedback for abc-123 https://github.com/acme/api/pull/102" "reply-to-qa"
expect "we are on abc-123_billing_retry now pr feedback" "reply-to-qa"
expect "learn from the feedback" "harvest"
expect "review abc-123 https://github.com/acme/api/pull/101" "review-pr"
expect "review the error handling in provider.py" "discipline-check"
expect "fix abc-123" "debug"

exit "$FAILURES"
