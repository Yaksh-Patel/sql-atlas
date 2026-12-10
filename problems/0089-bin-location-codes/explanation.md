## Approach

The depth isn't fixed (some warehouses have no zones, some bins have no shelf), so a set number
of self-joins can't build the code. A recursive CTE can: start at the warehouses and step down one
level at a time, each child taking its parent's code and adding its own piece.

```sql
p.code || '-' || CASE c.kind
                     WHEN 'zone'  THEN 'Z' || c.num
                     WHEN 'aisle' THEN 'A' || lpad(c.num::text, 2, '0')
                     …
```

Walking **down** gets two things right without extra work. The code is built warehouse first,
because each step appends to the end. And an orphaned node is never reached: the walk only
follows rows whose parent it has already reached, so a branch hanging off a deleted node is never
visited. A skipped level needs no special case either; a floor bin's parent is simply the aisle.

The walk produces a row for every reachable node, so the last step is `WHERE kind = 'bin'`.

`lpad(num::text, 2, '0')` pads 7 to `07` and leaves 12 alone. `to_char(num, 'FM00')` does the same
(`FM` drops the leading space `to_char` reserves for a sign).

## Common mistakes

- **Returning every node.** The recursion visits zones, aisles and shelves on its way down. Only
  bins get a label.
- **Keeping the leaves instead of the bins.** "Nodes with no children" also catches an empty
  shelf or an empty zone. Filter on `kind`.
- **Climbing up without checking where the climb ended.** Walking up from each bin works, but
  the climb from an orphaned bin just stops when the parent isn't there. Keeping each bin's
  longest climb then prints a partial code such as `S3-B12`. Keep only climbs that reach a node
  with `parent_id IS NULL`.
- **Climbing up and appending at the end.** Going up, each new piece belongs at the front:
  `piece || '-' || code`. Appending gives `B12-S3-A07-Z2-WH1`.
- **No padding.** `'A' || num` gives `A7`. Aisles and bins need two digits; zones and shelves
  don't.
- **Four self-joins.** Bin to shelf to aisle to zone to warehouse works only when every level is
  present. Inner joins silently drop floor bins and every bin in a warehouse with no zones.

## In an interview

Say which direction you're walking and why. Top-down from the roots builds the path in reading
order and drops orphans for free; bottom-up from the bins touches fewer rows when you only need a
few bins, but then you have to prepend each piece and check that you reached a root. Both are
fine; knowing the difference is the point.
