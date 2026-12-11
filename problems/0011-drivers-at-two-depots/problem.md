---
id: 11
slug: drivers-at-two-depots
title: Drivers who have run from both depots
difficulty: easy
categories: [set-ops]
domain: logistics
ordered: false
hints:
  - Build two lists of drivers, one per depot, and keep only the drivers that appear in both. A condition on a single row can't do it, because no run is from two depots at once.
  - A driver with many runs from a depot is still one driver, so whatever combines the two lists must remove duplicates. Counting runs instead of depots lets a driver with two Harbourside runs through.
  - INTERSECT between the two lists keeps the drivers both return, once each. INTERSECT ALL would keep the duplicates.
added: 2026-12-06
---

Tarnway Logistics is drawing up a cover rota for two of its busiest depots, **Harbourside**
(`depot_id` 2) and **Millbrook** (`depot_id` 4). The planners want the drivers who already know
both.

Each row in `runs` is one delivery run by one driver from one depot on one day.

Find the drivers with at least one run from depot 2 **and** at least one run from depot 4. Runs
from other depots don't matter either way. For example, a driver with three Harbourside runs and
two Millbrook runs is listed once; a driver with two Millbrook runs and a run from depot 1 is not
listed.

| Column | Meaning |
|---|---|
| `driver_id` | a driver with at least one run from each of the two depots |

One row per driver, with no duplicates. Row order doesn't matter.
