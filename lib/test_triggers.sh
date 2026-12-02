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
expect "fix the triggers and hook after the release branch" ""
expect "it was not working, i had to use the cli to set it up" ""
expect "error budget for the plan" ""
expect "yes, start on the release_branch fixes, do it on the correct branch" "tdd"
expect "fix the feedback on the api pr" "tdd"
expect "address the review comments on the client branch" "tdd"
expect "the checkout test is failing on ci" "debug"
expect "we have a bug in the invoice total" "debug"
expect "this raises an exception in the worker" "debug"

expect "give me an overview of https://github.com/acme/api/pull/101" "pr-overview"
expect "pr overview for abc-123" "pr-overview"
expect "overview pr 101" "pr-overview"
expect "overview of these prs" "pr-overview"
expect "walk me through this pr" "pr-overview"
expect "walkthrough of https://github.com/acme/api/pull/101" "pr-overview"
expect "explain this pr" "pr-overview"
expect "write an overview of the pr for reviewers" "pr-overview"
expect "review this pr and write an overview" "pr-overview"
expect "write an overview of the flakiness findings" "pr-overview"
expect "make an overview page for the fees module" "pr-overview"
expect "onboarding doc for the screening flow" "pr-overview"
expect "give me a quick overview of the error" ""
expect "give me an overview of the project" ""
expect "give me an overview of the billing module" ""
expect "write the pr description with an overview" "write-pr-description"
expect "reply to their question about the pr overview" "reply-to-qa"
expect "review this pr https://github.com/acme/api/pull/101 and give me a summary" "review-pr"

exit "$FAILURES"
