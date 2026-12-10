## Approach

This is a cohort question in its smallest form: give every customer a **cohort month** (the
month they first bought), then compare it with each month they buy in.

1. **First month, from all orders.** Group `orders` by customer with no date filter at all, and
   truncate the earliest order to its month:

```sql
SELECT customer_id, date_trunc('month', MIN(ordered_at))::date AS first_month
FROM orders
GROUP BY customer_id
```

   The filter for 2025 must not touch this step. A customer whose first order was in 2024 has
   2024 as their first month, even though the report never shows 2024.
2. **One row per buyer per month.** Keep the 2025 orders (`ordered_at >= '2025-01-01' AND
   ordered_at < '2026-01-01'`) and `SELECT DISTINCT customer_id, date_trunc('month',
   ordered_at)::date`. After this, a customer with four orders in June is one row for June.
3. **Compare and count.** Join the first months on. A row whose month equals the first month is
   a new buyer; a later month is a returning one. Every row is one or the other, so two filtered
   counts in one `GROUP BY order_month` give both columns, and a month with only one kind of
   buyer still has a row with `0` in the other column.

Two other shapes work. `MIN(ordered_at) OVER (PARTITION BY customer_id)` puts the first order
on every row, and `COUNT(DISTINCT CASE WHEN … THEN customer_id END)` then counts buyers without a
separate `DISTINCT` step; the window must be computed before the 2025 filter (a `WHERE` in the
same `SELECT` runs first, so filter in an outer query). Or decide "new" with `NOT EXISTS` an
order of theirs before the month began.

## Common mistakes

- **Filtering to 2025 first.** `MIN(ordered_at)` over 2025 orders only finds each customer's
  first order *of 2025*, so everyone who bought in 2023 or 2024 shows up as new in January (or
  whenever they first came back).
- **Counting orders.** `COUNT(*)` over orders instead of over distinct buyer-months counts a
  customer with three orders in March three times.
- **Labelling orders instead of buyer-months.** Tagging each order "first order" or "repeat
  order" and counting distinct customers per tag puts a new customer who orders twice in their
  first month in both columns. New and returning describe a buyer's month, not a single order.
- **`BETWEEN '2025-01-01' AND '2025-12-31'`.** On a timestamp the upper end is midnight at the
  start of 31 December, so that day's orders are lost. Use a half-open range up to
  `'2026-01-01'`.
- **Counting the two kinds separately and joining them.** New buyers counted by first month and
  returning buyers counted by order month are two lists of months; an inner join keeps only the
  months on both lists, so a month with no new buyers disappears.

## In an interview

Say first which window the definition uses: "new" is about all of a customer's history, while
the report only shows 2025. That is the whole trick, and saying it out loud shows you know where
the filter goes. A natural follow-up is a third bucket, "reactivated" (back after a gap of
months); that needs the previous month a customer bought in, which is a `LAG` over the
buyer-month rows from step 2.
