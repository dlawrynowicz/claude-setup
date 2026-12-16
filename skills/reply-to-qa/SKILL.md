---
name: reply-to-qa
description: MUST use when drafting any reply to a person - QA bug reports, PM or teammate questions, PR review comments and PR feedback. Answer first, three sentences at most.
argument-hint: <the message to answer>
---

# reply-to-qa

A reply that answers in the first sentence.

## Before you start

- Read [SHARED.md](../SHARED.md) - "Answering a person", "Handing text over". PR feedback: also [SHARED-review.md](../SHARED-review.md).
- Work out whether it's a bug, expected behavior, or a decision someone has to make. PR feedback: check each comment against the code before agreeing.

## Writing it

- First sentence is the answer: works as expected, confirmed bug, agreed, disagreed, or needs a decision.
- Then the fact that settles it, and where to check: a `file:line` for a reviewer; the setting or screen for QA and Product (no code names for them).
- A config issue: say where the setting lives. Next step, if any, last.
- A root-cause comment: one short paragraph on what went wrong, one on what we did.
- A behavior matrix only when they need it to check the answer.
- Don't retell how we found it or restate their comment. No apologizing for correct behavior.

## Done when

- Each reply sits in its own code block, three sentences or fewer, ready to paste.
