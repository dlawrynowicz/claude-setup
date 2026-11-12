---
name: pr-overview
description: MUST use when asked for an overview, explainer, walkthrough or onboarding write-up of one or more PRs (a single PR, a release PR or a stack), or "what's been done so far" on them, or a doc to hand to reviewers or new teammates. Builds a diagram-rich HTML page that explains what was built, how it works and what's left, for an engineer new to the area. Explains and doesn't judge - a verdict on the PR is review-pr.
---

# pr-overview

Turn one or more PRs into one self-contained HTML page. After reading it, a newcomer knows the domain words, what existed before and what the PRs add, how each new mechanism works, what runs today and what's next, and where the gaps are.

## Inputs

- PR URLs, and sometimes an audience or a focus. No audience given: engineers new to this area of the codebase.
- Ask only when there's no PR to work from.

## Required preparation

1. Read [`../SHARED.md`](../SHARED.md) - voice, "Reading a PR without touching the checkout", "Finding other repos".
2. Read the repo's `CLAUDE.md` - abbreviations, gotchas, the team's own words.
3. Load the `artifact-design` and `artifact-diagramming` skills, and follow their page contract.
4. The project has an example at `.claude/examples/pr-overview.html`: read it once to match its depth and its CSS and SVG. Don't copy its content.

## Working with review-pr

| | pr-overview | review-pr |
|---|---|---|
| Question | what was built and how it works | should this merge |
| Output | `overview.html`, published | `review.md`, pasted by the user |
| Gaps | listed with their location, no verdict | findings with a verdict |

- Both use `.planning/reviews/<ticket>/` (no ticket: `pr-<number>`) and share `notes.md`. Keep the overview's notes under an `## Overview` heading.
- `review.md` already there: put its open points in the gaps table, and check each against the current head first.
- Asked for both: overview first, then `review-pr` on the same folder. Pass gaps along as things to check, not as findings.
- Don't post to GitHub or Jira, and don't write a verdict on the page.

## Phase 1 - Research

The code is the source of truth. PR text and READMEs are context.

- **The PRs:** title, body, base and head, stats, commits, and the ticket from the description (SHARED.md "Finding a PR's ticket").
- **Related PRs:** every child PR of a release PR (its body, and `Merge pull request #N` commits). Their "how tested" sections are the best source of examples. Open PRs targeting the branch are follow-ups - keep them apart from merged work.
- **The code:** READMEs in touched packages, new modules in full, diffs of changed ones, models, migrations, commands, infra config, fixtures, the list of test files.
- **The baseline:** what the base branch already had, so new and existing pieces don't read as one blob.
- **Findings:** docs that disagree with code, TODOs and stubs, switches that must be on, silent failures. These go in the gaps section and the final reply.
- Large PR set: one subagent per child PR or subsystem, each returning facts with file paths. Write the page yourself.

## Phase 2 - Write the page

Skip sections that don't apply, and split big ones.

1. **At a glance:** repo and PR type, title, what the change is for, branch and base, diff size, tickets, an "as of" date. 3-4 status cards: merged, works end to end, not live, next. The flags that gate it.
2. **Primer:** glossary of domain objects with file paths, and how any vendor shapes the design.
3. **Already on the base branch:** existing architecture in a few bullets with file paths.
4. **The PRs:** one card each - link, ticket, state, one or two sentences. Open PRs look visibly different.
5. **System map:** an SVG of how the new pieces plug into the existing flow.
6. **One section per logical part:** the problem, key models and contracts with short excerpts, behavior step by step, decisions and why, edge cases and failures, tables for mappings and defaults. A real payload in `<details>`, and a shell snippet when the PRs' manual tests show one.
7. **What runs today:** each path as live, tests only, stub or not built, plus how to roll back.
8. **Coming next:** open follow-ups, labelled not merged.
9. **Gaps and things to watch:** item, location, status.
10. **File map and tests:** touched files mapped to sections, what each test file covers, the command to run them.

Rules:

- Exact identifiers in `<code>`, so readers can grep them. Full PR links.
- Don't invent anything. Label illustrative values, and prefer real payloads.
- Replace personal data (emails, IPs, SSNs, tokens) with placeholders.
- Utilitarian design: sticky contents on wide screens, about 70ch column, color tokens with dark mode, tables in scroll containers, status pills.

Diagrams: 3-6 for a multi-PR release, each showing a mechanism prose would make the reader assemble.

- Inline `<svg>` with `viewBox`, `width:100%`, in an `overflow-x:auto` wrapper.
- One encoding each for new, existing, external and stubbed, with a legend when it repeats.
- Label every arrow with a verb or condition.
- The `<figcaption>` and `aria-label` state the one claim the figure makes.

## Phase 3 - Publish and report

- Save as `.planning/reviews/<ticket>/overview.html`, with a 2-4 word `<title>` naming the feature. Publish with the Artifact tool, and keep the URL in `notes.md`.
- Reply with the link, what the page covers, the top findings, and that it's private until shared.
- More PRs merged later: redo Phase 1 for them and publish to the same URL.
