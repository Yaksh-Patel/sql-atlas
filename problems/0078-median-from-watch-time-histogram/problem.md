---
id: 78
slug: median-from-watch-time-histogram
title: Median watch time from a histogram
difficulty: hard
categories: [percentiles, running-totals, window-functions]
domain: streaming
ordered: false
hints:
  - Picture the plays lined up from shortest to longest. A bucket of 40 plays at 25 minutes fills 40 consecutive places in that line. A running total of plays, in minute order, tells you the last place each bucket fills.
  - With n plays, the middle places are (n + 1) / 2 and n / 2 + 1 in integer division (the same place when n is odd). The value at a place is the minutes of the first bucket whose running total reaches it.
  - "SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) gives the running total; then (MIN(minutes_watched) FILTER (WHERE plays_so_far >= (total_plays + 1) / 2) + MIN(minutes_watched) FILTER (WHERE plays_so_far >= total_plays / 2 + 1)) / 2.0."
added: 2026-12-10
---

Halcyon Reel's raw `plays` table has grown too big to scan for every dashboard refresh, so a
nightly job now keeps a **histogram** instead. `watch_time_histogram` has one row per genre per
whole minute: `plays` is how many plays in that genre ran for `minutes_watched` minutes (the
watch time rounded down to a whole minute). The counts are large; one bucket can hold tens of
thousands of plays.

The job creates a bucket the first time it sees a play of that length and never deletes it. When
plays are later removed (test accounts, fraud), a bucket can drop to **0 plays**, and a genre can
end up with every bucket at 0.

The analytics team wants the **median minutes watched per play** for each genre, worked out from
the histogram as if every play were listed on its own:

- Line up the genre's n plays from shortest to longest. A bucket with `plays` = 40 contributes 40
  plays of `minutes_watched` minutes.
- If n is odd, the median is the minutes of the play in the middle, at place (n + 1) / 2
  counting from 1.
- If n is even, the median is the **average of the two middle plays**, at places n / 2 and
  n / 2 + 1. It can end in `.5`: middle plays of 22 and 47 minutes give `34.5`.
- A genre whose buckets all hold 0 plays has no median: report it with `total_plays` = `0` and
  `median_minutes` NULL.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `genre` | the genre |
| `total_plays` | n, the genre's total number of plays (an integer) |
| `median_minutes` | the median minutes watched, as a number (`41`, `34.5`), not rounded; NULL when `total_plays` is 0 |

Return one row per genre that appears in `watch_time_histogram`. Row order doesn't matter.
