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
  - A user seen in both variants has two different variants among their rows, so keep only the users with exactly one. Then ask once per user whether any purchase came at or after that first exposure, so a user who bought twice still converted once.
  - "GROUP BY user_id HAVING COUNT(DISTINCT variant) = 1, with MIN(exposed_at) AS first_exposed_at; then EXISTS (… e.event_type = 'upgrade_purchase' AND e.occurred_at >= first_exposed_at)"
added: 2026-12-10
---

Fieldnote is testing a new upgrade page in the experiment `upgrade_page_annual`. Variant
`control` shows the current page and variant `annual_first` shows the yearly price first. The
product team wants the readout: in each variant, how many users bought an upgrade?

`experiment_exposures` has a row each time a user was shown an experiment; other experiments
play no part here. A purchase is an `events` row with `event_type` `upgrade_purchase`.

- A user is **in** the experiment if they have at least one `upgrade_page_annual` exposure. They
  count once, in the variant they saw. A bug showed a few users both variants: leave those users
  out entirely.
- A user **converted** if they have at least one purchase at or after their first exposure to the
  experiment, however much later. Purchases before it don't count.

For example, a user first shown `control` at 09:00 on 2 June, who bought at 08:59 that day and
again on 30 June, is one converted `control` user.

| Column | Meaning |
|---|---|
| `variant` | the variant's name |
| `users` | the number of users in the variant |
| `converted` | how many of them converted |
| `conversion_pct` | `converted` as a percentage of `users`, rounded to 1 decimal place |

One row per variant with at least one user left. Order by `variant`, alphabetically.
