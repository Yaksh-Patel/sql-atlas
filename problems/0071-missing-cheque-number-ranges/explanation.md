## Approach

A gap is visible from the issued numbers themselves: sort an account's numbers, and wherever one
number is followed by a number more than 1 higher, everything in between is missing. `LEAD`
puts each number next to the one after it:

```sql
LEAD(cheque_number) OVER (PARTITION BY account_id ORDER BY cheque_number) AS next_number
```

Then keep the rows `WHERE next_number > cheque_number + 1`. The run starts just after the issued
number and ends just before the next one, so it is `cheque_number + 1` to `next_number - 1`,
and it holds `next_number - cheque_number - 1` numbers.

The edge cases fall out on their own:

- The highest number in each account has no next number. `LEAD` gives NULL, the comparison is
  NULL, and the row is dropped, so nothing after the highest number is reported.
- Unreadable numbers are removed in `WHERE` before the window sees them.
- Repeats are removed with `DISTINCT`. Even without it, a repeat is followed by the same number,
  a step of 0, which `> cheque_number + 1` also ignores; but `DISTINCT` states the intent.

Another correct approach builds every number from each account's lowest to highest with
`generate_series`, keeps the ones never issued with `NOT EXISTS`, and groups consecutive ones
into runs with the `n - ROW_NUMBER()` trick. It works, but it creates a row for every number in
the range, so a long gap (say a chequebook skipped by thousands) costs thousands of rows, where
`LEAD` only ever looks at the issued cheques.

## Common mistakes

- **No `PARTITION BY account_id`.** All accounts become one list. The space between one
  account's last cheque and the next account's first looks like a huge gap, and an account's
  numbers can fill another account's real gap.
- **Reporting the neighbours.** `cheque_number` and `next_number` are the cheques that *were*
  presented on either side of the run, not its first and last missing numbers.
- **`next_number - cheque_number`** counts one too many: from 205 to 209 is a step of 4, but
  only three numbers (206, 207, 208) are missing.
- **`next_number <> cheque_number + 1`.** "Not the next number" also catches a repeat, a step
  of 0, which then reports a "run" from n + 1 to n - 1 with -1 cheques missing.
- **`NOT IN` in the series approach.** With an unreadable (NULL) number in the subquery, `NOT IN`
  can never be true for that account, and all its gaps vanish. Use `NOT EXISTS`.

## In an interview

Name the pattern: this is the "gaps" half of gaps and islands, and `LEAD` (or `LAG`) over the
existing values solves it without generating anything. Ask whether duplicates and NULLs can occur
before writing, and say what you do with them. If asked for the "islands" instead (the runs of
cheques that *were* issued), mention the `cheque_number - ROW_NUMBER()` grouping key.
