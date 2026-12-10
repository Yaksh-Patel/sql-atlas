---
id: 105
slug: linear-attribution-across-touches
title: Linear attribution across touches
difficulty: hard
categories: [window-functions, joins, dates, aggregation]
domain: marketing
ordered: false
hints:
  - Pair every order with the same visitor's touches inside its window, keeping orders that have none. Each pair is one share of one order, and every order has as many shares as it has pairs.
  - "Count the pairs per order (a window `COUNT(*) OVER (PARTITION BY o.order_id)`, or a GROUP BY you join back), then give each pair 1 / that count of an order and order_total / that count of revenue. A touch is paired with every order whose window it falls in, so it can serve two orders."
  - "Add the shares up per channel and round only at the end: ROUND(SUM(1.0 / touch_count), 2). An order with no touch keeps the one row the LEFT JOIN pads with NULLs, so its count is 1 and its channel is NULL."
added: 2026-12-10
---

Last-click attribution gives an order's whole credit to one ad. Brightfern's marketing team
wants a fairer view: **linear attribution**, which shares each order's credit evenly among all the
marketing touches that led up to it.

`touches` has one row per marketing touch a visitor had: an ad click, a click in an email, a
visit from a social post. `channel` says where it came from (`search`, `social`, `email`,
`display` or `video`). `orders` has one row per shop order.

**Which touches lead up to an order.** A touch counts for an order when all of these hold:

- the same visitor: `touches.visitor_id = orders.visitor_id`;
- at or before the order: `touched_at <= ordered_at` (the same second counts; a touch after the
  order never does);
- inside the **30-day lookback**: `touched_at >= ordered_at - INTERVAL '30 days'`. Both ends are
  inclusive, so a touch exactly 720 hours before the order counts and one a second earlier does
  not.

A touch is not used up by an order: when a visitor orders twice within a month, a touch before
both orders counts for **both**.

**Sharing the credit.** If an order has *n* touches that count for it, each of those touches gets
**1 / n** of the order and **order_total / n** of its revenue. Two touches from the same channel
are two shares. For example, an order of £45.00 with four touches (email, email, search, social)
gives email 0.5 of an order and £22.50, and search and social 0.25 and £11.25 each.

An order with no touch that counts for it is **unattributed**, and that includes every order with
a NULL `visitor_id` (the shopper had cookies blocked). Unattributed orders go, whole, into one
extra row whose `channel` is NULL.

Every order hands out exactly 1 in total, so before rounding the `credited_orders` column adds up
to the number of orders, and `credited_revenue` to their total value.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `channel` | the channel; NULL for the unattributed row |
| `credited_orders` | the sum of the channel's shares of orders, rounded to 2 decimal places with `ROUND(…, 2)` |
| `credited_revenue` | the sum of the channel's shares of revenue, rounded to 2 decimal places |

Round each channel's **total**, not each share. Return one row per channel that gets at least one
share, plus the NULL row when there are unattributed orders. Row order doesn't matter.
