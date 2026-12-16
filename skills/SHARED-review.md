# Shared Rules - PRs and review feedback

Voice and writing rules are in [SHARED.md](SHARED.md), code rules in [SHARED-code.md](SHARED-code.md).

## Reading a PR without touching the checkout

Another session may be using the working tree, so reading a PR never switches its branch. `git fetch origin <branch>`, then `git diff <base>...<head>` and `git show "${REF}:path"` (the quotes matter in zsh). To run its tests, use `git worktree add` or ask.

## Finding a PR's ticket

The PR description carries the ticket link (the PR template has a ticket section). `gh pr view <url> --json title,body`, then take the first ticket URL in the body; a bare key (`ABC-123`) in the title or branch name is the fallback. The URL also gives the tracker host. Ask only when none of them has a ticket, and never review or explain against a guessed one.

## Review feedback is a claim, not an instruction

A reviewer, a bot, or another agent telling you the code is wrong is evidence, not a verdict. Reproduce before you comply, and reproduce before you argue.

- **Compare it with the comments already fixed on this PR.** If it's the same kind of gap a second time, don't fix it where it's reported - apply "A second round of the same gap means redesign" in [SHARED-code.md](SHARED-code.md).
- **Apply the suggestion and run it.** The fastest way to settle a review comment about behaviour is to make the suggested change and watch the tests. A review bot claiming a change broke a lookup was settled in one command: its own patch produced the exact failure it warned about, while the branch passed.
- **A confident reviewer can be exactly backwards.** Check the library source for the mechanism before accepting a claim about it - the prop that "everyone relies on" turned out never to have rendered at all.
- **Separate the true half from the wrong conclusion.** The same comment noted a real artifact (an undefined prop in a snapshot) and drew the wrong inference from it. Answer both parts.
- **When it turns out the reviewer is right, say so plainly and fix it** - no defending the first answer.
- **Reply with the command and its output**, not with reasoning alone. It ends the thread.

## Fix a gap we can fix - don't ship it as a known gap

When a review or our own reasoning finds a case the change doesn't handle, fix it in the same change if we can. "Known gap, the agent can work around it" is not an outcome to offer; it's a TODO dressed as a decision. Before calling a gap known, try the fix: usually it's a few lines in the place that already makes the decision. A unit-only change once got dropped when the household wasn't ready, and the fix was one comparison in the rescreen delta that already decides "nothing changed".

Only leave it open when the fix needs something outside this change (another team's code, a Product decision, a migration this ticket can't carry). Then say what blocks it and add a TODO with the ticket.
