## Approach

A mutual follow is a follow row whose mirror image also exists, so join `follows` to itself with
the two columns swapped:

```sql
ON f2.follower_id = f1.followee_id
AND f2.followee_id = f1.follower_id
```

Every mutual pair now matches twice, once from each side. Keeping only the side where the
follower has the lower id lists each pair once, already in (lower, higher) order, and drops
self-follows for free, because a user's id is never lower than itself:

```sql
WHERE f1.follower_id < f1.followee_id
```

Last, `SELECT DISTINCT`: a follow logged twice matches its mirror twice, and two repeated rows
on each side match four times.

## Common mistakes

- **Not picking a side.** Without the `<` filter the join returns both (A, B) and (B, A), so
  every pair appears twice. `<>` only removes self-follows, not the mirror row.
- **No `DISTINCT`.** The join is right, but a follow logged twice fans out into two matches and
  the pair is listed twice.
- **`LEAST`/`GREATEST` without dropping self-follows.** Ordering the pair with `LEAST` and
  `GREATEST` fixes the double listing, but a self-follow row is its own mirror image, so
  (4005, 4005) comes back as a mutual pair.
- **`HAVING COUNT(*) = 2` per pair.** Counting rows assumes exactly one row each way. A mutual
  pair with a repeated row has three rows and is missed; a one-way follow logged twice, or a
  self-follow logged twice, has two and is wrongly kept. Count distinct followers instead.
- **Joining on one column.** `ON f2.follower_id = f1.followee_id` alone only checks that the
  person you follow follows *somebody*, not that they follow you back.

## In an interview

For any "unordered pair" question (mutual friends, players who met, products bought together),
say how you make each pair appear once: a `<` filter on the ids, or `LEAST`/`GREATEST` as a key.
Then ask whether the source can have duplicates or self-references before trusting a count.
