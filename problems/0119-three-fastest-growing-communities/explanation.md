## Approach

**One row per community, two totals.** The table is monthly, so first turn it into yearly numbers
that sit next to each other:

```sql
SUM(posts) FILTER (WHERE month >= '2024-01-01' AND month < '2025-01-01') AS posts_2024
```

and the same for 2025. A community with no rows in a year gets NULL, not 0. That is harmless here,
because the next step drops it.

**Who takes part.** `posts_2024 >= 100 AND posts_2025 > posts_2024`, applied *before* anyone is
placed. The minimum does two jobs. It keeps out communities where a few extra posts look like a
boom, and it guarantees that the division is never by zero or by nothing. A community that is new in
2025 has no growth rate at all: there is nothing to grow from.

**Places.** Exactly three places with no sharing means `ROW_NUMBER`, sorted by the unrounded growth
and then by the two tie rules:

```sql
ROW_NUMBER() OVER (ORDER BY 100.0 * (posts_2025 - posts_2024) / posts_2024 DESC,
                            posts_2025 DESC, community_id) AS place
```

`ROUND` appears only in the final select list. Sorting by `1.0 * posts_2025 / posts_2024` gives the
same places, since growth is that ratio minus one.

You can also total by community and year and join 2025 to 2024 on `year - 1`. The inner join then
drops communities missing either year.

## Common mistakes

- **No minimum, or the minimum in the wrong place.** Without it, 1 post to 5 is 400% and wins.
  Checking it on 2025, or on both years together, lets the same communities back in. Checking it
  after placing is the subtle one: small communities take places 1 to 3 and are then removed, so the
  list comes back short or empty.
- **The minimum per month.** `WHERE posts >= 100` on the monthly rows throws away quiet months, not
  small communities. The rule is about the year's total.
- **Turning an empty year into growth.** Replacing a missing 2024 with 1 (or 0.01) avoids the error
  by inventing a huge percentage.
- **`LAG` over the years.** `LAG` returns the previous *row*. A community that posted in 2023 and
  2025 but not in 2024 has its 2025 compared with 2023. Joining on the year, or a `FILTER` per year,
  can't slip like that.
- **Placing on the rounded number.** 34.97% and 35.00% both show as 35.0. If you sort by the rounded
  value they look tied, and the tie rule can put the slower one first.
- **Whole-number division.** `(posts_2025 - posts_2024) / posts_2024` is a whole number in Postgres,
  so everything below 100% growth becomes 0. Multiply by `100.0` first.
- **Extra posts instead of a percentage.** Sorting by the difference lists the biggest communities,
  not the fastest-growing.
- **Filling the list with communities that shrank.** If only two grew, the answer has two rows.
- **Averaging the months.** Months without posts have no row, so `AVG(posts)` skips them and makes a
  community that posts twice a year look busy.

## In an interview

Say early that a growth ranking needs a minimum base, and ask what it should be. If nobody has a
number, look at how the bases are spread and propose one. It is also worth offering to show the
absolute gain next to the percentage: 35% on 400 posts and 35% on 40,000 are different stories.
