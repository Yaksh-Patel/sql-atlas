## Approach

This is the tax-bracket pattern. For one line and one tier, the units of the line inside the
tier run from `from_unit` up to whichever comes first, the line's last unit or the tier's last
unit. Both ends are included, so the count is:

```sql
LEAST(l.quantity, t.to_unit) - t.from_unit + 1
```

That is only meaningful when the line reaches the tier at all, so join each line to the tiers
with `t.from_unit <= l.quantity`, which also keeps the count at 1 or more. For the open top tier,
`to_unit` is NULL, and Postgres `LEAST` ignores NULL arguments, so the expression becomes
`quantity - from_unit + 1`: every unit from the tier's start to the end of the line. (Other
databases return NULL from `LEAST` with a NULL argument; there you would write
`COALESCE(t.to_unit, l.quantity)`.)

Make the join a `LEFT JOIN`, so a line that reaches no tier keeps one row with NULL tier
columns, then add up the bands per line. `SUM` over that one NULL row is NULL, so `COALESCE` it
to 0, and round once at the end:

```sql
ROUND(COALESCE(SUM(band_units * unit_price * discount_pct / 100), 0), 2)
```

`numeric` arithmetic is exact, so the sum carries every fraction of a cent until the single
rounding. The net total subtracts the rounded discount, so the two printed columns always add
back up to the list total.

Other correct forms: a `LATERAL` aggregate over all tiers with `GREATEST(…, 0)` clamping the
bands a line doesn't reach to zero units (an aggregate with no `GROUP BY` always returns one
row, so small lines and an empty tier table give 0), or expanding each line into one row per unit
with `generate_series` and giving each unit its tier's rate. The unit-by-unit form is the easiest
to reason about but builds a row per unit, which gets slow on very large quantities.

## Common mistakes

- **A flat rate for the tier reached.** Looking up the tier the quantity falls in and applying
  its percentage to every unit is how many real price lists work, but not this one: the 80-unit
  line in the example would get 10% off all 80 units, a discount of 20.00 instead of 9.25.
- **One unit short per band.** `LEAST(quantity, to_unit) - from_unit` treats the band as
  half-open. The 80-unit line in the example then gets 39 units at 4% and 20 at 10%, one
  short in each band.
- **Losing the open top tier.** `CASE WHEN quantity <= to_unit THEN … ELSE to_unit - from_unit
  + 1 END` falls to the `ELSE` branch when `to_unit` is NULL, the result is NULL, and `SUM`
  silently skips it, so the biggest lines lose their best discount.
- **An inner join.** Lines below the first tier (and every line, when the tier table is empty)
  have no matching tier and vanish instead of showing a 0 discount.
- **Integer division.** `band_units * discount_pct / 100` is all integers, so the example's 40
  units at 4% become 1 unit's worth instead of 1.6. Bring the `numeric` price in before dividing.
- **Rounding each band.** Rounding every band to cents before adding them up can be a cent or
  more out once two or three bands are involved. Round the line's total once.

## In an interview

Ask first whether the discount is marginal (per band) or flat (the whole line at the tier
reached): both exist in real price lists and give very different numbers. Then say how the open
top tier is stored, and why you keep lines that reach no tier.
