## Approach

Drop cancelled orders first (`WHERE status <> 'cancelled'`), then number each customer's
remaining orders in time order and read the previous order's date on the same row, over one
shared window:

```sql
WINDOW w AS (PARTITION BY customer_id ORDER BY ordered_at, order_id)
```

`ROW_NUMBER() OVER w` picks out the second order (`order_number = 2`), and
`LAG(ordered_at::date) OVER w` on that row is the first order's date. Customers with a single
order never reach number 2, so they drop out on their own. Adding `order_id` to the ordering
makes the numbering repeatable when two orders share a timestamp.

Subtracting two `date` values gives an integer number of days, which is exactly the calendar
gap the statement asks for:

```sql
WHERE order_number = 2 AND order_date - prev_date <= 30
```

## Common mistakes

- **`LAG` without `PARTITION BY`.** The previous row is then the previous order in the whole
  table, often another customer's.
- **Comparing timestamps.** `ordered_at - prev_at <= interval '30 days'` rejects 9:00 on
  10 January to 18:00 on 9 February: 30 calendar days, but 30 days and 9 hours.
- **`EXTRACT(DAY FROM ordered_at - prev_at)`.** That counts whole 24-hour periods, so 23:30 to
  00:15 the next morning is 0 days, and 20:00 on 15 January to 08:00 on 15 February (31 calendar
  days) passes as 30.
- **Keeping cancelled orders.** A cancelled order then becomes the first or second order and
  shifts the dates.
- **`MIN(ordered_at)`, then the earliest order strictly after it.** Two orders placed at the
  same moment are the first and second orders, but `>` skips the twin. Switching to `>=` is
  worse: it finds the first order again, so every customer, even one with a single order, is
  "back" in 0 days.
- **Checking every consecutive pair.** `LAG` without `order_number = 2` asks whether the customer
  *ever* reordered within 30 days, and can return a customer more than once.

## In an interview

Ask what "within 30 days" means before writing anything: calendar days or elapsed time, and
inclusive or not. Then say why you cast to `date` before subtracting.
