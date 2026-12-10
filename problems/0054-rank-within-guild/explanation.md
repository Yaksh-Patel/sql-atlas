## Approach

A window function numbers rows without grouping them away, so every member keeps their own row.
Three choices in the `OVER` clause make the answer:

```sql
RANK() OVER (PARTITION BY guild_id ORDER BY season_xp DESC NULLS LAST) AS guild_position
```

- `PARTITION BY guild_id` gives each guild its own numbering, starting at 1.
- `ORDER BY season_xp DESC` puts the most XP first. `NULLS LAST` matters: in Postgres NULL sorts
  as if it were larger than any value, so a descending sort would put members with no XP at the
  top.
- `RANK()` gives tied rows the same number and then skips, which is the 1, 2, 2, 4 the statement
  asks for. Members with no XP tie with each other, so they share the last position.

The final `ORDER BY guild_id, guild_position, player_id` is separate from the window's ordering:
the window decides the numbers, the outer `ORDER BY` decides the order of the rows you return.

## Common mistakes

- **`ROW_NUMBER()`** never repeats a number, so two members on the same XP get different
  positions.
- **`DENSE_RANK()`** shares positions but doesn't skip: 1, 2, 2, 3 instead of 1, 2, 2, 4.
- **No `PARTITION BY`.** Every member is ranked against all guilds, so most guilds don't start
  at 1.
- **Ascending order.** `ORDER BY season_xp` without `DESC` puts the least active member first.
- **Leaving out `NULLS LAST`.** New members jump to position 1, and everyone else moves down.
- **`COALESCE(season_xp, 0)`.** It puts new members at the bottom, but ties them with members on
  `0` XP. The statement keeps the two apart: `0` is a tallied result, NULL is no tally yet.

## In an interview

Before writing the window, say which numbering you need (`RANK`, `DENSE_RANK` or `ROW_NUMBER`)
and where NULLs should go. Postgres and Oracle sort NULLs as the largest value; MySQL and SQL
Server sort them as the smallest, so the same query can put new members at the top in one
database and at the bottom in another. Writing `NULLS LAST` makes the intent explicit; where a
database lacks it, sort on `season_xp IS NULL` first.
