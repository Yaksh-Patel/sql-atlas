---
id: 8
slug: longest-documentaries
title: Five longest documentaries of the late 2010s
difficulty: easy
categories: [filtering]
domain: streaming
ordered: true
hints:
  - Filter on genre, release year (both 2015 and 2019 included) and a known runtime before you sort.
  - In a highest-first sort Postgres puts blank (NULL) values first, so a title with no runtime would jump to the top unless you leave it out. A second sort key decides who makes the cut on a tie.
  - ORDER BY runtime_minutes DESC, title_id LIMIT 5
added: 2026-12-06
---

Halcyon Reel's editors are building a "Settle in" row on the home screen: the five longest
documentaries released from **2015 to 2019**.

In `titles`, consider titles whose `genre` is `documentary` and whose `release_year` is 2015 to
2019, both years included. Titles with no runtime recorded yet (`runtime_minutes` is NULL) can't
be ranked by length and are left out.

Return the five longest of those documentaries; if fewer than five qualify, return all of them.
Rank by `runtime_minutes`, longest first, then by `title_id`, lowest first, and that same rule
settles a tie at the cut-off, so there are never more than five rows. For example, if the fifth,
sixth and seventh longest all run 112 minutes, only the one with the lowest `title_id` of the
three makes the list.

| Column | Meaning |
|---|---|
| `title_id` | the title |
| `name` | its name |
| `release_year` | its release year |
| `runtime_minutes` | its runtime in minutes |

One row per title. Order by `runtime_minutes`, longest first, then by `title_id`, lowest first.
