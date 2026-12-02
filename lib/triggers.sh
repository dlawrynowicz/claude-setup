#!/usr/bin/env bash
# triggers.sh — single source of truth for skill-trigger matching.
#
# Sourced by:
#   - hooks-handlers/user-prompt-submit.sh (per-message matching)
#   - hooks-handlers/session-start.sh (priming text)
#
# When adding a skill: update match_skill's case statement here. Also update
# using-team-setup/SKILL.md's catalog (semantic-level — kind/intent, no exact
# phrasings; that level doesn't drift). This file is the authoritative source
# for *syntactic* trigger patterns.

# match_pr_overview: outputs "skill\tkind" when the prompt asks to explain a PR.
# Skips prompts that want a reply, a ticket or a PR description instead.
match_pr_overview() {
  local prompt_lower="$1"
  case "$prompt_lower" in
    *"overview page"*|*"explainer page"*|*"onboarding doc"*|*"onboarding page"*|*"write an overview"*|*"write up an overview"*)
      printf '%s\t%s\n' "pr-overview" "explaining a subject for people new to it"
      return 0
      ;;
  esac
  case "$prompt_lower" in
    "pr "*|*" pr "*|*" pr"|*" pr,"*|*" pr."*|*" pr?"*|*" prs"*|*"/pull/"*|*"pull request"*) ;;
    *) return 1 ;;
  esac
  case "$prompt_lower" in
    *"reply to"*|*"draft a reply"*|*"ticket"*|*"pr description"*) return 1 ;;
  esac
  case "$prompt_lower" in
    *"overview"*|*"walkthrough"*|*"walk me through"*|*"explainer"*|*"explain this pr"*|*"explain the pr"*|*"explain these prs"*|*"explain pr "*|*"explain"*"/pull/"*) ;;
    *) return 1 ;;
  esac
  case "${prompt_lower//reviewer/}" in
    *"review"*) printf '%s\t%s\n' "pr-overview" "PR overview and review: overview first, then review-pr" ;;
    *) printf '%s\t%s\n' "pr-overview" "explaining a PR, not judging it" ;;
  esac
}

# match_skill: takes lowercased prompt, outputs "skill\tkind" if match, empty
# otherwise. Order matters — most specific first; debug before brainstorm
# (rigid skills outrank flexible ones to avoid mis-fires).
match_skill() {
  local prompt_lower="$1"
  match_pr_overview "$prompt_lower" && return 0
  case "$prompt_lower" in
    *"reply to"*|*"replies"*|*"draft a reply"*|*"respond to the review"*|*"respond to qa"*|*"answer the reviewer"*)
      printf '%s\t%s\n' "reply-to-qa" "reply to a person"
      return 0
      ;;
    *"write a ticket"*|*"write the ticket"*|*"jira ticket"*|*"new ticket"*|*"create a ticket"*|*"follow-up ticket"*|*"followup ticket"*|*"ticket for"*)
      printf '%s\t%s\n' "write-ticket" "ticket"
      return 0
      ;;
    *"pr description"*|*"describe the pr"*)
      printf '%s\t%s\n' "write-pr-description" "PR description"
      return 0
      ;;
    # Before discipline-check, whose "review the" would swallow "review the pr".
    # A bare PR link is not enough: feedback on our own PR carries one too.
    *"review pr"*|*"review the pr"*|*"review this pr"*|*"review their pr"*|*"review"*"pull request"*|*"review"*"/pull/"*)
      printf '%s\t%s\n' "review-pr" "reviewing someone's PR"
      return 0
      ;;
    # Before the feedback reply, whose "feedback on" would swallow "fix the feedback on".
    *"start on"*"fix"*|*"make the fixes"*|*"do the fixes"*|*"fix the feedback"*|*"fix the review"*|*"address the feedback"*|*"address the review"*|*"apply the feedback"*)
      printf '%s\t%s\n' "tdd" "fixing code from review feedback: test first, and load the project's clean-code skill too"
      return 0
      ;;
    *"pr feedback"*|*"review feedback"*|*"more feedback"*|*"feedback for"*|*"feedback on"*|*"review comments"*)
      printf '%s\t%s\n' "reply-to-qa" "PR feedback: verify each comment, fix, reply"
      return 0
      ;;
    # Before debug, whose "error" would swallow "review the error handling".
    *"review my"*|*"check my code"*|*"discipline check"*|*"review the"*)
      printf '%s\t%s\n' "discipline-check" "review"
      return 0
      ;;
    # Not bare "error", "not working" or "fix the": they show up in plain conversation ("error budget", "fix the triggers").
    *"fix "[a-z]*-[0-9]*|*"fix a bug"*|*"fix the bug"*|*"bug"*|*"failure"*|*"broken"*|*"crash"*|*"failing"*|*" fails"*|*" fail "*|*"exception"*|*"traceback"*|*"stack trace"*)
      printf '%s\t%s\n' "debug" "bug/failure"
      return 0
      ;;
    # Before brainstorm, whose "implement" would swallow "implementation plan".
    # Not bare "spec": a Playwright or jest spec is a test file, not a design spec.
    *"plan this"*|*"write a plan"*|*"implementation plan"*|*"from the spec"*|*"from this spec"*|*"based on the spec"*)
      printf '%s\t%s\n' "plan" "planning"
      return 0
      ;;
    *"new feature"*|*"add a feature"*|*"build a feature"*|*"add functionality"*|*"adding"*|*"implement"*|*"design"*|*"create a"*)
      printf '%s\t%s\n' "brainstorm" "creative work"
      return 0
      ;;
    *"need to add"*|*"want to add"*|*"need to build"*|*"want to build"*|*"need to create"*|*"want to create"*)
      printf '%s\t%s\n' "brainstorm" "adding/building/creating"
      return 0
      ;;
    *"learn from this"*|*"learn from the feedback"*|*"so we don't repeat"*|*"same mistake"*|*"update the skills"*|*"update our skills"*)
      printf '%s\t%s\n' "harvest" "turning findings into rules"
      return 0
      ;;
    *"capture this"*|*"document this"*|*"write up"*|*"capture session"*)
      printf '%s\t%s\n' "doc-capture" "capture"
      return 0
      ;;
    *"explore the"*|*"trace this"*|*"trace the"*|*"map this codebase"*|*"map the codebase"*)
      printf '%s\t%s\n' "explore" "codebase exploration (agent)"
      return 0
      ;;
  esac
  return 1
}

# high_signal_examples: emits the 3 highest-signal trigger→skill mappings as a
# single string for SessionStart priming text. The labels here are SEMANTIC
# summaries of intent (not verbatim patterns), so they stay stable even when
# match_skill's case-branch patterns are edited. ALIGNMENT RULE: if you change
# the semantic focus of debug, brainstorm, or plan in match_skill (e.g., remove
# the "fix" intent entirely), update this string too. Adding a new pattern to
# an existing branch (e.g., "fail" to debug) does NOT require an update here.
high_signal_examples() {
  printf '%s' "'build/add a feature' → brainstorm; 'fix bug/test failure' → debug; 'plan this implementation' → plan"
}
