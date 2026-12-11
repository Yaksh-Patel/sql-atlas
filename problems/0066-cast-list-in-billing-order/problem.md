---
id: 66
slug: cast-list-in-billing-order
title: Cast list for each title, in billing order
difficulty: easy
categories: [strings, aggregation, joins]
domain: streaming
ordered: true
hints:
  - "One output row per title, built from many credit rows. Which aggregate glues text values from several rows into one string, and which join keeps a title that has no credits at all?"
  - "An aggregate that builds a string can take its own sort order inside the brackets. Without it, the names come out in whatever order the rows happen to be read."
  - "STRING_AGG(c.performer, ', ' ORDER BY c.billing_position), over titles LEFT JOIN cast_credits, grouped by title."
added: 2026-12-10
---

Halcyon Reel is redesigning its title pages for dramas released from 2021 to 2023. Under each
title's name the page shows one line of cast: the performers' names in the order they are billed.

`billing_position` is a performer's place in a title's credits: 1 is top-billed, and smaller
numbers come first. Positions can skip numbers (1, 2, 5), and the credits were loaded in no
particular order. Two titles can share a name (a remake keeps its original's name), so each
`title_id` is its own title.

List every title whose `genre` is `drama` and whose `release_year` is from 2021 to 2023, both
years included, with its cast line. For example, a title crediting Rhea Moss at 5, Joel Tan at 1
and Ines Varga at 2 has the cast line `Joel Tan, Ines Varga, Rhea Moss`.

| Column | Meaning |
|---|---|
| `title_id` | the title |
| `name` | the title's name |
| `cast_list` | its performers in billing order, joined into one text value with a comma and a space between names; blank (NULL) when the title has no credits |

One row per qualifying title, including titles with no credits. Order by `title_id`, lowest
first.
