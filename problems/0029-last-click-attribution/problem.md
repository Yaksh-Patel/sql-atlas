---
id: 29
slug: last-click-attribution
title: Last-click attribution
difficulty: medium
categories: [window-functions, joins, dates]
domain: marketing
ordered: false
hints:
  - Pair each order with the same visitor's valid clicks that fall inside its window, then keep only the latest pair for each order. Orders with no pair must survive the join.
  - Put every click condition (visitor, bot flag, both ends of the window) in the ON clause of a LEFT JOIN, then number the pairs per order, newest first, with a tie-breaker.
  - ROW_NUMBER() OVER (PARTITION BY o.order_id ORDER BY k.clicked_at DESC, k.click_id DESC) = 1
added: 2026-12-06
---

Brightfern's marketing team wants to know which campaigns are driving sales. They use
**last-click attribution**: each order is credited to the campaign of the last ad click the
shopper made before buying.

An order's **credited click** is chosen from the clicks that meet all of these:

- the same visitor: `clicks.visitor_id = orders.visitor_id`;
- a valid click: `is_bot = false` (bot clicks never get credit, even if they are the latest);
- at or before the order: `clicked_at <= ordered_at` (a click at the very same second counts; a
  click after the order never does);
- inside the **7-day lookback**: `clicked_at >= ordered_at - INTERVAL '7 days'`. Both ends are
  inclusive, so a click exactly 7 days (168 hours) before the order still counts, and one a
  second earlier does not.

Among those clicks, the credited click is the one with the latest `clicked_at`; if several share
that latest time, the one with the highest `click_id` wins. Each order is credited to **at most
one** campaign. A click can be the credited click for several orders by the same visitor.

An order with no qualifying click is **unattributed**. That includes every order whose
`visitor_id` is NULL (the shopper had cookies blocked).

Report, for each campaign credited with at least one order, the number of orders and their
total value, plus one row with a NULL `campaign_id` for the unattributed orders (only when there
are any).

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `campaign_id` | the credited campaign; NULL for the unattributed row |
| `order_count` | number of orders credited to it |
| `revenue` | sum of those orders' `order_total`, with two decimal places as stored |

Return one row per credited campaign, plus at most one NULL row. Campaigns that were clicked
but credited with no order don't appear. Row order doesn't matter.
