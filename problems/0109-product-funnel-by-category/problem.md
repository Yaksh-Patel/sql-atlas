---
id: 109
slug: product-funnel-by-category
title: Product page funnel by category
difficulty: medium
categories: [funnels, pivoting, joins, nulls]
domain: e-commerce
ordered: true
hints:
  - Every category with a product needs a row, even one whose products had nothing happen in 2025, so start from `products` and attach the 2025 events in a way that keeps products with none. Then group by category.
  - The join gives one row per event, so a product viewed 40 times appears 40 times. Count different products, each column with its own event type. Keep the 2025 test in the join itself; a filter on the events after the join throws away the products that had none. Turn a 0 `viewed` into NULL before dividing, and multiply by a decimal so the fraction survives.
  - "COUNT(DISTINCT e.product_id) FILTER (WHERE e.event_type = 'view') AS viewed; the rate repeats the two counts (an alias can't be reused in the same SELECT) as ROUND(100.0 * … / NULLIF(…, 0), 1); then ORDER BY buy_rate_pct DESC NULLS LAST, category"
added: 2026-12-13
---

Lantern & Loom's merchandising team is reviewing each category's range for 2025: how many of its
products shoppers looked at, put in a basket and bought.

`product_events` has a row each time a shopper did something on a product page. Only events from
00:00 on 1 January 2025 up to the end of 31 December 2025 count.

The steps count **products**, not events: a product is **viewed** if it has at least one `view`
in 2025, however many, and likewise **basketed** (`basket_add`) and **bought** (`purchase`).
Other event types don't count. For example, if `lighting` lists 9 products and in 2025 seven
were viewed (one of them 40 times) and three were bought, some more than once, it has 7 viewed,
3 bought and a buy rate of 42.9.

| Column | Meaning |
|---|---|
| `category` | the category |
| `products` | how many products it lists, whatever their events |
| `viewed` | products viewed in 2025; 0 if none |
| `basketed` | products basketed in 2025; 0 if none |
| `bought` | products bought in 2025; 0 if none |
| `buy_rate_pct` | `bought` as a percentage of `viewed`, rounded to 1 decimal place; blank (NULL) when nothing in the category was viewed in 2025 |

One row per category with at least one product; products with no category (blank) are left out.
Order by `buy_rate_pct`, highest first with blanks last, then by `category` alphabetically.
