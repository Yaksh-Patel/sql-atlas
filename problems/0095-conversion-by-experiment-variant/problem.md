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

Fieldnote is testing a new upgrade page in the experiment `upgrade_page_annual`: variant
`control` shows the current page and `annual_first` shows the yearly price first. The product
team wants to know how many users in each variant bought an upgrade.

`experiment_exposures` has a row each time a user was shown an experiment; only
`upgrade_page_annual` exposures count. A purchase is an `events` row with `event_type`
`upgrade_purchase`.

- A user is **in** the variant they were shown, once however often they saw it. A bug showed a few
  users both variants: leave those users out entirely.
- A user **converted** if they have a purchase at or after their first exposure to the
  experiment.

For example, a user first shown `control` at 09:00 on 2 June, who bought at 08:59 that day and
again on 30 June, is one converted `control` user.

| Column | Meaning |
|---|---|
| `variant` | the variant's name |
| `users` | the number of users in the variant |
| `converted` | how many of them converted |
| `conversion_pct` | `converted` as a percentage of `users`, rounded to 1 decimal place |

One row per variant with at least one user left. Order by `variant`, alphabetically.
