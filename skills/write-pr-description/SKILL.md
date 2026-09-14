---
name: write-pr-description
description: Write PR descriptions matching our team template and tone. Use when creating or summarizing a PR.
---

# Write PR Description

Write PR descriptions that read like a human wrote them - high-level overview, explain non-obvious decisions, use our team language.

## Inputs

- `$ARGUMENTS` - optional branch name, Jira ticket, or context about the changes

## Process

1. Read shared rules: [SHARED.md](../SHARED.md) - tone, terminology
2. Read real examples for tone reference: [../write-ticket/examples/good-tickets.md](../write-ticket/examples/good-tickets.md)
3. Gather context: `git log`, `git diff`, changed files
4. Extract the ticket id from the branch name - branches follow `<PROJECT>-XXXX-description`. Build the ticket link: `<your-jira-host>/browse/<TICKET-ID>`. Some prefixes mark a long-lived team branch rather than a ticket - when the branch has no ticket id, ask the user or leave it blank.
5. Write the PR description following the rules below
6. Output as copy-pasteable markdown for GitHub UI

## Writing Rules

### Size - the whole description fits on one screen
- About ten lines of prose across all sections. What: 3 bullets. Why: the one or two decisions a reviewer can't get from the diff. How tested: 2 lines. Notes: only what would surprise a reviewer, else drop the section.
- The PR is not the session log. What we learned along the way (dead ends, data findings, history, follow-ups) goes to `docs/` or a ticket, not the description. If a bullet exists because we know it, not because the reviewer needs it, cut it.
- Correction that made this rule, 2026-09-11: a 15-bullet description for a two-function fix - "every time it should be super short".

### Tone - match our ticket language
- "we" language: "we added", "we block", "we already have"
- Describe what happens, not what was coded: "we block charge creation on metered add-ons" not "added ValidationError raise in _validate_rhino_no_fees"
- Conversational but precise: "a usage source works by presence alone - it stores nothing" not "The usage source entity does not utilize storage structures"
- Short sentences. No filler. No corporate-speak.
- Reference your project's domain concepts by name - the same terms as our glossary

### What section - high-level only
- Describe changes in terms of behavior: "we now block X", "we added Y capability"
- 3 bullets - each one a behavior change a reviewer should understand
- Don't list files. Don't describe code structure. Reviewers can read the diff.
- Use the same phrasing style as our ticket requirements: "When we fail to calculate X, fall back to Y"

### Why section - explain non-obvious decisions
- Focus on decisions that aren't obvious from reading the code
- Explain trade-offs: "we went with X instead of Y because..."
- Explain coverage: "this validation covers all 4 creation paths because..." (only when the path coverage isn't obvious)
- If something looks wrong but is intentional, explain it here
- Skip obvious motivations - don't explain why we added tests or why validation is good

### How was this tested
- High-level: number of tests, what areas they cover
- Call out non-obvious testing decisions: "we test at the validator level, not the import level, because the importer already runs the same rules"
- If there's a regression suite, mention it passed

### Additional Notes - only non-obvious stuff
- ORM gotchas, migration notes, follow-up work needed
- Skip if there's nothing surprising
- A validation coverage matrix is useful when multiple entry points exist (admin, settings page, import, bulk upload)

### What to avoid
- File-by-file changelogs
- Implementation details obvious from the diff
- Repeating the ticket description
- Over-explaining standard patterns
- Robot language: "The system ensures...", "This implementation provides..."
