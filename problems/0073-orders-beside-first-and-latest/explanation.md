## Approach

Each delivered order in the period keeps its own row, and gets values from other rows of the same
customer next to it. That is a window function partitioned by customer and sorted in time, with
`order_id` breaking ties:

```sql
FIRST_VALUE(amount) OVER (PARTITION BY customer_id ORDER BY ordered_at, order_id)
```

`LAST_VALUE` needs more care. With an `ORDER BY`, a window's default frame is `RANGE BETWEEN
UNBOUNDED PRECEDING AND CURRENT ROW`: it ends at the current row, so the last value in the frame
is the current row's own amount. Widen the frame to the whole partition:

```sql
ROWS BETWEEN UNBOUNDED PRECEDING AND UNBOUNDED FOLLOWING
```

The two filters belong in different places. Window functions run after `WHERE`, so the status
filter goes in the same query as the window: a cancelled order must never be anyone's first or
latest. The period filter must not, or the window only sees orders inside the half-year. Compute
the window over all delivered orders in a CTE, and keep the half-year in the outer query.

Other correct forms: `FIRST_VALUE` over the same window sorted `ordered_at DESC, order_id DESC`
for the latest amount (no frame to get wrong), `DISTINCT ON (customer_id)` to pick each
customer's first and latest delivered rows and join them back, or a `LATERAL` subquery with
`ORDER BY … LIMIT 1`.

## Common mistakes

- **`LAST_VALUE` with the default frame.** `latest_amount` comes out equal to `amount` on every
  row, which looks plausible at a glance. Only a customer's actual latest order gets it right.
- **No `PARTITION BY`.** The first and latest are then the shop's first and latest delivered
  orders, the same on every row.
- **No tie-breaker.** `ORDER BY ordered_at` alone leaves two orders at the same moment in no
  particular order, so the "first" of the pair can change from run to run. Add `order_id`.
- **Windowing over every status and filtering afterwards.** A cancelled order placed before the
  first delivery becomes the first order, and a pending one placed after the latest delivery
  becomes the latest.
- **Filtering the period in the same `WHERE` as the window.** The window then only sees the
  half-year: a first order from 2024 or a latest one from September disappears.
- **Joining back on `MIN(ordered_at)` and `MAX(ordered_at)`.** It finds the right moments, but
  two delivered orders at the same moment both match the join, and the row is duplicated.

## In an interview

Say out loud that `LAST_VALUE` needs an explicit frame, or use the descending `FIRST_VALUE`
instead; interviewers often ask about exactly that. Then point out that `WHERE` runs before the
window, which is why the status filter goes inside and the date filter outside.
