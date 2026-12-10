## Approach

Filter the sessions to the season once, then treat each platform as a set of player ids. "PC
and console" is an intersection; "but never mobile" removes a set. With `pc` standing for
`SELECT player_id FROM season WHERE platform = 'pc'`, and likewise for the other two, the shape is:

```sql
(pc INTERSECT console) EXCEPT mobile
```

Set operators compare whole rows and remove duplicates, so each player comes out once however
many sessions they had. Join `players` at the end for the handle; that join also drops the NULL
that guest sessions can leave in the result.

The season window is `started_at >= '2025-07-01' AND started_at < '2025-10-01'`: a half-open
range catches every moment of 30 September and nothing of 1 October.

The brackets are not decoration. In Postgres `INTERSECT` binds more tightly than `UNION` and
`EXCEPT`, which are evaluated left to right. `pc INTERSECT console EXCEPT mobile` happens to mean
what you want, but `pc EXCEPT mobile INTERSECT console` means `pc EXCEPT (mobile INTERSECT
console)`.

The alternatives start from `players` and test each platform with `EXISTS` / `NOT EXISTS`, or
group the season's sessions by player and check `bool_or(platform = …)` in `HAVING`.

## Common mistakes

- **`pc EXCEPT mobile INTERSECT console` without brackets.** It removes only players who were on
  both mobile and console, so PC-only players, and PC-plus-mobile players, are invited.
- **`UNION` instead of `INTERSECT`.** That is PC **or** console: one platform is enough.
- **`NOT IN` for the mobile list.** Guest mobile sessions put a NULL in the list.
  `x NOT IN (…, NULL)` is never true, so nobody qualifies. `EXCEPT` and `NOT EXISTS` don't have
  this problem.
- **No season filter on the mobile list.** A phone session from last season or next season rules
  out a player the statement says to invite.
- **`BETWEEN '2025-07-01' AND '2025-09-30'`.** The upper bound is midnight at the start of 30
  September, so that whole last day is lost.
- **`INTERSECT ALL` / `EXCEPT ALL`.** They keep duplicates, so a player with three PC and two
  console sessions is listed twice.

## In an interview

Mention the precedence rule, and say you add brackets anyway, because not every database follows
it and the next reader may not know it. Also say why you avoid `NOT IN` against a column that can
be NULL, and that `EXCEPT` treats NULLs as equal while `NOT IN` doesn't.
