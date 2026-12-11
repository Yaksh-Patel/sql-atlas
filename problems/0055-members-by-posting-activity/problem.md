---
id: 55
slug: members-by-posting-activity
title: Members by posting activity
difficulty: easy
categories: [ctes, aggregation, case-when]
domain: social
ordered: false
hints:
  - "Fix the grain first: one row per member holding their number of October posts. Then label each row and count members per label."
  - "Members with no October posts still need a count of 0, so start from `users`. The conditions on the posts (dates, deleted) belong in the join to `posts`, not in a filter after it, or those members drop out again."
  - "COUNT(p.post_id) after a LEFT JOIN whose ON holds the post conditions gives 0, where COUNT(*) gives 1. Then CASE WHEN posts = 0 THEN 'none' WHEN posts <= 2 THEN 'light' ELSE 'regular' END."
added: 2026-12-09
---

Lumenreed's community team wants a quick picture of how much its members posted in October
2025: how many posted nothing, how many a little, and how many regularly.

A **member** is a row in `users` whose `account_status` is `active` and who joined before 00:00
on 1 November 2025. A member's **October posts** are their rows in `posts` from 00:00 on
1 October 2025 up to, but not including, 00:00 on 1 November 2025. Every kind of post counts,
replies included. A post that has since been deleted (`deleted_at` is filled in) never counts.

Put each member in one group by their October posts: `none` for 0, `light` for 1 or 2, and
`regular` for 3 or more. For example, a member with three October posts, one of them deleted,
is `light`; a member who joined at 22:00 on 31 October and hasn't posted is `none`.

| Column | Meaning |
|---|---|
| `activity` | the group: `none`, `light` or `regular` |
| `members` | how many members are in it |

One row per group that has at least one member. Row order doesn't matter.
