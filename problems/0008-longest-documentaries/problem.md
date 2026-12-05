---
id: 8
slug: longest-documentaries
title: Five longest documentaries of the late 2010s
difficulty: easy
categories: [filtering]
domain: streaming
ordered: true
hints:
  - Filter on genre, release year (both ends included) and a known runtime before you sort.
  - In descending order Postgres puts NULLs first, so a title with no runtime would jump to the top unless you exclude it.
  - ORDER BY runtime_minutes DESC, title_id LIMIT 5. The second sort key decides who makes the cut on a tie.
added: 2026-12-06
---

Halcyon Reel's editors are building a "Settle in" row on the home screen: the five longest
documentaries released from **2015 to 2019**.

Using the `titles` table, consider titles whose `genre` is `documentary` and whose
`release_year` is between 2015 and 2019, **both years included**. Some titles have no runtime
recorded yet (`runtime_minutes` is NULL); they can't be ranked by length and are left out.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `title_id` | the title |
| `name` | its name |
| `release_year` | its release year |
| `runtime_minutes` | its runtime in minutes |

Return the five longest of those documentaries, one row per title. If fewer than five qualify,
return all of them.

Order the rows by `runtime_minutes` descending, then by `title_id` ascending
(`ORDER BY runtime_minutes DESC, title_id`). The same rule decides ties at the cut-off: if
several titles share the fifth-longest runtime, only the one with the lowest `title_id` is
included, so the answer never has more than five rows.
