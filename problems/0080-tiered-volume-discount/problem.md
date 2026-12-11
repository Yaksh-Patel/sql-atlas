---
id: 80
slug: tiered-volume-discount
title: Tiered volume discount on order lines
difficulty: hard
categories: [joins, aggregation, nulls]
domain: e-commerce
ordered: false
hints:
  - "Treat it like income-tax brackets. For one line and one tier, how many of the line's units fall inside the tier? That count only depends on the quantity and the tier's two edges, and the open top tier has no upper edge."
  - "The units of a line inside a tier run from the tier's first unit to whichever comes first, the line's last unit or the tier's last unit, both included. Pair each line with every tier it reaches, add the bands up per line, and keep the lines that reach no tier. In Postgres, the smaller of the quantity and a NULL upper edge is the quantity, which suits the open tier."
  - "LEFT JOIN volume_tiers t ON t.from_unit <= l.quantity, then ROUND(COALESCE(SUM((LEAST(l.quantity, t.to_unit) - t.from_unit + 1) * l.unit_price * t.discount_pct / 100), 0), 2)."
added: 2026-12-10
---

Lantern & Loom sells to cafés, gift shops and boutiques through a trade account, with a volume
discount on every order line. The discount is tiered like tax brackets: a tier's percentage
applies only to the units of the line that fall inside that tier.

Number the units on a line 1, 2, and so on up to `quantity`. Each row of `volume_tiers` covers
unit numbers from `from_unit` to `to_unit`, both included; a blank (NULL) `to_unit` means no
upper limit. Each unit gets the `discount_pct` (a whole number of percent) of the tier its number
falls in, or none if it is in no tier. Tiers never overlap but can leave gaps or start above
unit 1, and the table can be empty when discounts are suspended.

For example, with tiers of 4% on units 20 to 59 and 10% from unit 60 on, a line of 80 units at
2.50 has units 1 to 19 at full price, 40 units at 4% off and 21 units at 10% off: a list total of
200.00, a discount of 9.25 (4.00 plus 5.25) and a net total of 190.75.

| Column | Meaning |
|---|---|
| `line_id` | the order line |
| `quantity` | its number of units |
| `list_total` | `quantity` times `unit_price`, before any discount |
| `discount` | the line's total discount, added up over all its tiers and then rounded once to 2 decimal places (halves round away from zero); 0 when no unit is discounted |
| `net_total` | `list_total` minus the rounded `discount` |

One row per line in `trade_lines`, including lines with no discount. Row order doesn't matter.
