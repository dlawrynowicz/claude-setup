---
name: review-pr
description: Use for every code review - a PR URL, someone else's pull request, a re-review, or our own local changes before commit ("review my changes", "run a local review", or when the review-required hook asks). Reviews the change against its ticket and walks the edge cases. Read-only. A PR gets a review.md to paste as one comment; our own changes get a findings list.
argument-hint: <PR_URL or TICKET e.g. ABC-123, or nothing for our local changes> [more PR URLs]
---

# review-pr

Review a change - a teammate's PR or our own local diff - against the ticket it implements. The ticket says what the change should do; the diff is checked against it, not the other way round.

## Inputs

- `$ARGUMENTS` - PR URLs, a ticket key (`ABC-123`), or both, in any order. More than one PR when the change spans repos (backend + frontend).
- No ticket key: read it from the PR description (SHARED-review.md "Finding a PR's ticket"). The work folder is named after that key.
- No PR URL: `gh pr list --search "<ticket>" --state open`, then confirm the PR with the user before going on.

## Reviewing our own changes

**Started as the reviewer?** Skip to the differences below and review. Don't start another agent.

Otherwise: the session that wrote the code doesn't review it. Start a fresh general-purpose subagent with the Agent tool, and give it the ticket key, the repo path and the base branch. Leave out our conclusions. Tell it to invoke `team-setup:review-pr` as the reviewer.

The reviewer follows the phases below, with these differences:

- **What to read:** `git diff <base>...HEAD`, uncommitted changes and untracked files from `git status`. The base is the branch this one merges into, which in a PR chain is the parent branch, not master.
- **No stops:** it runs all phases and returns the findings in the Phase 4 format, without writing `review.md`.
- **No ticket found:** it says so and reviews against the stated intent.

Back in the main session, check each finding against the code (SHARED-review.md "Review feedback is a claim"), fix what holds when the fix stays inside this change, and tell the user what was found and fixed. Ask first when a fix changes the design or the scope.

## Required preparation

1. Read [`../SHARED.md`](../SHARED.md) - voice, "Prod data helpers", "Finding other repos". Read [`../SHARED-code.md`](../SHARED-code.md) and [`../SHARED-review.md`](../SHARED-review.md) in full.
2. Read the repo's `CLAUDE.md` - repo map, lint and test commands, local gotchas.
3. Get the ticket the PR description links: through a Jira MCP when one is connected, else ask the user to paste the description, acceptance criteria and comments. Never review against a guessed ticket.

## Rules

- **Read-only.** No product-code edits, commits, pushes, or posts to GitHub or Jira.
- **Phase by phase, for a PR.** Stop at the end of each phase and wait for the user's go.
- **Ticket wins.** Where the PR and the ticket disagree, that difference is a finding.
- **Mark every claim** verified (`path/file.py:L42`, a command's output, or data) or assumed.
- Work files go in `.planning/reviews/<ticket>/` (gitignored): `notes.md` for working notes, `helpers.py` for prod reads, `review.md` for GitHub.
- Never switch a branch to read a PR (SHARED-review.md "Reading a PR without touching the checkout"). A PR in another repo (a frontend, a gateway): find its checkout (SHARED.md "Finding other repos") and read it the same way.

## Phase 1 - Understand

- Read the PR description and existing comments: `gh pr view <url> --comments`, `gh pr diff <url>`.
- Fetch, then diff the branch against its base, in every repo the PR touches.
- `overview.html` or overview notes in the work folder (from `pr-overview`): use them as a map of the PR. Every finding still comes from the code.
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
| Stale state | an older result, approval or decision that still counts after the change; an object loaded before the write and read after it |
| Lost work | the first attempt fails, times out or is blocked: what runs it again, and does the caller still report success? |
| People and rows that ended | someone who moved out, was released or removed, but is still counted, sent or waited for |
| Every way in | each path that reaches the new behavior (view, task, webhook, admin) fires it once, and none is missed |
| Dates and timezones | dates vs datetimes, whose "today" it is (server or location), DST, month ends, 29 Feb, first and last day of a range |
| Money | floats, rounding without a stated mode, parts rounded separately that miss the total, cents vs dollars, zero and negative amounts |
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
- Hold the code to our rules: `SHARED-code.md`, plus the repo's `.claude/rules/` and its own clean-code skills when it has them.
- New functions are fully typed where the language allows it, and each function or class has one job. `--no-verify`, `eslint-disable`, `# noqa` or `# type: ignore` without a reason is a finding.
- Tests: do they cover the change and the Phase 2 edge cases? Assertions missing? An existing test class extended rather than a new one? Hold them to the test rules in the repo's `CLAUDE.md`.
- **Can each new test fail?** Name the line that would turn it red if we broke it. No such line is a finding: a mock replaces the code under test, the fixture never reaches the changed branch, or the expected value comes from the code itself.
- Read the tests, never run them. Say in the summary that no tests were run.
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
- Don't review our own code in the session that wrote it.
- Don't write an explainer here. Someone who wants to understand the PR rather than judge it needs `pr-overview`.
- Don't review against the PR description when the ticket is available - the description is the author's reading of the ticket.
- Don't block on migrations behind master or style the linters already enforce.
- Don't run anything against prod. Helpers are for the user to run.
