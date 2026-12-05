---
id: 25
slug: median-watch-time-by-genre
title: Median watch time per play, by genre
difficulty: medium
categories: [percentiles, aggregation, joins]
domain: streaming
ordered: false
hints:
  - Join each play to its title to get the genre, keep only plays with a known duration, and group by genre. A median is not an average.
  - Postgres has ordered-set aggregates for percentiles. One of them interpolates between neighbouring values; the other always returns a value from the list.
  - ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2). ROUND with a number of places needs a numeric, and the percentile comes back as double precision.
added: 2026-12-06
---

Halcyon Reel's content team suspects that a few marathon sessions make some genres look more
engaging than they are. Instead of the average, they want the **typical** play: the median watch
time, alongside the 90th percentile.

Each row in `plays` is one playback. `seconds_watched` is how long it ran, in seconds; it is NULL
when the app never reported it. Plays with an unknown duration are left out completely: they
don't count as 0, and they don't count as plays. A play's genre is the `genre` of its title.

Every play counts on its own, even when the same viewer played the same title several times: the
percentiles are over **plays**, not viewers.

For each genre, take the known durations of its plays and compute two **continuous
(interpolated) percentiles**. Sort the genre's n durations from shortest to longest; the
p-th percentile sits at position 1 + p × (n − 1) in that list, counting from 1. When the position
falls between two entries, interpolate linearly: for position 2.7, take the 2nd value plus 0.7 of
the gap to the 3rd. So the median (p = 0.5) of an even number of plays is the mean of the middle
two, and the 90th percentile (p = 0.9) of four plays sits at position 3.7.

Report both percentiles in **minutes** (seconds / 60), rounded to 2 decimal places with
`ROUND(…, 2)` as a `numeric` (for example `42.00` or `17.35`). Round only the final minute value.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `genre` | the genre |
| `plays` | number of plays in the genre with a known duration |
| `median_minutes` | the median duration of those plays, in minutes |
| `p90_minutes` | the 90th percentile duration of those plays, in minutes |

Return one row per genre that has at least one play with a known duration. Genres with no plays,
or only plays of unknown duration, don't appear. Row order doesn't matter.
