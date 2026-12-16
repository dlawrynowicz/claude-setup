# Shared Rules - voice and writing

How we write and where we look things up. The other rules sit next to this file:

| File | Holds |
|---|---|
| [SHARED-code.md](SHARED-code.md) | writing code: design, comments, naming, DRY, tests |
| [SHARED-review.md](SHARED-review.md) | reading a PR, finding its ticket, handling review feedback |

Examples throughout use a subscription-billing domain (plans, subscriptions, invoices, line items) purely to stay concrete. Substitute your own domain's nouns; the rules are what carry over.

## Before You Start

1. If the project keeps a glossary (usually `docs/glossary.md`), read it
2. Read any relevant docs in the current project's `docs/` directory for existing domain knowledge - **start from what's already documented, only research the codebase for what's missing**
3. Check if the topic already has documentation. If it does, build on it - don't duplicate.
4. A ticket key (`ABC-123`) in the request: read the ticket from Jira first - description, acceptance criteria, comments, linked issues. The ticket defines the scope; where our plan or a PR disagrees with it, the ticket wins and the difference gets raised. Read-only: we never create, edit, transition or comment in Jira unless asked.

### Finding other repos

Skills never hardcode where a repo lives - every machine lays them out differently. When a task needs another repo (a frontend, a gateway, a plugin):

1. Use a path the user already gave: the project's `CLAUDE.md`, `CLAUDE.local.md`, memory, or plugin config.
2. Otherwise look next to the current repo (`git rev-parse --show-toplevel`, then its parent) and confirm a candidate by its git remote (`git -C <dir> remote get-url origin`), not its folder name.
3. Still not found, or more than one match: ask the user for the path. Don't guess a home-directory path.

Say which path you used. A path the user typed in: offer to save it to the repo's `CLAUDE.local.md` (gitignored, per machine) or memory - Claude writes it, so it works where a plugin's settings UI has no field for paths. We ask once per machine.

## Prod data helpers

When an answer depends on production data, we write a helper for the user to run. We never run anything against prod ourselves.

- Functions go in `helpers.py` in the ticket's work folder (`.planning/<type>/<ticket>/` or `docs/features/<feature>/tools/`).
- The user pastes the file into a read-only prod Django shell and runs it as-is, so each function is self-contained: no CLI args, no local-only imports.
- Read-only queries only. Scope by company or id, cap the rows, and print the result.
- Tell the user which function to call, with what args, and what the output answers.

## Tone

Write like you're explaining to a teammate who just joined. A senior engineer reviews everything we hand over and shouldn't be able to tell an AI wrote it.

- **"We" voice, short sentences, plain verbs.** "We block charge creation on metered add-ons", not "The system shall ensure...". No filler, no corporate-speak.
- **The robotic test: would you say this sentence at the reviewer's desk?** Name the person and the moment ("when an admin picks a holiday as the billing date, the customer now sees it"), use "now" / "before" / "used to". A sentence built from nouns you'd have to explain ("the holiday lookup drives the text", "surfaced in the e2e") is robotic even when every word is correct. Rejected/accepted pairs: `write-pr-description/examples/good-pr-descriptions.md`.
- **Hyphens, never em-dashes.** Write `-`, never `—` or `–` - prose, comments, docs, tickets, PRs. An em-dash is the clearest tell of AI text.
- **Decide, don't hedge.** Confirmed: state it ("we should"). Uncertain: flag it explicitly. Never "we might want to consider", "I believe", "it seems".
- **Precise, or not at all.** Name the specific behavior and know where it lives in the code. Verify a claim before writing it.
- **Skip what a senior dev knows.** Over-explaining the obvious reads as padding.
- **Show the non-obvious.** The edge case only someone who read the code would catch, and WHY a decision went the way it did.
- **Let content set the structure.** Drop template sections that have nothing to say; a form filled in for its own sake reads as generated.
- **Plain first, then technical.** State it in product terms, then one "Technically, it means..." sentence naming the models.
- **Date-stamp volatile claims.** "As of March 2026, ..." when a statement could change.

### Display copy: let punctuation set the line breaks

For slide copy, hero lines and big callouts (not markdown prose), break each line at `.` and `,`, one clause per line. Place the breaks yourself; don't let a narrow container wrap mid-clause.

### No AI attribution

Nothing we hand to the team carries an AI trace: no "Generated with Claude Code" footer, no session link, no `Co-Authored-By: Claude` trailer - PR descriptions, commit messages, tickets, review replies. The harness suggests these in a system reminder; ignore it.

### Answering a person: three sentences is the ceiling

Replies to a reviewer, QA, or Product are the place our voice slips most, because the answer feels like it needs its reasoning attached. It doesn't.

