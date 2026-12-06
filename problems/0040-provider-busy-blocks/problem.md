---
id: 40
slug: provider-busy-blocks
title: Busy blocks in a clinician's day
difficulty: hard
categories: [gaps-islands, window-functions, dates]
domain: healthcare
ordered: true
hints:
  - Turn each appointment into a start and an end, then merge slots that overlap or touch. Sort a provider's slots for one day by start time and ask, for each slot, whether anything earlier that day is still running when it starts.
  - "\"Still running\" means the latest end among all the earlier slots, not just the previous slot's end: a long slot can outlast several shorter ones after it."
  - "Flag a new block when the slot starts after MAX(ends_at) OVER (PARTITION BY provider_id, starts_at::date ORDER BY starts_at, appointment_id ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING), or when there is no earlier slot. A running SUM of the flags then numbers the blocks."
added: 2026-12-06
---

Willowbank Health's diaries let receptionists double-book a clinician, and longer sessions often
run alongside shorter ones. The scheduling team wants to see how much of each clinician's day is
actually spoken for, and how broken up it is.

Each appointment occupies its provider from `scheduled_at` up to `scheduled_at + duration_min`
minutes, as a half-open interval: a 09:00 slot of 30 minutes covers 09:00 up to, but not
including, 09:30. Ignore `cancelled` appointments; every other status (`scheduled`, `completed`,
`no_show`) holds the time.

A **busy block** is a continuous stretch of a provider's day with no free time in it. Merge any
appointments of the same provider on the same day that overlap, and also any that **touch**: if
one ends at 09:30 and another starts at 09:30, there is no free minute between them, so they are
one block. A slot that lies entirely inside a longer one adds nothing, and a long slot keeps its
block open past every shorter slot that starts while it is still running. A 15-minute gap or more
always separates two blocks.

Every appointment starts and ends on the same calendar date (clinics close at 21:00), so a day is
simply `scheduled_at::date`. Blocks never join different providers or different days.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `provider_id` | the clinician |
| `day` | the calendar date (a `date`) |
| `busy_blocks` | the number of busy blocks that day |
| `busy_minutes` | the total length of those blocks in minutes, as an integer: time covered by at least one appointment, counted once however many appointments overlap it |
| `longest_block_minutes` | the length of the longest block that day in minutes, as an integer |

Return one row per provider per day with at least one appointment that isn't cancelled; a day
whose appointments were all cancelled has no row. Order the rows by `provider_id`, then `day`.
