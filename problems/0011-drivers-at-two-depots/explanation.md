## Approach

Make one list of drivers per depot (`SELECT driver_id FROM runs WHERE depot_id = 2`, and the
same for depot 4) and keep the drivers that are in both. Putting `INTERSECT` between the two
queries does exactly that.

Like `UNION`, plain `INTERSECT` works on sets: it removes duplicates, so a driver with ten
Harbourside runs and three Millbrook runs comes out once.

Grouping works too: keep runs from the two depots (`WHERE depot_id IN (2, 4)`), group by driver
and require both depots:

```sql
HAVING COUNT(DISTINCT depot_id) = 2
```

So does `EXISTS`: drivers with a depot 2 run for whom a depot 4 run exists, with `DISTINCT`.

## Common mistakes

- **`INTERSECT ALL`.** It keeps duplicates: a driver appears as many times as the smaller of
  their two run counts.
- **`depot_id IN (2, 4)`.** That is "either depot", the union of the two lists, not the
  intersection.
- **`depot_id = 2 AND depot_id = 4`.** A `WHERE` condition looks at one row at a time, and no
  single run is from two depots, so the answer is always empty.
- **`HAVING COUNT(*) >= 2`.** It counts runs, so a driver with two runs from Harbourside alone
  passes. Count distinct depots.
- **No depot filter before `COUNT(DISTINCT depot_id) >= 2`.** That finds drivers who have worked
  at any two depots.
- **A self-join without `DISTINCT`.** Joining Harbourside runs to Millbrook runs gives one row per
  pair of runs, so a busy driver repeats many times.

## In an interview

Mention that `UNION`, `INTERSECT` and `EXCEPT` remove duplicates and their `ALL` forms keep
them. Then offer the `GROUP BY … HAVING COUNT(DISTINCT depot_id) = 2` version: it extends to
"all of these five depots" by changing one list and one number.
