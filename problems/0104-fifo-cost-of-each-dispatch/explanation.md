## Approach

Walking the stores one dispatch at a time (take from the oldest lot, move on when it's empty)
sounds like a loop, but there is a set-based way: **turn both sides into ranges of unit numbers
and match them where they overlap**.

1. **Lots become ranges.** Within an item, sort the lots by arrival. A running total of the
   quantities is where each lot's range ends, and subtracting the lot's own quantity gives where
   it starts. With lots of 40, 30, 25 and 50, the ranges are units 1–40, 41–70, 71–95 and
   96–145, written half-open as (0, 40], (40, 70], (70, 95], (95, 145].
2. **Dispatches become ranges the same way**, in dispatch order: 25, 15 and 60 units are
   (0, 25], (25, 40] and (40, 100]. Because stock never runs out, the n-th unit to leave is
   always the n-th unit that arrived, so the two numberings line up.

```sql
SUM(quantity) OVER (PARTITION BY item_code ORDER BY received_at, lot_id) - quantity AS from_unit
```

3. **Join where the ranges overlap**, and take the size of the overlap:

```sql
ON l.item_code = s.item_code AND l.from_unit < s.to_unit AND s.from_unit < l.to_unit
... SUM((LEAST(s.to_unit, l.to_unit) - GREATEST(s.from_unit, l.from_unit)) * l.unit_cost)
```

   The dispatch (40, 100] overlaps (40, 70] by 30 units, (70, 95] by 25 and (95, 145] by 5. It
   doesn't overlap (0, 40]: they meet at 40 but share no unit. Each joined row is one
   lot-to-dispatch slice, so `COUNT(*)` is the number of lots used, however many there are.

The `lot_id` and `dispatch_id` in the window's `ORDER BY` matter. Without a tie-breaker, the
default `RANGE` frame treats rows with the same time as peers and gives them the same running
total, so two lots that came off one lorry would claim the same units.

Another correct route numbers every single unit with `generate_series` and joins the n-th unit
out to the n-th unit in. It's easy to trust, but the rows grow with the number of units (a lot
of 2,000 boxes is 2,000 rows), while the range join grows only with the number of lots and
dispatches.

## Common mistakes

- **No `PARTITION BY item_code`.** The unit numbers run on across items, so pallets are matched
  against the unit numbers of tape lots, and the costs are nonsense.
- **Ordering by the ids.** A lot keyed in late has a low `lot_id` but arrived after others; FIFO
  is about when stock arrived and left, not when the paperwork was typed.
- **Ordering by the time alone.** Two lots that arrived at the same moment get the same running
  total (the `RANGE` frame adds peers together), so their ranges overlap and some units are
  charged twice, at both prices.
- **`<=` in the overlap test.** A lot that ends exactly where the dispatch starts, or starts
  exactly where it ends, joins with an overlap of 0. The cost is still right (0 units cost
  nothing), but `lots_used` counts a lot that gave nothing.
- **Charging everything at the first lot's price.** Fine while a dispatch fits inside one lot,
  wrong as soon as it crosses into the next.
- **Handling only one crossing.** "The rest of this lot, then the next lot" (with `LEAD`) breaks
  when a large dispatch empties two or more lots on the way, like the 60 pallets above.

## In an interview

Say that FIFO matching is an interval overlap problem once both sides are numbered with running
totals, and that the same trick costs share sales, matches payments to invoices, and allocates
stock to orders. Mention the assumption it relies on: stock never goes negative. If a dispatch
could happen before the stock it uses had arrived, you would have to decide whether it waits for
the next lot or is charged at a provisional price, and the simple range join would quietly assign
it units from the future.
