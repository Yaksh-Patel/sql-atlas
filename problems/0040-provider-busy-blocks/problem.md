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
  - "\"Still running\" means the latest end among all the earlier slots, not just the previous slot's end: a long slot can outlast several shorter ones after it. A running count of the slots that start a new block then numbers the blocks."
  - "Flag a new block unless `starts_at <= MAX(ends_at) OVER (PARTITION BY provider_id, starts_at::date ORDER BY starts_at, appointment_id ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING)`."
added: 2026-12-06
---

Willowbank Health's diaries let receptionists double-book a clinician, and longer sessions often
run alongside shorter ones. The scheduling team wants to see how much of each clinician's day is
actually spoken for, and how broken up it is.

Each appointment holds its provider from `scheduled_at` for `duration_min` minutes, up to but not
including the end: a 30-minute slot at 09:00 covers 09:00 up to 09:30. `cancelled` appointments
hold no time; every other status does. Every appointment starts and ends on the same date.

A **busy block** is a continuous stretch of one provider's day with no free time in it:
appointments of the same provider on the same date that overlap or **touch** (one ends at 09:30,
the next starts at 09:30) are in one block. Blocks never join different providers or different
days. A block runs from its earliest start to its latest end, so time covered by several
appointments counts once.

For example, a clinician has slots at 08:00 for 120 minutes, 08:30 for 30, 09:15 for 30 and
11:00 for 30. The first three make one block, from 08:00 to 10:00, and the last is a second
block: 2 blocks, 150 busy minutes, the longest 120.

For each provider and day, summarise the busy blocks.

| Column | Meaning |
|---|---|
| `provider_id` | the clinician |
| `day` | the calendar date, a date (not a timestamp) |
| `busy_blocks` | the number of busy blocks that day |
| `busy_minutes` | their total length in whole minutes: time covered by at least one appointment, counted once |
| `longest_block_minutes` | the length of the longest block, in whole minutes |

One row per provider per day with at least one appointment that isn't cancelled. Order by
`provider_id`, lowest first, then by `day`, earliest first.
