## Approach

Two steps: total each supplier's sales and units in each category, then place the suppliers within
each category and keep three.

**Totals.** Join `order_items` to `orders` (for the status and date) and to `products` (for the
supplier and category), keep only the lines that count, and group by category and supplier:

```sql
WHERE o.status IN ('shipped', 'delivered')
  AND o.ordered_at >= '2024-01-01' AND o.ordered_at < '2025-01-01'
```

Filtering in `WHERE` happens before the grouping, so failed orders and other years never reach the
sums, and a supplier with nothing that counts never gets a row at all. Sales are
`SUM(oi.quantity * oi.unit_price)` and units `SUM(oi.quantity)`, so an order with several lines
from one supplier simply adds all of them. Grouping by category *and* supplier is what ranks a
supplier separately in each category it sells in.

**Places.** The question asks for exactly three awards per category, so no two suppliers may
share a place. That is `ROW_NUMBER`, with an `ORDER BY` that settles every tie the statement
names:

```sql
ROW_NUMBER() OVER (PARTITION BY category
                   ORDER BY sales DESC, units DESC, supplier_id) AS place
```

Because `supplier_id` is unique within a category, two suppliers can never compare equal, so the
numbering is fully determined by the data. Keep `place <= 3`; a category with only two suppliers
simply returns two rows.

This is the opposite case to **0002, Top-two revenue products in each category**, which asks for
the two highest *amounts* with every tied product kept: there `DENSE_RANK` is right and
`ROW_NUMBER` is wrong. The data shape is the same; the question decides the function. (With the
full three-key `ORDER BY`, `RANK` and `DENSE_RANK` would give the same numbers as `ROW_NUMBER`,
since nothing can tie; the mistake is ranking on sales alone.)

Two other shapes give the same answer: count, for each supplier, how many in its category beat it
on (sales, units, lower id) and keep those beaten by fewer than three; or take each category's
suppliers in a `LATERAL` subquery sorted the same way with `LIMIT 3`.

## Common mistakes

- **`RANK` or `DENSE_RANK` on sales.** Equal sales share a place, so a tie at the cut gives four
  (or more) suppliers an award, and the place numbers come out as 1, 1, 3 or 1, 1, 2.
- **`ROW_NUMBER` with no tie-break, or half of one.** `ORDER BY sales DESC` alone numbers tied
  suppliers in whatever order the rows arrive, so the answer can change from run to run. Leaving
  out units hands the tie to the lower id; `units` ascending or `supplier_id DESC` hands it to
  the wrong one.
- **Counting failed orders.** Without the status test, cancelled, returned and pending orders add
  to sales. `status <> 'cancelled'` is not enough: returned and pending orders still count.
- **Putting the status test inside the sums.** `SUM(CASE WHEN status … THEN … ELSE 0 END)` gives
  the right totals, but keeps a supplier whose orders all failed, with 0.00, and in a small
  category it takes a place.
- **The wrong year, or a year that loses a day.** Without a date filter, 2023 and 2025 count.
  `BETWEEN '2024-01-01' AND '2024-12-31'` compares timestamps with midnight at the *start* of
  31 December and drops that day's orders. Ending at `'2024-12-31 23:59:59'` is closer but
  still loses an order logged at 23:59:59.75. Use a half-open range (before `'2025-01-01'`) or
  the year of the timestamp.
- **Units that are really lines or orders.** `COUNT(*)` counts lines and `COUNT(DISTINCT
  order_id)` counts orders; neither is the number of items sold, and the tie-break then goes the
  wrong way.
- **Forgetting the quantity.** `SUM(unit_price)` treats every line as one item.
- **No `PARTITION BY`, or one total per supplier.** Ranking all suppliers together gives three
  awards in all, not three per category. Totalling a supplier over all its categories and then
  placing it in each one lets its kitchen sales win it a lighting award.

## In an interview

"Top three" questions hide a tie rule. Ask whether ties are kept (`DENSE_RANK` or `RANK`) or
broken (`ROW_NUMBER`), and if broken, by what. Say the tie-break keys out loud and end on
something unique, so the result can't depend on row order. Also mention that the filters go
before the aggregation: which orders count is decided at the line level, not after totalling.
