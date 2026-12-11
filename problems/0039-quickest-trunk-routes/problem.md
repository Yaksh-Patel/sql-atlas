---
id: 39
slug: quickest-trunk-routes
title: Quickest trunk routes from Northgate
difficulty: hard
categories: [recursive-ctes, ctes]
domain: logistics
ordered: true
hints:
  - Build routes outward from Northgate with a recursive CTE. Each row carries the depot reached, the depots visited so far, the number of legs and the hours so far. Postgres wants the anchor and recursive columns to have the same type, so cast `hours` to plain `numeric` in the anchor.
  - The network has loops. Keep the visited depots in an integer array that starts with Northgate, and only extend a route to a depot not already in it; that ends the recursion and keeps Northgate out of the results. Integer arrays compare element by element as numbers, which is exactly the last tie-break.
  - "`WHERE l.to_depot_id <> ALL (r.path)` in the recursive step; then `DISTINCT ON (depot_id) … ORDER BY depot_id, total_hours, legs, path` and `array_to_string(path, ' > ')`."
added: 2026-12-06
---

Tarnway Logistics moves parcels between depots on overnight trunk lorries. The network planners
want, for every depot a parcel from **Northgate** (`depot_id` 1) can reach, the quickest way to
get it there.

Each row of `trunk_links` is a scheduled lorry from `from_depot_id` to `to_depot_id` taking
`hours` hours. Links are **one-way**: a return trip, when there is one, is its own row and may
take a different time. The network has loops, including links back into Northgate.

A **route** is a chain of links, each starting where the previous one ended, that begins at
Northgate and never visits a depot twice (Northgate included). Its **legs** are the number of
links and its **total hours** the sum of their `hours`; waiting time is ignored.

For each depot that a route reaches, pick the route with the fewest total hours; on a tie, the
fewest legs; if still tied, compare the depot ids position by position as numbers, and the
smaller id at the first difference wins (`1 > 2 > 7` beats `1 > 10 > 7`).

For example, with links from 1 to 2 (2.0 hours), 1 to 3 (1.5), 3 to 2 (0.5), 2 to 4 (2.5), 4 to 6
(1.0) and 1 to 6 (7.0): depot 2 gets `1 > 2` (2.0 hours, 1 leg), because `1 > 3 > 2` also takes
2.0 hours but has 2 legs. Depot 6 gets `1 > 2 > 4 > 6` (5.5 hours, 3 legs), quicker than the
direct link.

| Column | Meaning |
|---|---|
| `depot_id` | the depot reached |
| `legs` | the number of links on the chosen route (a direct link from Northgate is 1) |
| `total_hours` | its total hours, as summing `hours` gives it (for example `5.5` or `7.0`) |
| `route` | the depot ids from Northgate to this depot as text, joined by a space, `>` and a space, for example `1 > 2 > 4 > 6` |

One row per depot a route reaches. Northgate itself is never a row, and if no link leaves
Northgate the result is empty. Order by `depot_id`, lowest first.
