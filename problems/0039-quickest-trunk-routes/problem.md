---
id: 39
slug: quickest-trunk-routes
title: Quickest trunk routes from Northgate
difficulty: hard
categories: [recursive-ctes, ctes]
domain: logistics
ordered: true
hints:
  - Build routes outward from Northgate with a recursive CTE. Each row carries the depot reached, the depots visited so far, the number of legs and the hours so far. (Postgres wants the anchor and recursive columns to have the same type, so write `hours::numeric` in the anchor.)
  - The network has loops. Keep the visited depots in an `int[]` that starts as `ARRAY[1, …]` and only extend a route to a depot not already in it, `WHERE l.to_depot_id <> ALL (r.path)`. That ends the recursion and keeps Northgate out of the results.
  - Then keep one route per depot. Arrays compare element by element as numbers, which is exactly the last tie-break, so `DISTINCT ON (depot_id) … ORDER BY depot_id, total_hours, legs, path` does it. Format with `array_to_string(path, ' > ')`.
added: 2026-12-06
---

Tarnway Logistics moves parcels between depots on overnight trunk lorries. The network planners
want, for every depot a parcel from **Northgate** (`depot_id = 1`) can reach, the quickest way to
get it there.

Each row of `trunk_links` is a scheduled lorry from `from_depot_id` to `to_depot_id` taking
`hours` hours (always more than 0). Links are **one-way**: a link from A to B does not mean there
is one from B to A, and when there is, it is a separate row and may take a different time. The
network has loops, including links back into Northgate.

A **route** is a sequence of links, each starting where the previous one ended, that begins at
Northgate and never visits the same depot twice (Northgate included). Its **legs** are the number
of links it uses and its **total hours** the sum of their `hours`. Time spent waiting at a depot
is ignored.

For every depot other than Northgate that at least one route reaches, pick one route:

1. the one with the **fewest total hours**;
2. if several tie on hours, the one with the **fewest legs**;
3. if several still tie, compare their depot ids position by position **as numbers**: the first
   position where they differ decides, and the smaller id wins. So `1 > 2 > 7` beats
   `1 > 10 > 7`.

Depots that no route reaches are left out, and Northgate itself is never a row. If no link leaves
Northgate, the result is empty.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `depot_id` | the depot reached |
| `legs` | the number of links on the chosen route (an integer; a direct link from Northgate is 1) |
| `total_hours` | the chosen route's total hours, a `numeric` with one decimal place, as summing `hours` gives it (for example `5.5` or `7.0`) |
| `route` | the chosen route as text: the depot ids from Northgate to the destination joined by `' > '` (a space, a greater-than sign, a space), for example `1 > 3 > 6` |

Order the rows by `depot_id` ascending.
