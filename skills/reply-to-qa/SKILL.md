---
name: reply-to-qa
description: Write replies to QA engineers, PMs, teammates, or a reviewer on a PR - bug reports, questions, behavior clarifications, review comments. Use when drafting any response to a person.
---

# Reply to QA / Team

Write replies that read like a teammate explaining behavior - direct, factual, no robot-speak.

## Inputs

- `$ARGUMENTS` - the bug report, question, or behavior to respond to

## Process

1. Read shared rules: [SHARED.md](../SHARED.md) - tone, terminology
2. Understand the reported behavior and whether it's a bug or expected
3. Write the reply following the rules below

## Writing Rules

### Tone - same as our tickets and PRs
- "we" language: "we filter", "we keep", "we only exclude"
- Describe behavior as fact: "a connected usage source prices metered add-ons - flat-rate add-ons stay visible"
- Short sentences. No filler. No hedging.
- Reference your project's domain concepts by their real names, not paraphrases
- Don't over-explain - one clear sentence beats three cautious ones

### Structure
- The whole reply is a few sentences, sections included. A root-cause comment is one short paragraph on what went wrong and one on what we did - not a report. Everything we read to get there stays out; a ticket comment is not the investigation log.
- Lead with the answer: working as expected, confirmed bug, or needs investigation
- Explain the behavior in 2-3 sentences max - what we do and why
- If relevant, include the filtering/logic matrix so they can verify
- If it's a config issue, point to where the setting lives
- End with next steps if any - "if the fee should be a deposit, mark it refundable in RO settings"

### Replying on a PR

- First sentence is the answer: agreed, disagreed, or this needs a decision. Three sentences is the ceiling, not the target.
- Give the one fact that settles it, and a `file:line` so they can check it themselves. A reviewer is already in the code.
- Don't retell how you found it, don't restate their comment back to them.
- GitHub markdown here, not JIRA.

### Output format
- Always output inside a markdown code block so the user can copy-paste directly
- JIRA or Slack: `*bold*` for bold, `||heading||` for table headers, `|cell|` for table rows. No HTML, no GitHub-flavored markdown
- One code block per reply, so each can be pasted into its own thread

### What to avoid
- Apologetic tone - if it's working correctly, say so
- Code references when replying to QA or Product - they don't need file paths or method names
- Over-qualifying: "I believe", "it seems like", "it might be"
- Walls of text - keep it scannable
