---
id: 19
slug: note-sharing-funnel
title: Signup-to-share funnel for March signups
difficulty: medium
categories: [funnels, ctes, case-when]
domain: product-analytics
ordered: false
hints:
  - Build one row per March signup first, starting from `users` so people with no events still count, holding the time of their first `note_create` and the time of their latest `note_share`.
  - A user reaches step 3 when some share comes after their first note, which is the same as their latest share coming after it. Count users, never events, and remember that dividing two whole-number counts drops the fraction.
  - "COUNT(CASE WHEN last_share > first_create THEN 1 END) AS shared_note, and ROUND(100.0 * shared_note / NULLIF(created_note, 0), 1) for the rate."
added: 2026-12-06
---

Fieldnote's growth team wants to see how far people who signed up in March 2024 get through the
app's core loop: sign up, write a note, share a note.

The **cohort** is every user in `users` whose `signed_up_at` (UTC, with a time of day) is from
00:00:00 on 1 March 2024 up to, but not including, 00:00:00 on 1 April 2024. Everyone else, and
all their events, is ignored. Events count whenever they happened, including after March.

The funnel steps, each counting **users**, not events:

1. **Signed up**: every cohort user, including those with no events.
2. **Created a note**: at least one `note_create` event.
3. **Shared a note**: created a note, and has a `note_share` event strictly later than their
   **first** `note_create`. People can share team notes someone else wrote, so a share before
   the first note doesn't count. For example, a user who shares on 9 March and writes their
   first note on 11 March stops at step 2; if they share again on 12 March, they reach step 3.

| Column | Meaning |
|---|---|
| `signed_up` | users at step 1 |
| `created_note` | users at step 2 |
| `shared_note` | users at step 3 |
| `create_rate_pct` | step 2 as a percentage of step 1, rounded to 1 decimal place (5 of 7 is 71.4) |
| `share_rate_pct` | step 3 as a percentage of step 2, rounded to 1 decimal place |

Exactly one row. A percentage whose base is 0 is blank (NULL); the counts are then 0.
