---
id: 19
slug: note-sharing-funnel
title: Signup-to-share funnel for March signups
difficulty: medium
categories: [funnels, ctes, case-when]
domain: product-analytics
ordered: false
hints:
  - Build one row per March signup first (start from `users`, so people with no events still count), with the time of their first `note_create` and the time of their latest `note_share`.
  - A user reaches step 3 if some share comes after their first note, which is the same as their latest share coming after their first note. Count users, never events, and multiply by `100.0` before dividing.
  - "MIN(CASE WHEN e.event_type = 'note_create' THEN e.occurred_at END) AS first_create, then COUNT(CASE WHEN last_share > first_create THEN 1 END) AS shared_note"
added: 2026-12-06
---

Fieldnote's growth team wants to see how far people who signed up in March 2024 get through the
app's core loop: sign up, write a note, share a note.

The **cohort** is every user in `users` whose `signed_up_at` falls in March 2024: from the start
of 1 March 2024 to the end of 31 March 2024 (`signed_up_at` is a UTC timestamp with a time of
day). Users who signed up at any other time are ignored, together with all their events.

For a cohort user, the three funnel steps are:

1. **Signed up**: every cohort user reaches this step, including users with no events at all.
2. **Created a note**: the user has at least one `note_create` event.
3. **Shared a note**: the user created a note (step 2) **and** has at least one `note_share` event
   that happened strictly later than their **first** `note_create`. Fieldnote lets people share
   team notes that someone else wrote, so a share before the user's first note doesn't count; a
   share after it does, even if the user also shared earlier.

Events are counted whenever they happened (also after March). Each step counts **users**, not
events: a user with ten notes counts once.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `signed_up` | number of users at step 1 |
| `created_note` | number of users at step 2 |
| `shared_note` | number of users at step 3 |
| `create_rate_pct` | `ROUND(100.0 * created_note / signed_up, 1)`: step 2 as a percentage of step 1, a `numeric` with one decimal (`71.4`, `0.0`) |
| `share_rate_pct` | `ROUND(100.0 * shared_note / created_note, 1)`: step 3 as a percentage of step 2, also with one decimal |

Return exactly **one row**. When a percentage's denominator is 0 (no cohort users, or no one who
created a note), that percentage is NULL; the counts are then 0 as usual.
