---
id: 9
slug: unique-viewers-per-title
title: Unique viewers per title
difficulty: easy
categories: [aggregation, dedup, joins]
domain: streaming
ordered: false
hints:
  - Every title must appear, even one nobody has played, so start from titles and outer-join the plays.
  - A viewer who plays a title five times is still one viewer. COUNT(DISTINCT …) counts each value once.
  - COUNT(*) counts the row an outer join produces for an unplayed title; COUNT(p.play_id) doesn't.
added: 2026-12-06
---

Halcyon Reel's content team wants to see how widely each title is watched, not just how often.

Every row in `plays` is one playback started by one viewer. A viewer who rewatches a title, or
stops and resumes it, has several plays of it but is still **one viewer** of that title.

For every title in the catalogue, report how many different viewers have played it and how many
plays it has in total. Titles that nobody has played yet must still be listed, with 0 in both
counts.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `title_id` | the title |
| `name` | its name |
| `unique_viewers` | number of different viewers with at least one play of the title |
| `plays` | total number of plays of the title |

Return one row per title in `titles`. Row order doesn't matter.
