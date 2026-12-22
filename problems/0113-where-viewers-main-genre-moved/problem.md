---
id: 113
slug: where-viewers-main-genre-moved
title: Where viewers' main genre moved
difficulty: medium
categories: [ranking, window-functions, joins, ctes]
domain: streaming
ordered: true
hints:
  - "Work in two steps. First find one main genre per viewer per quarter: total the watch time by viewer, quarter and genre, then keep the top genre of each viewer and quarter. Then put each viewer's two quarters side by side and count the pairs."
  - "The report starts from the viewers who have a main genre in the first quarter, and every one of them has to be counted somewhere. Think about what happens to a viewer with nothing in the second quarter when you put the two quarters side by side."
  - "ROW_NUMBER() OVER (PARTITION BY viewer_id, quarter ORDER BY watched DESC, genre) = 1 picks the main genre. Then FROM q1 LEFT JOIN q2 USING (viewer_id), with COALESCE(q2.genre, 'none')."
added: 2026-12-22
---

Halcyon Reel's content team wants to know how tastes shifted between the first and the second
quarter of 2025: which genre each viewer mostly watched before, and which one after.

A viewer's **main genre** in a quarter is the genre with the most watch time (`seconds_watched`),
added up over all their plays of titles in that genre. If genres tie on watch time, the one that
comes first alphabetically is the main genre. A viewer with no watch time in a quarter has no main
genre for it; a play whose `seconds_watched` is blank (NULL) adds nothing.

The first quarter runs from 1 January to 31 March 2025 and the second from 1 April to 30 June 2025,
whole days included. A play belongs, in full, to the quarter in which it started.

Take every viewer who has a main genre in the first quarter, and count them by the genre they moved
from and to. Viewers who kept the same genre are counted too, and those with no main genre in the
second quarter moved to `none`. For example, a viewer with 100 minutes of drama and 90 of comedy in
the first quarter, then 40 minutes of comedy and nothing else in the second, moved from `drama` to
`comedy`.

| Column | Meaning |
|---|---|
| `from_genre` | main genre in the first quarter |
| `to_genre` | main genre in the second quarter, or `none` |
| `viewers` | how many viewers made that move |

One row per pair of genres that at least one viewer has. Order by `from_genre` alphabetically, then
by `viewers`, highest first, then by `to_genre` alphabetically.
