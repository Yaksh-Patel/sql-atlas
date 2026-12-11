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
  - Every month must appear even when it has no plays, so build the six months first and attach the plays to them, keeping months with no match. Match on full dates, not month numbers, which repeat every year.
  - "COUNT(p.play_id) FILTER (WHERE p.device = 'tv') AS tv. Counting a column from plays skips the empty row of a quiet month, so it gives 0 rather than 1 or NULL."
added: 2026-12-06
---

Halcyon Reel's product team is deciding where to spend next year's app budget and wants a simple
half-year table: how many plays each device type started, month by month, from **January to
June 2025**.

Each row in `plays` is one playback started, on a `device` that is `tv`, `mobile`, `tablet` or
`web`. A play belongs to the calendar month of its `started_at` (UTC, with a time of day). The
half-year runs from 00:00 on 1 January 2025 up to, but not including, 00:00 on 1 July 2025;
plays at any other time, including the same months of other years, are ignored.

For example, if January 2025 has two TV plays, a mobile play at 00:00 on 1 January and a web
play at 23:59 on 31 January, its row is 2025-01-01, 2, 1, 0, 1, 4. A month with no plays at all
still has a row, with 0 in every column.

| Column | Meaning |
|---|---|
| `month` | the first day of the month (a date, not a timestamp: `2025-01-01`) |
| `tv` | plays started on a TV that month |
| `mobile` | plays started on a phone that month |
| `tablet` | plays started on a tablet that month |
| `web` | plays started in a web browser that month |
| `total` | all plays started that month |

Every count is 0 when there is nothing to count, never blank (NULL). Exactly six rows, one per
month. Order by `month`, earliest first.
