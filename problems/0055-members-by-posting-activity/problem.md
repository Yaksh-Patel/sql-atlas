---
id: 55
slug: members-by-posting-activity
title: Members by posting activity
difficulty: easy
categories: [ctes, aggregation, case-when]
domain: social
ordered: false
hints:
  - Work in two steps. First a CTE with one row per member and how many posts they made in October; then, in the outer query, label each member and count the members per label.
  - Members who posted nothing in October still need a row with 0, so start from `users` and LEFT JOIN `posts`. Conditions on the posts (dates, deleted) go in the join's `ON`, not in `WHERE`, or they throw those members away again.
  - "COUNT(p.post_id) gives 0 for a member with no matching post, where COUNT(*) would give 1. Then CASE WHEN posts = 0 THEN 'none' WHEN posts <= 2 THEN 'light' ELSE 'regular' END."
added: 2026-12-09
---

Lumenreed's community team wants a quick picture of how much its members posted in **October
2025**: how many posted nothing, how many posted a little, and how many posted regularly.

A **member** is a row in `users` whose `account_status` is `active` and who joined before the
end of October (`joined_at` before `2025-11-01 00:00:00`). Deactivated accounts and people who
joined later are left out entirely.

A member's **October posts** are their rows in `posts` with `posted_at` from
`2025-10-01 00:00:00` up to but not including `2025-11-01 00:00:00`. Every kind of post counts,
replies included. A post that has since been deleted (`deleted_at` is not NULL) doesn't count,
whenever it was deleted.

Put each member in one activity group by their number of October posts:

| Group | October posts |
|---|---|
| `none` | 0 |
| `light` | 1 or 2 |
| `regular` | 3 or more |

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `activity` | the group: `none`, `light` or `regular` (text, lower case) |
| `members` | how many members are in the group (an integer) |

Return one row per group that has at least one member; a group with no members gets no row.
Row order doesn't matter.
