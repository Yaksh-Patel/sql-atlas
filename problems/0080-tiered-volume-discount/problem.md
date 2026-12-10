---
id: 80
slug: tiered-volume-discount
title: Tiered volume discount on order lines
difficulty: hard
categories: [joins, aggregation, nulls]
domain: e-commerce
ordered: false
hints:
  - Treat it like income-tax brackets. For one line and one tier, how many of the line's units fall inside the tier? That count only depends on the quantity and the tier's two edges, and the open top tier has no upper edge.
  - The units of a line inside a tier are min(quantity, to_unit) − from_unit + 1, when that is positive. Postgres LEAST ignores a NULL argument, so LEAST(quantity, to_unit) is just the quantity for the open tier. Join every tier the line reaches, add the bands up per line, and keep lines that reach no tier.
  - "LEFT JOIN volume_tiers t ON t.from_unit <= l.quantity, then ROUND(COALESCE(SUM((LEAST(l.quantity, t.to_unit) - t.from_unit + 1) * l.unit_price * t.discount_pct / 100), 0), 2)."
added: 2026-12-10
---

Lantern & Loom sells to cafés, gift shops and boutiques through a trade account, with a
**volume discount** on every order line. The discount is **tiered like tax brackets**: a tier's
percentage applies only to the units of the line that fall inside that tier, not to the whole
line.

Think of the units on a line as numbered 1, 2, …, `quantity`. Each row of `volume_tiers` covers
the unit numbers from `from_unit` to `to_unit`, **both included**; `to_unit` is NULL for a tier
with no upper limit. Every unit gets the `discount_pct` of the tier its number falls in, or no
discount if it is in no tier. For example, with tiers 10–49 at 5%, 50–99 at 10% and 100+ at 15%,
a line of 120 units has units 1–9 at full price, 40 units at 5% off, 50 units at 10% off and
21 units at 15% off.

- `discount_pct` is a whole number of percent (5 means 5%).
- Tiers never overlap, and at most one is open-ended (it is then the highest). The tiers don't
  have to start at unit 1 and may leave gaps; units in no tier are full price. The tier table
  can be **empty**, when discounts are suspended: then every line is at full price.
- `quantity` is at least 1, and `unit_price` is the list price of one unit.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `line_id` | the order line |
| `quantity` | its number of units |
| `list_total` | `quantity × unit_price`, before any discount |
| `discount` | the total discount on the line, **rounded to 2 decimal places once**, after adding up all its tiers (Postgres `round` on `numeric`: halves round away from zero). `0` when no unit is discounted. |
| `net_total` | `list_total − discount`, using the rounded discount |

Return **one row per line in `trade_lines`**, including lines with no discount. Row order
doesn't matter.
