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
  - Count the pairs per order without collapsing them (a window count, or a per-order count joined back), then give each pair one over that count of an order and the order's total over that count of revenue. A touch is paired with every order whose window it falls in, so it can serve two orders. Divide in decimals, not whole numbers.
  - "Add the shares up per channel and round only at the end: ROUND(SUM(1.0 / touch_count), 2). An order with no touch keeps the one row the LEFT JOIN pads with NULLs, so its count is 1 and its channel is NULL."
added: 2026-12-10
---

Last-click attribution gives an order's whole credit to one ad. Brightfern's marketing team wants
a fairer view: **linear attribution**, which shares each order's credit evenly among all the
marketing touches that led up to it.

`touches` has one row per marketing touch a visitor had (an ad click, a click in an email, a
visit from a social post), with the `channel` it came from.

A touch **counts** for an order when it is the same visitor's and was made at or before the
order's moment, but no more than 30 days (720 hours) before it; both ends are included. A touch
is not used up: when a visitor orders twice within a month, a touch before both orders counts
for both.

If n touches count for an order, each gets an equal share: one n-th of the order and one n-th of
its `order_total`. Two touches from the same channel are two shares. For example, an £80.00
order with four touches (search, search, email, video) gives search 0.5 of an order and £40.00,
and email and video 0.25 and £20.00 each.

An order with no touch that counts for it is **unattributed**, and so is every order with a
blank (NULL) `visitor_id`. Unattributed orders go, whole, into one extra row whose `channel` is
blank (NULL).

Add up each channel's shares.

| Column | Meaning |
|---|---|
| `channel` | the channel; blank (NULL) for the unattributed row |
| `credited_orders` | the sum of its exact shares of orders, rounded to 2 decimal places only at the end |
| `credited_revenue` | the sum of its exact shares of revenue, rounded to 2 decimal places only at the end |

One row per channel that gets at least one share, plus the blank-channel row when some order is
unattributed. Row order doesn't matter.
