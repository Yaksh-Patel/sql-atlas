## Approach

Clean first, compare second. Both exports go through the same `SELECT`, so the five columns
line up and `' chol'` and `'CHOL'` become the same value:

```sql
SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
```

Then think of each cleaned export as a **multiset**: a bag of rows where the same row can be
there several times. `EXCEPT ALL` subtracts one bag from the other copy by copy. A row that is
in the lab bag 3 times and in the record bag once comes out of `lab EXCEPT ALL rec` twice,
which is exactly the 2 missing copies. Run it both ways, label each side, and stack the two
with `UNION ALL`:

```sql
SELECT 'record' AS missing_from, m.* FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m
```

Set operations compare whole rows the way `IS NOT DISTINCT FROM` does: two NULLs in the same
column count as equal. So an INR with no unit on both sides cancels out, with no special
handling, and a NULL value against a number is a difference, as it should be.

The alternatives count copies explicitly: stack both exports with a source tag, `GROUP BY` all
five columns (grouping also puts NULLs together), and expand the difference with
`generate_series(1, abs(in_lab - in_record))`. Or number each copy with `ROW_NUMBER()` per
result, so every line is unique, and anti-join on the five columns plus the copy number, using
`IS NOT DISTINCT FROM` for the nullable `value` and `unit`.

## Common mistakes

- **Plain `EXCEPT`.** It removes duplicates from both sides first, so it answers "is this result
  on the other side at all?", not "how many times?". A repeat test that lost one copy is not
  reported.
- **An anti-join on every column** (`LEFT JOIN … ON` all five `=`, `WHERE r.patient_id IS
  NULL`). `NULL = NULL` is NULL, not true, so every result with no unit or no value looks
  missing from both exports. It also ignores counts: one matching line hides any number of
  missing copies.
- **Not cleaning, or cleaning half.** `upper()` without `trim()` leaves `' chol'` different from
  `'CHOL'`; cleaning the code but not the unit leaves `'mmol/L'` different from `' MMOL/L'`.
  Either way a matching pair is reported as missing from both exports.
- **`UNION` to stack the two directions.** `UNION` removes duplicates, so 2 identical missing
  copies collapse into 1. Use `UNION ALL` whenever the rows are already the answer.
- **One direction only.** `lab EXCEPT ALL rec` finds what the record system lost, not what the
  lab export lacks. Reconciliation always needs both.

## In an interview

Say out loud whether the comparison is a set or a multiset: "can the same row legitimately
appear twice?" decides between `EXCEPT` and `EXCEPT ALL`. Mention that set operations treat
NULLs as equal while joins don't, and say what you would clean (case, padding) and that you
would agree that list with the data owners before trusting the result. Wrap each `EXCEPT ALL`
in parentheses or a subquery, so nobody has to remember how `UNION` and `EXCEPT` group when
they are chained.
