---
id: 49
slug: reshare-chains
title: How far each post was reshared
difficulty: hard
categories: [recursive-ctes, aggregation, ctes]
domain: social
ordered: false
hints:
  - Reshares of reshares can go any number of levels deep, so a fixed number of self-joins can't reach them all. A recursive CTE can, starting at the originals and stepping down to the posts reshared from the post you are on.
  - Carry two things through the recursion, the original you started from and how many steps down you are, starting at 0 on the original itself. A deleted post stops the walk, so filter deleted posts out in both parts of the CTE, not at the end.
  - "The step is `JOIN posts p ON p.reshared_from_post_id = s.post_id WHERE p.deleted_at IS NULL`; then group by the original with `COUNT(*) FILTER (WHERE steps > 0)` and `MAX(steps)`."
added: 2026-12-06
---

On Lumenreed you can reshare a post to your own followers, they can reshare your reshare, and so
on. The community team wants to know how far each original post travelled.

Every post is a row in `posts`. An **original** has a blank (NULL) `reshared_from_post_id`; a
**reshare** points to the post it was reshared from, which can be an original or another
reshare. That post is always in the table (deleted posts keep their rows) and was posted
earlier, so there are no cycles.

A post is up while `deleted_at` is blank. Deleting a post also hides everything reshared from it,
at every level below. So a reshare **counts** for an original when it is beneath it (following
`reshared_from_post_id` upwards reaches the original) and neither it nor any post above it, the
original included, is deleted. A direct reshare is one step below the original, a reshare of
that is two steps, and so on. Who reshared doesn't matter.

For example, original A is reshared as B and C. B is reshared as D and E, and D as F. C is
reshared as G, which is deleted, and G as H. A has 5 counting reshares (B, C, D, E and F), and
the deepest, F, is 3 steps below it.

For every original that isn't deleted, report its counting reshares and how deep they go.

| Column | Meaning |
|---|---|
| `post_id` | the original |
| `total_reshares` | the number of counting reshares beneath it, at any depth; 0 if there are none |
| `longest_chain` | how many steps below it the deepest counting reshare is; 0 if there are none |

One row per original that isn't deleted, including originals nobody reshared. Row order doesn't
matter.
