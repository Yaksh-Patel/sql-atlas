---
id: 9
slug: unique-viewers-per-title
title: Unique viewers per title
difficulty: easy
categories: [aggregation, dedup, joins]
domain: streaming
ordered: false
hints:
  - Every title must appear, even one nobody has played, so start from `titles` and bring in the plays, keeping titles that have none.
  - Viewers and plays are counted at different grains. A viewer who plays a title five times is one viewer and five plays, so count each viewer once but every play.
  - "COUNT(DISTINCT p.viewer_id) and COUNT(p.play_id): counting a column from plays gives 0 for an unplayed title, where COUNT(*) would count the empty joined row as 1."
added: 2026-12-06
---

Halcyon Reel's content team wants to see how widely each title is watched, not just how often.

Each row in `plays` is one playback started by one viewer. A viewer who rewatches a title, or
stops and resumes it, has several plays of it but is still **one viewer** of that title.

For every title in the catalogue, report how many different viewers have played it and how many
plays it has in total. For example, a title played three times by viewer 3 and once by viewer 7
has 2 unique viewers and 4 plays; a title nobody has played has 0 and 0.

| Column | Meaning |
|---|---|
| `title_id` | the title |
| `name` | its name |
| `unique_viewers` | number of different viewers with at least one play of it |
| `plays` | total number of plays of it |

One row per title in `titles`, including titles with no plays. Row order doesn't matter.
