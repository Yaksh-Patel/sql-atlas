## Approach

Start from `campaigns` so every campaign survives, and `LEFT JOIN` only the clicks that count.
The bot filter belongs in the join condition, not in `WHERE`, and the count must be of a column
from the clicks side:

```sql
LEFT JOIN clicks AS k ON k.campaign_id = c.campaign_id AND NOT k.is_bot
COUNT(k.click_id) AS clicks
```

For a campaign with no valid clicks, the left join produces one row with every `k` column NULL.
`COUNT(k.click_id)` skips that NULL and gives `0`. Grouping by `campaign_id` (not by `name`)
keeps re-run campaigns apart.

If you count the valid clicks in a subquery first and then join the counts on, a campaign with
no clicks gets NULL from the join; wrap it as `COALESCE(v.clicks, 0)`.

## Common mistakes

- **Inner join.** It keeps only campaigns that have a matching valid click, so every
  zero-click campaign disappears.
- **`COUNT(*)` after the left join.** The NULL-filled row a left join adds is still a row, so a
  campaign with no valid clicks reports 1.
- **Bot filter in `WHERE`.** `WHERE k.is_bot = false` runs after the join. For the NULL-filled
  rows `k.is_bot` is NULL, the condition is not true, and the row is dropped: the left join has
  quietly become an inner join.
- **`WHERE k.is_bot = false OR k.is_bot IS NULL`.** This rescues campaigns nobody clicked, but
  a campaign clicked only by bots did match in the join, so it has no NULL-filled row to rescue
  and still vanishes. Moving the condition into `ON` fixes both cases.
- **Pre-aggregated counts without `COALESCE`.** The statement asks for `0`, and a NULL is not
  `0`.
- **No bot filter.** Flagged clicks are counted as real visitors.

## In an interview

Explain the difference between a condition in `ON` and one in `WHERE` for an outer join: in `ON`
it decides which right-hand rows match; in `WHERE` it filters the joined result, NULL-filled rows
included. It is one of the most common outer-join bugs in production reports.
