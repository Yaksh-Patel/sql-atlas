---
id: 78
slug: median-from-watch-time-histogram
title: Median watch time from a histogram
difficulty: hard
categories: [percentiles, running-totals, window-functions]
domain: streaming
ordered: false
hints:
  - "Picture the plays lined up from shortest to longest. A bucket of 40 plays at 25 minutes fills 40 consecutive places in that line. A running total of plays, in minute order and within each genre, tells you the last place each bucket fills."
  - "With n plays, the middle places are (n + 1) / 2 and n / 2 + 1 in whole-number division (the same place when n is odd). The value at a place is the minutes of the first bucket whose running total reaches it. Averaging two whole numbers needs a decimal division to keep the half."
  - "SUM(plays) OVER (PARTITION BY genre ORDER BY minutes_watched) gives the running total; then (MIN(minutes_watched) FILTER (WHERE plays_so_far >= (total_plays + 1) / 2) + MIN(minutes_watched) FILTER (WHERE plays_so_far >= total_plays / 2 + 1)) / 2.0."
added: 2026-12-10
---

Halcyon Reel's raw `plays` table has grown too big to scan on every dashboard refresh, so a
nightly job keeps a histogram instead. The analytics team wants the median minutes watched per
play for each genre, worked out from that histogram.

`watch_time_histogram` has one row per genre per whole minute: `plays` is how many plays in that
genre lasted `minutes_watched` minutes. Counts can be in the tens of thousands. Buckets are never
deleted, so when plays are removed (test accounts, fraud) a bucket can hold 0 plays, and a genre
can have every bucket at 0.

Work out the median as if every play were listed on its own. Line up the genre's n plays from
shortest to longest. If n is odd, the median is the play in the middle; if n is even, it is the
average of the two middle plays, which can end in .5. A genre with no plays has no median.

For example, a genre with 3 plays at 10 minutes, 0 at 20, 2 at 30 and 1 at 50 has 6 plays; the
two middle plays are the third (10 minutes) and the fourth (30 minutes), so the median is 20.
Middle plays of 30 and 45 minutes would give 37.5.

| Column | Meaning |
|---|---|
| `genre` | the genre |
| `total_plays` | n, the genre's total number of plays |
| `median_minutes` | the median minutes watched, not rounded; blank (NULL) when `total_plays` is 0 |

One row per genre in `watch_time_histogram`. Row order doesn't matter.
