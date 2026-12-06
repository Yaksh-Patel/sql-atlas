## Approach

Reshares of reshares can go any number of levels deep, so no fixed number of self-joins reaches
them all. A **recursive CTE** can: each round joins `posts` to the rows found in the round
before, until a round finds nothing new.

Each row of the recursion is a pair (original it started from, post reached) plus how many steps
below the original that post is. The anchor is every original that is still up, at step 0, with
itself as both the root and the post:

```sql
SELECT post_id AS root_id, post_id, 0 AS steps
FROM posts WHERE reshared_from_post_id IS NULL AND deleted_at IS NULL
```

The recursive step goes **down**: it finds posts whose `reshared_from_post_id` is the post just
reached, keeps the same `root_id` and adds one to `steps`. Filtering `deleted_at IS NULL` there
is what makes deletion hide everything below: the walk never steps onto a deleted post, so it
never reaches what was reshared from it.

```sql
JOIN posts p ON p.reshared_from_post_id = s.post_id
WHERE p.deleted_at IS NULL
```

Grouping by `root_id` then gives both numbers. The original's own row is the one at step 0, so
`COUNT(*) FILTER (WHERE steps > 0)` counts the reshares and `MAX(steps)` is the longest chain.
Starting at step 0 also handles originals nobody reshared: their only row is the anchor, so they
appear with 0 and 0 without an outer join.

The recursion ends because the data has no cycles: every reshare points to an earlier post.
`UNION ALL` is right here: each post has one parent, so the walk never produces the same row
twice, and plain `UNION` would only add a duplicate check to every round.

Two other shapes work. You can start at the direct reshares (step 1) and `LEFT JOIN` the result to
the live originals with `COALESCE(MAX(steps), 0)`. Or you can climb **upwards** from every reshare
to its original, carrying the distance and whether every post on the way is still up, then
group by the original.

## Common mistakes

- **Direct reshares only.** One self-join from originals to the posts reshared from them misses
  every reshare of a reshare: totals come out too small, and the chain never looks longer than 1.
- **Starting the original at step 1.** Every chain is one too long, and an original nobody
  reshared shows a chain of 1. Here a direct reshare is one step, so the original is step 0.
- **Counting the original.** If the walk starts at the original, its own row is in the group, and
  `COUNT(*)` is one too many for every post.
- **Losing the unshared originals.** Starting at the direct reshares is fine, but then the
  originals have to be outer-joined: with an inner join, originals with no counting reshares
  disappear instead of showing 0 and 0.
- **Dropping deleted posts only at the end.** Walking through every post and then filtering
  `deleted_at IS NULL` removes the deleted rows themselves, but keeps the reshares beneath them,
  which the statement says are hidden. It also keeps a deleted original whose reshares are still
  up. The filter belongs inside the recursion, where it stops the walk.
- **Joining in the wrong direction.** `ON p.post_id = s.reshared_from_post_id` steps from a post
  to its parent. Starting from originals, whose parent is NULL, that finds nothing, and every
  total is 0. Going down means matching the child's `reshared_from_post_id` to the current post.

## In an interview

Say how the recursion stops before writing it: here every reshare points to an earlier post, so
there are no cycles. With data you can't trust, guard against one, for example by carrying the
path walked so far in an array and refusing to revisit an id, or with Postgres's `CYCLE` clause.
It's also worth asking what deletion should do to the chain; "hide everything below" and "skip
just that post" are both reasonable, and they put the filter in different places.
