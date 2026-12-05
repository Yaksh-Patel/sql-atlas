---
id: 11
slug: drivers-at-two-depots
title: Drivers who have run from both depots
difficulty: easy
categories: [set-ops]
domain: logistics
ordered: false
hints:
  - Build two lists of drivers, one per depot, and keep only the drivers that appear in both.
  - A driver with many runs from a depot is still one driver, so whatever combines the two lists must remove duplicates.
  - INTERSECT between two SELECTs keeps the rows both return, once each (INTERSECT ALL keeps the duplicates).
added: 2026-12-06
---

Tarnway Logistics is drawing up a cover rota for two of its busiest depots, **Harbourside**
(`depot_id = 2`) and **Millbrook** (`depot_id = 4`). The planners want the drivers who already
know both: those who have done at least one run from Harbourside **and** at least one run from
Millbrook.

Each row in `runs` is one delivery run by one driver from one depot on one day. A driver can do
many runs from the same depot, and runs from other depots too.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `driver_id` | a driver with at least one run from depot 2 and at least one run from depot 4 |

Return one row per driver, with no duplicates. Runs from other depots don't matter either way.
Row order doesn't matter.
