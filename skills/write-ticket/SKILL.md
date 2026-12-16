---
name: write-ticket
description: MUST use when writing a Jira ticket, epic, or follow-up ticket, or turning a product doc or tech plan into tickets. Short tickets in our voice, with Given/When/Then acceptance tests.
argument-hint: <topic, product doc, or tech plan>
---

# write-ticket

Tickets a developer gets in one read: why, what to do, how we know it's done.

## Before you start

- Read [examples/good-tickets.md](examples/good-tickets.md).
- From a product doc or tech plan: check the code for what it leaves out (models, scoping fields, existing patterns).

## Writing it

- **Short by default.** Title, 1-2 sentences of why, a few bullets of what to do, one line of how we know it's done. A backfill ticket is "customers can't be found by tax id; create the missing rows; done when both accounts are found" - not six sections.
- **The work, not what's built.** No branch names or paths to code someone already wrote.
- Open with who benefits: "As an agent, I want...", and the pain today.
- Add sections only when needed: User story, Requirements, Technical details, Acceptance tests, Open questions (always last).
- Requirements as bullets, exceptions inline ("only if X, unless Y"). "Everywhere we allow X" - list the places.
- Say what's **not** in scope at the top.
- Open questions only for real unknowns; if the code answers it, make the call.
- Name the downstream impact: what else reads the thing we change.
- Leave the how to the developer; technical details only where they'd otherwise guess wrong.
- An example in the description is a short list of exact steps, not a paragraph.
- `(Bonus)` marks nice-to-have cleanup.
- Plain words we'd say to a teammate: "we", short sentences, the project's glossary terms, hyphens and no em-dashes. No AI attribution.
- Markdown, never Jira wiki markup. Full URLs, and every ticket id is a link.
- Acceptance tests in Given/When/Then, as many as the behavior needs, `---` above the "Acceptance tests" heading. Tests live in the ticket - no separate "write tests" ticket. The format:

```markdown
#### Test 1: Allow an account-wide fee alongside a region-specific fee

**Given** an account with one active account-wide onboarding fee "Onboarding - All"

**When** an admin creates a second onboarding fee "Onboarding - EU" scoped to region "EU"

**Then** the second fee is saved (because one is account-wide, the other is region-specific)

---
```

  A specific title, real names and amounts, the reason in parentheses after **Then**, and triggers from the user's side, never code paths.

## Grouping and size

- Group by what a developer builds together (model + validator + admin = one ticket), not by product doc section.
- Split backend and frontend when they deploy independently.
- Aim for M (2-4 days); split anything with 8+ tests across different concerns.
- An epic opens with: goal (one sentence), what it is, how it works (bullets), what it looks like for the user - and ends with an e2e ticket that depends on the others.

## Done when

- Each ticket sits in its own code block, ready to paste.
- Nothing is created in Jira unless the user asks.
