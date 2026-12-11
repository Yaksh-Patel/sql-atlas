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
  - A dispatch takes its units from every lot whose range overlaps its own. Two ranges share units when each one starts strictly before the other ends, and they share as many as lie between the later start and the earlier end. A lot that only touches the dispatch at an edge gives it nothing. Break ties in time by id, or two lots that arrived together get the same running total.
  - "SUM(quantity) OVER (PARTITION BY item_code ORDER BY received_at, lot_id) is where a lot's range ends; subtract quantity for where it starts. Then join on item_code and the overlap, and add up (LEAST(...) - GREATEST(...)) * unit_cost per dispatch."
added: 2026-12-10
---

Tarnway Logistics' central stores buy consumables (pallets, stretch wrap, tape, boxes) and send
them out to the depots in batches. Suppliers' prices change from one delivery to the next, so
Finance costs stock **first in, first out** (FIFO): units leave the stores in the order they
arrived, and each dispatch is charged what its units cost when they were bought.

`stock_lots` has one row per delivery of one item, with how many units came in and the price paid
per unit (`unit_cost`, in pounds). `stock_dispatches` has one row per batch of one item sent out.

For each item on its own:

- Lots are used up in the order they arrived: by `received_at`, and for lots that arrived at the
  same moment, lowest `lot_id` first.
- Dispatches take units in the order they left: by `dispatched_at`, and for dispatches at the
  same moment, lowest `dispatch_id` first. Each takes from the oldest lot that still has stock,
  then carries on into the next lots, as many as it needs.
- Ids are given out when the paperwork is keyed in, sometimes days late, so they are not in time
  order.
- Stock never runs out: every dispatch is covered by the units received before it.

For example, if boxes arrive in lots of 20 at £3.00, 50 at £3.20, 10 at £2.90 and 40 at £3.50,
and a dispatch of 15 boxes is followed by one of 75, the second takes 5 from the first lot, 50
from the second, 10 from the third and 10 from the fourth: £239.00 from 4 lots.

Cost every dispatch.

| Column | Meaning |
|---|---|
| `dispatch_id` | the dispatch |
| `item_code` | the item sent |
| `quantity` | the number of units sent, as in the table |
| `lots_used` | the number of lots it took at least one unit from |
| `fifo_cost` | the total cost of its units at the prices of the lots they came from, in pounds (exact, no rounding) |

One row per dispatch; items never dispatched have no rows. Row order doesn't matter.
