---
id: 64
slug: top-reaction-per-community
title: Each community's top reaction
difficulty: hard
categories: [json, aggregation, ranking]
domain: social
ordered: true
hints:
  - "Turn each post's `reactions` object into one row per key with `jsonb_each_text` in a lateral join. Then it is an ordinary table of (community, reaction, tally): sum per community and reaction, and rank within each community."
  - "`jsonb_each_text` gives every tally as text, whether it was a JSON number or a string, and gives SQL NULL for JSON `null`; cast it to `int` before summing. A reaction whose tallies are all null sums to NULL, and NULL sorts first in a descending order, so keep only totals above 0 before ranking."
  - "SUM(r.tally::int) AS total ... HAVING SUM(r.tally::int) > 0, then RANK() OVER (PARTITION BY community_id ORDER BY total DESC) and keep rank 1: RANK gives every tied reaction rank 1, where ROW_NUMBER would keep only one."
added: 2026-12-09
---

Lumenreed wants to show a small badge on each community's page with the reaction its members
use most, for example "most often: helpful".

Each post in `posts` belongs to one community (`community_id`), and its `reactions` column is a
`jsonb` object with how many people reacted to it in each way:

```json
{"like": 12, "laugh": 3, "helpful": "8", "wow": null}
```

- Each key is a reaction name (lower-case text). Which keys appear varies from post to post. A
  post nobody has reacted to has `{}`.
- A tally is normally a whole JSON number, 0 or more. An older version of the app stored some
  tallies as JSON strings of digits: `"8"` means 8.
- A tally that failed to load is JSON `null`. Treat it as adding nothing.

A community's **total** for a reaction is the sum of that reaction's tallies over all of the
community's posts. Its **top reaction** is the one with the highest total. If several reactions
share the highest total, they are **all** top reactions. Only a total above 0 can be top: a
community where no reaction has a total above 0 (no posts, only `{}`, or only tallies of 0 or
null) gets no rows.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `community_id` | the community |
| `name` | its name, from `communities` |
| `reaction` | a top reaction's name (text, as written in the key) |
| `total` | its total in that community (an integer) |

Return one row per community and top reaction: a community with tied top reactions gets one row
for each. Order the rows by `community_id`, then by `reaction` alphabetically.
