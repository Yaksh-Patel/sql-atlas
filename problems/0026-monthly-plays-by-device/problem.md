---
id: 26
slug: monthly-plays-by-device
title: Monthly plays by device, first half of 2025
difficulty: medium
categories: [pivoting, case-when, dates]
domain: streaming
ordered: true
hints:
  - You need one row per month and one column per device. Group by the month only, and count each device inside the aggregate.
  - Every month must appear even when it has no plays, so build the six months first (generate_series works on dates) and outer-join the plays to them.
  - COUNT(p.play_id) FILTER (WHERE p.device = 'tv') AS tv. COUNT skips NULLs, so an empty month gives 0 rather than NULL.
added: 2026-12-06
---

Halcyon Reel's product team is deciding where to spend next year's app budget and wants a simple
half-year table: how many plays each device type started, month by month, from **January to
June 2025**.

Each row in `plays` is one playback started. `device` is one of `tv`, `mobile`, `tablet` or
`web`, and is never NULL. A play belongs to the calendar month of its `started_at` (a UTC
timestamp with a time of day), so a play at 23:59 on 31 January is in January, and one at
midnight on 1 July is outside the half-year. Plays from any other month, including the same
months of other years, are ignored.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `month` | the first day of the month, as a `date` (for example `2025-01-01`, not a timestamp) |
| `tv` | plays started on a TV in that month |
| `mobile` | plays started on a phone in that month |
| `tablet` | plays started on a tablet in that month |
| `web` | plays started in a web browser in that month |
| `total` | all plays started in that month |

Return exactly **six rows**, one per month from January to June 2025, even when a month has no
plays at all. A count with nothing to count is `0`, never NULL.

Order the rows by month, earliest first (`ORDER BY month`).
