---
id: 95
slug: conversion-by-experiment-variant
title: Conversion by experiment variant
difficulty: easy
categories: [funnels, aggregation, having]
domain: product-analytics
ordered: true
hints:
  - Build one row per user in the experiment first, with their variant and the time they first saw it. Count users, never exposure rows.
  - "A user seen in both variants has two different variants in their rows; `HAVING COUNT(DISTINCT variant) = 1` keeps only the others. A purchase counts only if it happened at or after that first exposure, and a user who bought twice still converted once."
  - "GROUP BY user_id HAVING COUNT(DISTINCT variant) = 1, with MIN(exposed_at) AS first_exposed_at; then EXISTS (… e.event_type = 'upgrade_purchase' AND e.occurred_at >= first_exposed_at)"
added: 2026-12-10
---

Fieldnote is testing a new upgrade page. In the experiment `upgrade_page_annual`, half the users
see the current page (variant `control`) and half see a page that shows the yearly Plus price
first (variant `annual_first`). The product team wants the readout: in each variant, how many
users bought an upgrade?

- `experiment_exposures` has one row each time a user was shown an experiment: which
  `experiment`, which `variant` they saw, and when (`exposed_at`). A user sees the upgrade page
  many times, so the same user and variant can have many rows. The table also holds other
  experiments, which play no part here.
- `events` has one row per tracked event. A purchase of a paid plan is an event with
  `event_type = 'upgrade_purchase'`; other event types don't matter here.

The rules for the readout:

- A user **is in** the experiment if they have at least one `upgrade_page_annual` exposure. Each
  user counts **once**, in the variant they saw, however many times they saw it.
- A bug in the web client put a few users in **both** variants. They saw both pages, so they
  tell us nothing: **leave them out entirely** (from both variants' users and purchases).
- A user **converted** if they have at least one `upgrade_purchase` event **at or after their
  first exposure** to the experiment (a purchase in the same second as that exposure counts).
  A purchase before it was made before they saw either page, so it doesn't count; if the same
  user bought again after their first exposure, that later purchase does. A user who bought
  several times after it is still one converted user.
- There is no end date: a purchase any time after the first exposure counts.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `variant` | the variant's name, as stored (`annual_first`, `control`) |
| `users` | the number of users in the variant (an integer) |
| `converted` | how many of them converted (an integer) |
| `conversion_pct` | `converted` as a percentage of `users`, rounded to 1 decimal place (2 out of 3 is `66.7`) |

Return one row per variant that has at least one user left after the rules above. Order the
rows by `variant` ascending (`ORDER BY variant`).
