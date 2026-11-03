# Good PR descriptions

The register the team accepts: short, the person and the moment named, plain verbs. The domain is a generic subscription-billing product - copy the **shape**, not the subject.

## Backend fix with an e2e

```markdown
# What?
* When an admin picks a public holiday as the renewal date, the customer now sees that date. We only recalculate it if they change the plan, seats or billing period.
* New subscriptions without a renewal date get one that already skips holidays.
* Playwright test for the whole flow: admin sets a holiday renewal date, customer opens the checkout, sees it, changes the billing period, sees the adjusted one.

# Why?
* Any price refresh used to recalculate the renewal date and throw away the admin's choice.
* Self-serve signups were relying on that recalculation to fix the date, so subscriptions have to get it right from the start.

# How was this tested?
* 8 new unit tests, 206 green in the touched suites.
* The e2e passes with the fix and fails with the bug from the ticket without it.

# Notes
* Upgrades and plan switches still create renewal dates on holidays. Same problem, separate ticket.
* Goes with the frontend PR.
```

## Frontend fix (same ticket)

```markdown
# What?
* Checkout shows the renewal date from the subscription until the customer changes the plan, seats or billing period. After that we show the adjusted one, same as before.
* Changing the billing period right after the page loads now refetches the renewal date. Before, the second request was dropped.

# Why?
* The page always showed the holiday-adjusted date, even when the admin had picked a holiday on purpose.

# How was this tested?
* 5 new unit tests on the billing period selector. Full flow covered by the Playwright test in the backend PR.

# Notes
* Adds a `data-testid` on the renewal date text for the e2e.
```

## The drafts that were rejected first, and why

| Rejected | Accepted | What changed |
|---|---|---|
| "A renewal date an admin kept on a holiday closure stays on the subscription through the customer's first visit to Checkout." | "When an admin picks a public holiday as the renewal date, the customer now sees that date." | Person + moment + "now"; no "kept on a holiday closure", no "stays through" |
| "Once the customer changes any of the three, the holiday lookup drives the text again." | "After that we show the adjusted one, same as before." | Plain verb, no "lookup drives the text" |
| "A billing period picked while the previous lookup is still pending is no longer dropped - we ignore the stale answer instead of locking new requests." | "Changing the billing period right after the page loads now refetches the renewal date. Before, the second request was dropped." | What the user does, then "Before, ..." |
| "The lock on pending lookups surfaced in the e2e" | (cut) | Session history, not something the reviewer needs |
| "Pre-existing, follow-up ticket." | "Same problem, separate ticket." | Spoken, not labelled |
