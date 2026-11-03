---
name: write-tech-plan
description: MUST use when writing a tech plan or spike write-up - how we'll build something, the options we weighed, and how we ship it safely. Fills in the team's tech plan template one section at a time with the user. Use when proposing a technical approach, finishing a spike, or planning a refactor.
argument-hint: <TICKET or feature name>
---

# write-tech-plan

Explain HOW we'll build what Product decided, in the team's template. Product's WHAT lives in a product doc (`/write-product-doc`); link it, don't copy it. No product doc - say so at the top.

## Before you start

- Read [SHARED.md](../SHARED.md) for voice.
- Ticket key given: read it from Jira (description, acceptance criteria, comments, links). The ticket defines the scope.
- Read what we already wrote: `docs/features/<feature>/`, linked spikes, product docs.
- For tone, skim [examples/good-tech-plans.md](examples/good-tech-plans.md).

## How we work

Phase by phase. Stop after each one and wait for the user's go.

1. **Questions and scope.** List what the plan has to answer, what's in, what's out. Ask about anything unclear - don't assume. Write it to `notes.md`.
2. **Find the answers.** One topic at a time: findings and options, then the user decides. Mark each finding verified (`file:line` or data) or assumed. Prod data: write a helper (SHARED.md "Prod data helpers").
3. **Write the plan.** Copy [techplan-template.md](techplan-template.md) to `docs/features/<feature>/tech-plan.md`. Draft one section, agree it with the user, write it in, then the next.

## Writing it

- As short as humanly possible. Plain words; technical words only in the sections about code.
- Lead with what we recommend, then why. "We'll use X because Y", not "we could use X or Y".
- Numbers over adjectives: "12,000 rows in 3 batches", "about 2 sprints".
- Real names: the models, tasks and flags the code uses.
- 3+ options: a table, options as columns, the recommendation in bold under it.
- Short code refs inline; anything longer goes in the Appendix, linked from the section.
- Monitoring and alerting always gets content. Nothing to watch - one line saying why.
- Delete a template bullet that doesn't apply, but read it first.
- Unanswered questions go in Open questions, not in the middle of a section.
- Plain Markdown - it pastes into Notion and Jira as-is. No Jira wiki markup (`{expand}`, `{warning}`).

## Done when

- Someone new to the area gets the problem from the Introduction alone.
- Every Required section has content or a one-line reason it doesn't apply.
- The user has agreed every section.
