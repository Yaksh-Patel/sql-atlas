---
id: 89
slug: bin-location-codes
title: Full location codes for warehouse bins
difficulty: medium
categories: [recursive-ctes, strings]
domain: logistics
ordered: false
hints:
  - "A bin's code needs every node above it, and the number of levels varies, so walk the tree with a recursive CTE. Start from the warehouses (`parent_id IS NULL`) and step down to each node's children, carrying the code built so far."
  - "Each step appends `'-'` and the child's own piece. The piece depends on the kind: a `CASE` on `kind` picks the prefix, and `lpad(num::text, 2, '0')` gives aisles and bins their two digits. Walking down from the warehouses never reaches a node whose chain is broken."
  - "In the recursive part: p.code || '-' || CASE c.kind WHEN 'zone' THEN 'Z' || c.num WHEN 'aisle' THEN 'A' || lpad(c.num::text, 2, '0') … END. At the end keep only the rows WHERE kind = 'bin'."
added: 2026-12-10
---

Tarnway rents out storage space in the warehouses at some of its depots. Pickers find stock by a
**location code** printed on each bin, such as `WH1-Z2-A07-S3-B12`: warehouse 1, zone 2, aisle 7,
shelf 3, bin 12. The labels are being reprinted, and the team needs the full code of every bin.

The layout is stored as a tree in `storage_nodes`. Each row is one node: a warehouse, zone, aisle,
shelf or bin (`kind`, lower case). `parent_id` is the `node_id` of the node it sits in, and `num`
is its number within that parent (1, 2, 3, …).

- Warehouses are the top of the tree, and they are the only nodes with `parent_id` NULL.
- Going down, the levels always come in the order warehouse, zone, aisle, shelf, bin, but a level
  can be **skipped**: a small warehouse has no zones (its aisles sit straight in the warehouse),
  and floor bins sit straight in an aisle with no shelf. Bins are always the bottom level.
- Some nodes have nothing in them yet: a new shelf with no bins, an empty zone.
- When part of a warehouse is taken out of the system, its row is deleted, but the rows beneath
  it are sometimes left behind, still pointing at a `parent_id` that no longer exists. A node is
  **orphaned** when following `parent_id` upwards hits such a missing node before reaching a
  warehouse. There are no cycles.

A bin's location code is one piece per node on the path from its warehouse down to the bin, in
that order (warehouse first), joined with `-`. Each node's piece is a prefix for its kind followed
by its `num`:

| `kind` | Piece | Examples |
|---|---|---|
| `warehouse` | `WH` and the number | `WH1` |
| `zone` | `Z` and the number | `Z2` |
| `aisle` | `A` and the number as **two digits** | `A07`, `A23` |
| `shelf` | `S` and the number | `S3`, `S10` |
| `bin` | `B` and the number as **two digits** | `B04`, `B12` |

Aisles and bins are numbered 1 to 99; warehouses, zones and shelves are written with no leading
zero. A skipped level adds no piece: a floor bin in a warehouse with no zones has a code like
`WH3-A11-B02`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `node_id` | the bin |
| `location_code` | its full location code, as `text` |

Return one row per bin that isn't orphaned. Leave out orphaned bins, and every node that isn't a
bin. Row order doesn't matter.
