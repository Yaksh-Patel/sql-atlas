---
id: 29
slug: last-click-attribution
title: Last-click attribution
difficulty: medium
categories: [window-functions, joins, dates]
domain: marketing
ordered: false
hints:
  - Each order gets at most one click. Pair every order with the clicks that could take its credit, then keep only the latest pair for each order. Orders with no candidate click must survive the pairing.
  - Put every click rule (visitor, bot flag, both ends of the window) in the join condition of an outer join from `orders`, so an order with no match keeps one row with a NULL campaign. Then number each order's pairs, newest click first, with `click_id` breaking ties.
  - "`ROW_NUMBER() OVER (PARTITION BY o.order_id ORDER BY k.clicked_at DESC, k.click_id DESC) = 1`, after joining on `k.clicked_at BETWEEN o.ordered_at - INTERVAL '7 days' AND o.ordered_at`."
added: 2026-12-06
---

Brightfern's marketing team wants to know which campaigns drive sales. They use **last-click
attribution**: each order is credited to the campaign of the shopper's last ad click before
buying.

An order's **credited click** is the latest of the clicks that:

- have the same `visitor_id` as the order;
- are not bot clicks (`is_bot` is `false`);
- fall in the 7 days up to the order, both ends included: from exactly 7 days (168 hours)
  before `ordered_at` up to the same second as `ordered_at`. A click after the order never
  counts.

If two such clicks share the latest `clicked_at`, the higher `click_id` wins. For example, a
visitor clicks campaign 3 at 20:15 on 3 May and campaign 2 at 11:02 on 4 May, and orders at
10:30 on 4 May: the order is credited to campaign 3.

An order with no such click is **unattributed**, including every order with a NULL
`visitor_id`. One click can be credited with several orders.

Report each credited campaign's orders and revenue, plus one row for the unattributed orders.

| Column | Meaning |
|---|---|
| `campaign_id` | the credited campaign; blank (NULL) for the unattributed row |
| `order_count` | the number of orders credited to it |
| `revenue` | the total `order_total` of those orders |

One row per campaign credited with at least one order, plus one NULL row when any order is
unattributed. Row order doesn't matter.
