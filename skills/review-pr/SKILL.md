---
name: review-pr
description: MUST use when asked to review someone else's PR or pull request, or handed a GitHub PR URL to review - reviews the PR against its ticket, walks the edge cases, and writes review.md ready to paste as one PR comment. Read-only, phased. For checking our own uncommitted changes use discipline-check instead.
argument-hint: <TICKET e.g. ABC-123> [PR_URL] [more PR URLs]
---

# review-pr

Review a teammate's PR against the ticket it implements. The ticket says what the PR should do; the diff is checked against it, not the other way round.

## Inputs

- `$0` - ticket key (`ABC-123`). The Jira host comes from the project's `CLAUDE.md` or the ticket link; never guess it.
- `$1` and later - PR URLs. More than one when the change spans repos (backend + frontend).
- Missing ticket key: ask. Missing PR URL: `gh pr list --search "$0" --state open`, then confirm the PR with the user before going on.

## Required preparation

1. Read [`../SHARED.md`](../SHARED.md) - voice, "Review feedback is a claim", code conventions, "Prod data helpers".
2. Read the repo's `CLAUDE.md` - repo map, lint and test commands, local gotchas.
3. Get the ticket: through a Jira MCP when one is connected, else ask the user to paste the description, acceptance criteria and comments. Never review against a guessed ticket.

## Rules

- **Read-only.** No product-code edits, commits, pushes, or posts to GitHub or Jira.
- **Phase by phase.** Stop at the end of each phase and wait for the user's go.
- **Ticket wins.** Where the PR and the ticket disagree, that difference is a finding.
- **Mark every claim** verified (`path/file.py:L42`, a command's output, or data) or assumed.
- Work files go in `.planning/reviews/$0/` (gitignored): `notes.md` for working notes, `helpers.py` for prod reads, `review.md` for GitHub.
- A PR in another repo (a frontend, a gateway): find its checkout (SHARED.md "Finding other repos") and check out the PR branch there. Uncommitted local changes in that repo - ask first, never stash or discard them.

## Phase 1 - Understand

- Read the PR description and existing comments: `gh pr view <url> --comments`, `gh pr diff <url>`.
- Fetch, then diff the branch against its base, in every repo the PR touches.
- Write 3-5 lines in `notes.md`: what the ticket asks, what the PR changed, and why.
- List the gaps: anything missing, extra, or different from the ticket. Ticket vague or in conflict with the PR - ask before reviewing.

## Phase 2 - Edge cases and impact

Walk every changed path for:

| Check | What we look for |
|---|---|
| Nulls and empties | missing related rows, empty lists, `None` from an optional FK |
| Permissions and roles | every role the change touches, admin-only actions |
| Tenant leakage | a query not scoped to the tenant (company, account, workspace) |
| Project traps | every gotcha the repo's `CLAUDE.md` lists - id uniqueness, multi-property setups, slow admin widgets |
| Races and idempotency | double submit, a task retried after partial work, locks |
| Timezones | dates vs datetimes, a tenant or location timezone vs UTC |
| Large data | N+1 queries, unbounded querysets, a dropdown that loads a whole table |
| Migrations | backwards-compatible, safe on a large table, reversible - flag, don't block |
| Feature flags | both flag states, and the rollout path |
| Async tasks | retries, countdowns, the queue it lands on, what a late run sees |

Then downstream and across repos:

- PMS and other integrations, webhooks, emails and notifications, exports.
- An API change against its callers in the other repos (frontends, gateways) - find them with SHARED.md "Finding other repos".
- A behavior that depends on real data: write a helper (see SHARED.md "Prod data helpers") and tell the user what to run.

## Phase 3 - Code review

- Correctness first. Then naming, duplication with existing utils, consistency with nearby code, error handling, logging, security.
- Hold the code to our rules: `SHARED.md` code conventions, plus the repo's own clean-code skills when it has them.
- Tests: do they cover the change and the Phase 2 edge cases? Assertions missing? An existing test class extended rather than a new one? Do the tests pin behavior, or only mocks?
- Run only the tests the PR added or touched. Never the full suite.
- A comment that restates the code is a Nit; a comment explaining a domain why stays.

## Phase 4 - Write review.md

GitHub markdown, ready to paste as one PR comment:

```markdown
**Verdict:** approve | approve with nits | request changes

**Blocker**
- `path/file.py:L42` - what breaks, for whom. Suggested fix.

**Should fix**
- ...

**Nit**
- ...

**Question**
- ...

<details><summary>Edge cases checked</summary>

- tenant scoping, retries, nulls, ...
</details>
```

- Each finding: a file and line, one or two sentences, a fix. A code snippet only when it's short.
- Empty groups are dropped.
- No praise padding. Plain "we" voice, hyphens not em-dashes.
- Show it to the user before calling it done - they may drop or reword points.

## Don't

- Don't post anything. The user pastes `review.md`.
- Don't review against the PR description when the ticket is available - the description is the author's reading of the ticket.
- Don't block on migrations behind master or style the linters already enforce.
- Don't run anything against prod. Helpers are for the user to run.
