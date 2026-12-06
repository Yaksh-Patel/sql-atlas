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
  - "Carry two things through the recursion: the original you started from, and how many steps down you are, starting at 0 on the original itself. A deleted post stops the walk: filter it out in both parts of the CTE."
  - "The step is JOIN posts p ON p.reshared_from_post_id = s.post_id WHERE p.deleted_at IS NULL. Then group by the original with COUNT(*) FILTER (WHERE steps > 0) and MAX(steps)."
added: 2026-12-06
---

On Lumenreed you can reshare a post to your own followers, and they can reshare your reshare,
and so on. The community team wants to know how far each original post travelled.

Every post is a row in `posts`. An **original** has `reshared_from_post_id` NULL. A **reshare**
has `reshared_from_post_id` set to the post it was reshared from, which can be an original or
another reshare. You can rely on the following:

- `reshared_from_post_id` always points to a post that is in the table (deleted posts keep their
  rows) and was posted earlier, so there are no cycles: following `reshared_from_post_id`
  upwards from any reshare always ends at an original.
- `deleted_at` is NULL while a post is up, and set when it is deleted. When a post is deleted,
  Lumenreed also hides everything reshared from it, at every level below: those reshares no
  longer count, even if they weren't deleted themselves.

A reshare is **beneath** an original when following `reshared_from_post_id` upwards from it
reaches that original. It **counts** when neither the reshare itself nor any post above it, up to
and including the original, is deleted.

A direct reshare of the original is **one step** below it, a reshare of that reshare is two
steps below, and so on. For every original that isn't deleted, report how many counting
reshares are beneath it, at any depth, and how many steps below it the deepest of them is: 0
when it has none. Who reshared doesn't matter: a reshare by the original's own author, or a
second reshare by the same person, counts like any other.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `post_id` | the original post |
| `total_reshares` | the number of counting reshares beneath it, at any depth (an integer; 0 when there are none) |
| `longest_chain` | how many steps below the original its deepest counting reshare is (an integer; 0 when there are none) |

Return one row per original that isn't deleted, including originals nobody reshared. Deleted
originals don't appear. Row order doesn't matter.
