## Approach

Two steps, one per query level. The CTE gives one row per member with their number of October
posts; the outer query turns that number into a group and counts members per group.

The CTE starts from `users`, so every member gets a row, and `LEFT JOIN`s only the posts that
count. Every condition on the posts goes in the join's `ON`, and the count is of a column from
the posts side:

```sql
LEFT JOIN posts AS p
       ON p.user_id = u.user_id
      AND p.posted_at >= '2025-10-01' AND p.posted_at < '2025-11-01'
      AND p.deleted_at IS NULL
```

A member with no matching post gets one NULL-filled row, which `COUNT(p.post_id)` skips, so
their count is `0`. The conditions on the member (`account_status`, `joined_at`) are about
`users`, so they belong in `WHERE`.

The outer query is a plain `GROUP BY` over a `CASE`. Writing `posts = 0`, then `posts <= 2`,
then `ELSE` works because `CASE` takes the first branch that matches.

Counting each member's posts with a correlated subquery, or counting per author first and
joining the counts with `COALESCE(…, 0)`, works just as well.

## Common mistakes

- **`COUNT(*)` after the left join.** The NULL-filled row is still a row, so a member with no
  October posts counts 1 and lands in `light`.
- **Post filters in `WHERE`.** `WHERE p.posted_at >= …` runs after the join and rejects the
  NULL-filled rows, which turns the left join back into an inner join: every member with no
  October posts disappears, and so does the `none` group. A plain inner join does the same.
- **`BETWEEN '2025-10-01' AND '2025-10-31'`.** On a timestamp, `'2025-10-31'` means midnight at
  the start of 31 October, so the whole last day is missed. Use a half-open range ending at
  `'2025-11-01'`.
- **Off by one at the edges.** `posts <= 3` for `light` puts a member with exactly three posts
  in the wrong group. Check each edge value (0, 2, 3) against the table.
- **Forgetting `deleted_at`.** Deleted posts keep their rows, so they are counted unless you
  filter them out.
- **No member filter.** Deactivated accounts and people who joined in November are not members
  for this report.

## In an interview

Mention that the CTE fixes the grain first (one row per member), so the outer query can't
double-count. Say also that groups with no members get no row; if the report needs all three
groups every time, you would start the outer query from a small list of the three labels and
left join the counts to it.