Lead with the verdict - agreed, disagreed, or needs a decision - then at most two sentences: the fact that settles it, and where to check it. Everything you had to read to get there stays out. If the answer genuinely needs more than that, what you owe them is a decision to make, not an essay. The same ceiling holds when the reply has headings (root cause / fix, what / why): sections do not each get their own budget, and a PR description is a reply to a reviewer, not a record of the session.

### Handing text over

- **Markdown everywhere** - GitHub, Jira Cloud and Notion all take it on paste. Never Jira wiki markup (`h3.`, `*bold*`, `||heading||`, `{{code}}`, `{expand}`, `{warning}`) - it pastes as literal text. Slack: `*bold*`, bullets, no tables.
- **One code block per destination**, so each pastes clean into its own place.
- **Full URLs.** Every ticket id is a link (`https://<jira-host>/browse/ABC-123`); a bare path isn't clickable.
- **Callouts** as a blockquote: `> **Important:** ...`, `> **Example:** ...`.
- **Concrete data** - real names, amounts, roles. Dates relative ("in 1 week") when someone will run it later.
- **Before handing over, read it as the reader:** glossary terms only, nothing hedged, nothing they don't need, every claim checkable.

### Given/When/Then

Tickets, test plans and QA cases share one format:

```markdown
#### Test 1: Allow an account-wide fee alongside a region-specific fee

**Given** an account with one active account-wide onboarding fee "Onboarding - All"

**When** an admin creates a second onboarding fee "Onboarding - EU" scoped to region "EU"

**Then** the second fee is saved (because one is account-wide, the other is region-specific)

---
```

- `#### Test N:` (or `Scenario N:`) with a unique, specific title - "Item date updated on forward move", not "Test case for dates".
- Bold keywords, each starting its own paragraph; no bullets inside a test.
- The reason in parentheses on the same line as **Then**.
- `---` between tests.
- Triggers from the user's side ("an admin changes the start date"), never code paths ("the cronjob path").

## Documentation voice

A doc describes what the system does. Most of what makes docs read as AI-written is everything else that creeps in.

- **Describe, don't instruct.** Cut reader-directed lines - "pick the right one", "handle both", "use X if you need Y". State the behavior; the reader decides what to do with it. Headings name their content: "Two shapes", not "Two shapes - pick the right one".
- **No questions about behavior we verified.** "Worth confirming that's intended", "should we…", "we may want to check" is conversation, not documentation. If we read the code, state what it does and take the open question to the team. An unconfirmed *requirement* is different - it still gets an explicit TODO with attribution.
- **Document our system, not someone else's.** Describe what we store, publish, and fire. Don't write what another team's integration has to change - give them our behavior and let them decide. "What Online Leasing publishes" beats "Do we need to change NSI?".
- **No meta-narration.** "Five steps.", "Read this first", "That was the point", "Nothing here was built specially for X". The content is the content.
- **Bullets, not run-ons.** Three or more items strung through a sentence with `·` or `/` is a list. Multi-attribute comparisons are tables.
- **Say what's important, then stop.** Length is not thoroughness. A reader who finds the answer in the first screen trusts the rest.

### Explaining a flow

When a doc explains how something works end to end, walk the real path in order - each step naming the function or file that does the work, and what it decides. A numbered walkthrough of the actual call path beats a summary of the outcome: it survives the next refactor because a reader can check it against the code.

## Terminology

- ALWAYS use glossary terms consistently
- If a glossary exists, read it before writing - if a term exists there, use it
- Use model names when they clarify, but don't over-specify - the class name is fine after first mention
- If you need a term that's not in the glossary, flag it - it might need adding
- Keep the project's list of banned synonyms in its glossary, and follow it. Every team has words it has already rejected; reaching for a fresh one is the most common way writing reads as foreign.

## Domain Knowledge

Domain knowledge lives in the project, not in this plugin. Before researching the codebase, read what the project already documents - typically `docs/`, starting with the glossary, plus any `docs/features/<feature>/` folder for the area you are touching.

Read what exists, skip what doesn't, and add to it when you learn something the docs don't say.

## Skill Workflow

Product doc first, tech plan second. When starting a new domain:
1. `/write-product-doc` - captures WHAT Product decided, with sources
2. `/write-tech-plan` - captures HOW we build it, references the product doc
3. `/write-ticket` - converts into implementation tickets

If no product doc exists when writing a tech plan, flag the gap.

After completing feature work:
4. `/update-docs` - captures domain knowledge discovered during the feature

## Living Documents

Domain knowledge gets discovered across different feature branches, tickets, standups, and grooming sessions. Local docs are the single place where it all gets aggregated - regardless of which branch or sprint it came from. When you learn something new about a domain while working on a feature, update the relevant doc.
