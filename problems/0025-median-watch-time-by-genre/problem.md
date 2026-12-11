---
id: 25
slug: median-watch-time-by-genre
title: Median watch time per play, by genre
difficulty: medium
categories: [percentiles, aggregation, joins]
domain: streaming
ordered: false
hints:
  - Bring in each play's genre from its title, keep only plays with a known duration, and group by genre. Every play counts on its own; don't total a viewer's plays first.
  - Postgres has ordered-set aggregates for percentiles. One interpolates between neighbouring values, the other always returns a value from the list; you want the first. Convert to minutes with decimals, not whole-number division.
  - "ROUND((PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY p.seconds_watched) / 60)::numeric, 2). ROUND to a number of places needs a numeric, and the percentile comes back as double precision."
added: 2026-12-06
---

Halcyon Reel's content team suspects that a few marathon sessions make some genres look more
engaging than they are. They want the **typical** play instead of the average: the median watch
time, alongside the 90th percentile.

Each row in `plays` is one playback; `seconds_watched` is how long it ran, or NULL when the app
never reported it. Plays of unknown duration are left out completely: they are neither plays
nor zeros. A known duration of 0 is a real play. A play's genre is its title's `genre`, and
every play counts on its own, even repeat plays by one viewer.

For each genre, sort the known durations from shortest to longest and number them from 1. The
percentile p (0.5 for the median, 0.9 for the 90th) sits at position 1 plus p times one less than
the number of plays; between two entries, interpolate linearly. For example, drama plays of
1,200, 3,000, 5,400 and 6,100 seconds have a median at position 2.5, halfway from 3,000 to 5,400:
4,200 seconds, or 70.00 minutes. The 90th percentile is at position 3.7, 5,400 plus 0.7 of the
gap to 6,100: 5,890 seconds, or 98.17 minutes.

| Column | Meaning |
|---|---|
| `genre` | the genre |
| `plays` | number of its plays with a known duration |
| `median_minutes` | the median duration, in minutes, rounded to 2 decimal places |
| `p90_minutes` | the 90th percentile duration, in minutes, rounded to 2 decimal places |

Round only the final minutes. One row per genre with at least one play of known duration. Row
order doesn't matter.
