---
id: 104
slug: fifo-cost-of-each-dispatch
title: First-in, first-out cost of each dispatch
difficulty: hard
categories: [running-totals, window-functions, joins]
domain: logistics
ordered: false
hints:
  - "Number the units. Line up each item's lots in arrival order and give every unit a place in the queue: the first lot holds units 1 to 40, the next 41 to 70, and so on. Do the same for the dispatches in the order they left. A running total of the quantities gives each lot and each dispatch its range."
  - "A dispatch takes its units from every lot whose range overlaps its own. Two ranges (a, b] and (c, d] share units when a < d and c < b, and they share LEAST(b, d) - GREATEST(a, c) of them. Use < and not <=: a lot that only touches the dispatch at an edge gives it nothing."
  - "SUM(quantity) OVER (PARTITION BY item_code ORDER BY received_at, lot_id) is where a lot's range ends; subtract quantity for where it starts. Then join dispatches to lots on item_code and the overlap, and add up (LEAST(...) - GREATEST(...)) * unit_cost per dispatch."
added: 2026-12-10
---

Tarnway Logistics runs a central stores at its Millbrook depot. It buys the consumables the
depots use (wooden pallets, stretch wrap, tape, boxes, cable ties, address labels) and sends them
out to the depots in batches. Suppliers' prices change from one delivery to the next, so Finance
costs stock **first in, first out** (FIFO): units leave the stores in the order they arrived, and
each dispatch is charged what its units cost when they were bought.

`stock_lots` has one row per delivery of one item into the stores: how many units came in
(`quantity`) and the price paid per unit (`unit_cost`, in pounds). `stock_dispatches` has one row
per batch of one item sent out to a depot.

How FIFO works here, for each item on its own:

- Lots are used up in the order they arrived: by `received_at`, and for lots that arrived at the
  same moment, lowest `lot_id` first.
- Dispatches take units in the order they left: by `dispatched_at`, and for dispatches at the same
  moment, lowest `dispatch_id` first. Each takes its units from the oldest lot that still has
  stock, and when that lot runs out, carries on into the next one, as many lots as it needs.
- Ids are given out when the paperwork is keyed in, sometimes days late, so they are **not** in
  time order.
- Stock never runs out: every dispatch is covered by the units of that item received before it,
  less the units already sent out.

For example, if 40 pallets arrive at £12.50, then 30 at £13.10, 25 at £12.80 and 50 at £13.40,
and dispatches of 25 and 15 pallets use up the first lot, then a dispatch of 60 pallets takes all
30 from the second lot, all 25 from the third and 5 from the fourth:
30 × 13.10 + 25 × 12.80 + 5 × 13.40 = **£780.00**, from **3** lots.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `dispatch_id` | the dispatch |
| `item_code` | the item sent |
| `quantity` | the number of units sent, as in the table |
| `lots_used` | the number of lots the dispatch took at least one unit from (an integer) |
| `fifo_cost` | the total cost of its units at the prices of the lots they came from, in pounds (exact, no rounding needed) |

Return one row per dispatch. Items that were received but never dispatched have no rows. Row
order doesn't matter.
