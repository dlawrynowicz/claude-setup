---
name: write-product-doc
description: MUST use when writing or updating product requirements docs - what Product decided, who confirmed it, and when. Use for documenting a domain area, capturing grooming decisions, or building requirements from the code.
argument-hint: <domain area or meeting notes>
---

# write-product-doc

The source of truth for what Product decided. Every requirement says who confirmed it - without a source it's an opinion.

## Before you start

- Read [SHARED.md](../SHARED.md) - voice, "Documentation voice", "Handing text over".
- Read [examples/good-product-docs.md](examples/good-product-docs.md).
- Read the existing doc for this domain first and add to it; check the code only for what's missing.

## The doc

```markdown
# <Domain area>

> Work in progress: Product's requirements and how they work today.

## Product requirements
### <Domain section, e.g. Renewal>
#### <Topic, e.g. Carry-over>
- Requirement
  - Example, when the behavior isn't obvious (Given/When/Then)
  - Source: confirmed by <name> during <event> on <date> / <ticket link>

## Data model
### <Concept>
A concrete example with real records: "a Pro plan with two add-ons creates..."

## Technical notes
### <Topic>
Fields, code references, logic engineers need.
```

Small domains may only need Product requirements. Sections follow the domain (transaction type, concept), not tickets or features.

## Writing it

- One requirement per bullet, with its source.
- Several scenarios behaving differently - a table, not repeated bullets. "If X and Y, then Z" with several inputs - a decision table.
- Say what we **don't** support, so nobody spends a day looking for it.
- Keep "what Product wants" apart from "what the code does".
- Gaps stay visible, each with an owner:
  - `> **Unconfirmed** - needs Product sign-off. @Max to confirm.`
  - `> **TODO** - no requirements yet for <topic>.`
  - `> **Contradiction** - conflicts with <requirement>.`

## Done when

- Every requirement has a source, and every gap has an owner.
