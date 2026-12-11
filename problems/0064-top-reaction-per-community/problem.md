---
id: 64
slug: top-reaction-per-community
title: Each community's top reaction
difficulty: hard
categories: [json, aggregation, ranking]
domain: social
ordered: true
hints:
  - "Turn each post's `reactions` object into one row per key, with a JSON function that returns rows, in a lateral join. Then it is an ordinary table of (community, reaction, tally): sum per community and reaction, and rank within each community."
  - "Read each tally as text: a JSON number and a JSON string of digits then look the same, and JSON `null` becomes SQL NULL. Cast to a whole number before summing. A reaction whose tallies are all null sums to NULL, and NULL comes first when you sort highest first, so keep only totals above 0 before ranking. Tied reactions must all keep rank 1."
  - "CROSS JOIN LATERAL jsonb_each_text(p.reactions) AS r(reaction, tally), then HAVING SUM(r.tally::int) > 0, and keep RANK() OVER (PARTITION BY community_id ORDER BY total DESC) = 1."
added: 2026-12-09
---

Lumenreed wants a badge on each community's page showing the reaction its members use most, for
example "most often: helpful".

Each post's `reactions` is a JSON object of tallies by reaction name, such as
`{"like": 12, "laugh": 3, "helpful": "8", "wow": null}`. Which keys appear varies from post to
post, and a post nobody reacted to has `{}`. A tally is a whole number, 0 or more; an older
version of the app stored some as JSON strings of digits, so `"8"` means 8. A tally that failed
to load is JSON `null` and adds nothing.

A community's **total** for a reaction is the sum of that reaction's tallies over all the
community's posts. Its **top reaction** is the one with the highest total; reactions tied on
that total are all top. Only a total above 0 can be top, so a community with no total above 0
gets no rows.

For example, a community whose posts are `{"like": 4, "helpful": 9}`,
`{"helpful": "3", "like": 8}` and `{"wow": null}` has `helpful` and `like` tied on 12, so both
are top reactions; `wow` has no total.

| Column | Meaning |
|---|---|
| `community_id` | the community |
| `name` | its name, from `communities` |
| `reaction` | a top reaction's name, as written in the key |
| `total` | its total in that community, a whole number |

One row per community and top reaction. Order by `community_id`, lowest first, then by
`reaction` alphabetically.
