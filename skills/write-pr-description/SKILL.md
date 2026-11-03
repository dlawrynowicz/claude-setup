---
name: write-pr-description
description: MUST use when writing or summarizing a PR description. One screen, behavior first, the decisions a reviewer can't see in the diff.
argument-hint: [branch or ticket]
---

# write-pr-description

A PR description a reviewer reads in one screen.

## Before you start

- Read [SHARED.md](../SHARED.md) - voice, "Handing text over", "No AI attribution".
- Read [examples/good-pr-descriptions.md](examples/good-pr-descriptions.md) - two robotic drafts and the accepted one.
- `git log` and `git diff` against the base branch. Ticket id from the branch name (`ABC-123-...`); a team branch without one - ask.
- The repo's PR template (`pull_request_template.md`) sets the sections. Without one: What, Why, How tested, Notes.

## Writing it

About ten lines of prose in total.

- **What** - 3 bullets, each a behavior change: "we now block X", "before, the second request was dropped".
- **Why** - only the decisions a reviewer can't get from the diff: trade-offs, something that looks wrong but is on purpose.
- **How tested** - 2 lines: how many tests, what they cover, any non-obvious choice ("at the validator, since the importer runs the same rules").
- **Notes** - only what would surprise a reviewer (ORM gotcha, migration, follow-up). Several entry points (admin, import, API) - a small coverage table. Nothing surprising - drop it.
- Story over code walkthrough. File and symbol names only as supporting evidence.
- Not the session log: dead ends, data findings and history go to `docs/` or a ticket.

## Done when

- It fits on one screen and pastes as-is into GitHub.
