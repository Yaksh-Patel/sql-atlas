---
id: 66
slug: cast-list-in-billing-order
title: Cast list for each title, in billing order
difficulty: easy
categories: [strings, aggregation, joins]
domain: streaming
ordered: true
hints:
  - One output row per title, built from many credit rows. Which aggregate glues text values from several rows into one string, and which join keeps a title that has no credits at all?
  - An aggregate that builds a string can take its own ORDER BY inside the brackets. Without it, the names come out in whatever order the rows happen to be read.
  - "STRING_AGG(c.performer, ', ' ORDER BY c.billing_position), over titles LEFT JOIN cast_credits, grouped by title."
added: 2026-12-10
---

Halcyon Reel is redesigning its title pages for **dramas released from 2021 to 2023**. Under each
title's name the page shows one line of cast, the performers' names in the order they are billed
in the credits: `Mara Quist, Idris Fenwick, Lotte Brand`.

`titles` has one row per catalogue title. `cast_credits` has one row per performer credited on a
title. `billing_position` is the performer's place in the credits: 1 is top-billed, and a smaller
number always comes first. The positions within a title are unique but can skip numbers (1, 2,
5), and the credits were loaded in no particular order. A performer is credited at most once per
title. Some titles have no credits loaded yet.

Two titles can share a name (a remake keeps its original's name), so identify titles by
`title_id`.

Include every title whose `genre` is `drama` and whose `release_year` is between 2021 and 2023,
**both years included**.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `title_id` | the title |
| `name` | the title's name |
| `cast_list` | the title's performers in billing order (smallest `billing_position` first), joined into one `text` value with a comma and a space between names (`', '`), and nothing before the first or after the last. NULL when the title has no credits. |

Return one row per qualifying title, titles with no credits included, ordered by `title_id`
ascending (`ORDER BY title_id`).
