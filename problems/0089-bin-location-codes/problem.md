---
id: 89
slug: bin-location-codes
title: Full location codes for warehouse bins
difficulty: medium
categories: [recursive-ctes, strings]
domain: logistics
ordered: false
hints:
  - A bin's code needs every node above it, and the number of levels varies, so walk the tree with a recursive query. Start from the warehouses (the nodes with no parent) and step down to each node's children, carrying the code built so far.
  - Each step adds a dash and the child's own piece, whose prefix depends on its kind; aisles and bins need their number padded to two digits with a leading zero. Walking down from the warehouses never reaches a node whose chain is broken, and the walk visits every kind of node, so keep only the bins at the end.
  - "In the recursive part: p.code || '-' || CASE c.kind WHEN 'zone' THEN 'Z' || c.num WHEN 'aisle' THEN 'A' || lpad(c.num::text, 2, '0') … END."
added: 2026-12-10
---

Tarnway's pickers find stock by a **location code** printed on each bin, such as
`WH1-Z2-A07-S3-B12`: warehouse 1, zone 2, aisle 7, shelf 3, bin 12. The labels are being
reprinted, and the team needs the full code of every bin.

`storage_nodes` is a tree. Each node is a `warehouse`, `zone`, `aisle`, `shelf` or `bin`;
`parent_id` is the node it sits in, and `num` is its number within that parent.

- Warehouses are the only nodes with no parent. Going down, the levels come in the order
  warehouse, zone, aisle, shelf, bin, but a level can be skipped: a small warehouse has no zones,
  and a floor bin sits straight in an aisle. Some nodes have nothing in them yet.
- When a node is deleted, the rows beneath it can be left behind, pointing at a parent that no
  longer exists. A node is **orphaned** when its chain of parents hits such a missing node before
  reaching a warehouse.

A bin's code has one piece per node on the path from its warehouse down to the bin, warehouse
first, joined with `-`. A piece is the prefix for the node's kind (`WH`, `Z`, `A`, `S` or `B`)
followed by its `num`. Aisle and bin numbers are written as two digits (`A07`, `B04`); the others
have no leading zero (`S10`). A skipped level adds no piece. For example, floor bin 2 in aisle 11
of warehouse 3, which has no zones, is `WH3-A11-B02`.

Give the location code of every bin that isn't orphaned.

| Column | Meaning |
|---|---|
| `node_id` | the bin |
| `location_code` | its full location code, as text |

One row per bin that isn't orphaned; orphaned bins and nodes of other kinds have no row. Row
order doesn't matter.
