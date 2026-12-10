## Approach

A rate over a period is a **weighted** ratio: add up the top and the bottom separately, then
divide once. Start from `campaigns` and `LEFT JOIN` its days, so a campaign with no rows still
gets a group, then:

```sql
ROUND(100.0 * SUM(s.clicks) / NULLIF(SUM(s.impressions), 0), 2) AS ctr_pct
```

Three small things carry the whole answer:

- **`100.0`, not `100`.** `SUM` of an `int` column is a `bigint`, and a whole number divided by a
  whole number is a whole number in Postgres. Multiplying by `100.0` first makes it a `numeric`
  division.
- **`NULLIF(…, 0)`.** A campaign whose days all show 0 impressions has a total of 0, and dividing
  by 0 is an error that stops the whole query. `NULLIF` turns that 0 into NULL, and any number
  divided by NULL is NULL, which is exactly "no rate".
- **`COALESCE` on the totals only.** A campaign with no rows has `SUM(…)` of nothing, which is
  NULL; the statement wants `0` there, so the two totals are wrapped in `COALESCE(…, 0)`. The rate
  is left alone: it should stay NULL.

You can also add up each campaign's days in a subquery first and join the totals to
`campaigns`, and guard with `CASE WHEN impressions > 0 THEN … END` instead of `NULLIF`.

## Common mistakes

- **Averaging the daily rates.** `AVG(100.0 * clicks / impressions)` gives a 200-impression day
  the same say as a 90,000-impression day. Small days swing wildly (9 clicks out of 200 is 4.5%),
  so the average lands far from the real rate. Sum first, divide once.
- **Whole-number division.** `SUM(clicks) / SUM(impressions) * 100` divides first, in whole
  numbers, so 275 / 15,500 is 0 and the rate is 0 for every campaign. Even `100 * SUM(clicks) /
  SUM(impressions)` would cut 1.77 down to 1.
- **No guard against zero.** Without `NULLIF`, one campaign that was switched on and never
  shown turns the whole query into an error.
- **0.00 instead of NULL.** `COALESCE(rate, 0)` says the campaign was shown and nobody
  clicked. That's a different fact from "it was never shown", and it would drag down any average
  CTR worked out from this table later.
- **An inner join.** `JOIN daily_ad_stats` drops campaigns with no rows, so they vanish
  from the report instead of showing `0`, `0` and NULL.

## In an interview

When someone asks for a rate "per campaign" (or per country, per week), say that you'll sum the
numerator and denominator and divide once, and mention why an average of daily rates is
misleading. Then say what you'll return when the denominator is zero: NULL is the honest answer,
and `NULLIF` is the shortest way to get it.
