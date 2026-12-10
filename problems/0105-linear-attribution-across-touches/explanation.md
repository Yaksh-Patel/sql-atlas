## Approach

Think of it as handing out shares. Every pair of (order, touch that counts for it) is one share,
so start by building the pairs, with every rule of the window in the `ON` clause of a
`LEFT JOIN`:

```sql
LEFT JOIN touches t
       ON t.visitor_id = o.visitor_id
      AND t.touched_at <= o.ordered_at
      AND t.touched_at >= o.ordered_at - INTERVAL '30 days'
```

Nothing stops one touch pairing with two orders, which is exactly what the statement asks for:
each order looks back over its own 30 days.

Each order needs to know how many shares it is split into. A window count over the pairs gives
every row that number without collapsing them:

```sql
COUNT(*) OVER (PARTITION BY o.order_id) AS touch_count
```

Then group the pairs by channel and add up `1.0 / touch_count` and `order_total / touch_count`,
rounding only the totals. The unattributed orders need no extra work: an order with no touch
keeps the one row the `LEFT JOIN` pads with NULLs, so its `touch_count` is 1, its channel is
NULL, and it lands, whole, in the NULL group. Orders with a NULL `visitor_id` match nothing, so
they get there too.

The count can also come from a `GROUP BY order_id` over the pairs, joined back. Or credit only
the touched orders with an inner join and add the untouched ones as a separate NULL row with
`UNION ALL` and `NOT EXISTS`.

A quick check: the `credited_orders` column should add up to the number of orders, give or take
a penny of rounding per row.

## Common mistakes

- **Touches after the order.** Without `touched_at <= ordered_at`, a shopper who clicks an
  email the day after buying takes a share of an order the email had nothing to do with.
- **No lookback.** Without the 30-day bound, a display ad from February shares the credit for a
  July order.
- **Starting the window at the previous order.** It feels natural to give each touch to the next
  order only (the "path" since the last purchase), but the statement shares a touch with every
  order in the 30 days after it. A touch a few days before two quick orders counts twice.
- **Whole-number division.** `touch_count` is a `bigint`, so `1 / touch_count` is 0 for any
  order with two or more touches, and only single-touch orders get any credit. Write `1.0`.
- **Rounding each share.** `ROUND(1.0 / 3, 2)` is 0.33, and three of them make 0.99. Over many
  orders the totals drift away from the number of orders. Add the exact shares, round once.
- **An inner join.** Orders with no touch disappear, so the NULL row is missing and the
  `credited_orders` column no longer adds up to the orders.

## In an interview

Linear is one of several multi-touch models (first touch, last touch, time decay,
position-based). Say which one you're building, then pin down the window: how long the lookback
is, whether a touch can be reused by a later order, and what happens to orders with no touch.
Finish with the sanity check that the credits add up to the orders; it catches most of the
mistakes above at once.
