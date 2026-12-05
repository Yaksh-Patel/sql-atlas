## Approach

Pair every order with the clicks that could take its credit, then keep one pair per order.

The pairing is a `LEFT JOIN` from `orders` to `clicks`, with every rule in the `ON` clause: same
visitor, not a bot, and inside the window. Both ends of the window matter:

```sql
AND k.clicked_at <= o.ordered_at
AND k.clicked_at >= o.ordered_at - INTERVAL '7 days'
```

Then number each order's pairs from the newest click down and keep number 1. The `click_id`
tie-breaker settles two clicks at the same second, so exactly one row survives per order:

```sql
ROW_NUMBER() OVER (PARTITION BY o.order_id ORDER BY k.clicked_at DESC, k.click_id DESC)
```

An order with no qualifying click (including every order with a NULL `visitor_id`, which equals
nothing) keeps the single row the `LEFT JOIN` pads with NULLs, so its `campaign_id` is NULL. A
plain `GROUP BY campaign_id` then puts all those orders in one NULL group, which is exactly the
unattributed row.

`DISTINCT ON (o.order_id)` with the same `ORDER BY`, or a `LEFT JOIN LATERAL` subquery with
`ORDER BY … LIMIT 1`, pick the same click.

## Common mistakes

- **Ascending order.** `ORDER BY k.clicked_at` picks the visitor's *first* click in the window.
  That is first-click attribution, a different model.
- **Only the lower bound.** Without `clicked_at <= ordered_at`, a click made after the purchase
  (the shopper came back to browse) becomes the newest pair and takes the credit.
- **No lookback.** Without the 7-day bound, a click from weeks ago still wins when it's the only
  one, so orders that should be unattributed get credited.
- **`>` at the start of the window.** The window is inclusive: a click exactly 168 hours before
  the order counts, and `>` leaves it out.
- **Grouping the raw pairs.** Joining every qualifying click and grouping by campaign credits an
  order to every campaign the visitor clicked, and `SUM(order_total)` adds its value once per
  click. `COUNT(DISTINCT order_id)` hides the problem in the count but not in the revenue.
- **Joining back on the latest time.** Taking `MAX(clicked_at)` per order and joining clicks on
  that time looks safe, but two clicks at the same second both match: the order is counted twice,
  possibly for two campaigns. You need a tie-breaker, which `ROW_NUMBER` gives you.
- **An inner join.** Orders with no qualifying click disappear, so the NULL row is missing and
  the totals no longer add up to all orders.

## In an interview

Say that the attribution model is a business choice (last click, first click, a lookback length,
whether bots and post-purchase clicks count) and confirm each rule before writing SQL. A good
sanity check: the `order_count` column should add up to the number of orders.
