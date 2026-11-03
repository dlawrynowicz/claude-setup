---
name: write-e2e-test-plan
description: MUST use when writing an E2E or QA test plan for a feature - what to test beyond the acceptance tests, why, and what data has to exist. Use when finishing a feature or preparing for QA.
argument-hint: <ticket or feature>
---

# write-e2e-test-plan

What QA, PM or another engineer runs to trust the feature: the risks the acceptance tests don't cover.

## Before you start

- Read [SHARED.md](../SHARED.md) - voice, "Given/When/Then".
- Read the ticket's acceptance tests and the product doc.
- Read the diff, to see what actually changed and what else touches it.
- A stack-specific test-plan skill from another installed plugin adds how each scenario gets its data and whether it becomes an automated spec.

## The plan

```markdown
# E2E test plan: <feature>

## What changed
One paragraph: what it does, who it affects, where it shows up.

## Test data
What has to exist first: accounts, settings, records in specific states.

## Scenarios
### <Area, where in the UI>
#### Scenario 1: <title>
**Why:** <the risk it covers>
Given / When / Then

## Regression risks
- <Area> - <why our change could break it>

## Not in scope
What this plan leaves out, and why.
```

## Writing it

- Only what the acceptance tests don't cover. Reference them ("covered by ticket tests 1-4"), don't copy them.
- Look where things meet: state changes, related features, roles, data that existed before the feature, flows that share our code.
- Every scenario has a **Why**. No risk to name - drop it.
- Group by area of the UI; happy path, then edge cases, then errors.
- Steps at the level a tester thinks in ("select the Annual plan"), with what they should see.
- No unit-level cases, no code names, nothing that can't happen in production.

## Done when

- A QA engineer can run every scenario without asking a question.
