## Approach

Two steps: drop the changes that hadn't happened yet, then keep each loan's latest remaining
change. "Latest" needs a full ordering, so the tie rule goes into the window's `ORDER BY` as a
second key:

```sql
ROW_NUMBER() OVER (PARTITION BY loan_id ORDER BY changed_at DESC, change_id DESC) AS rn
```

With both keys no two changes of one loan can share a position, so `rn = 1` is exactly one row
per loan, and the same row every time the query runs.

The 2025 filter goes in the `WHERE` of the inner query, *before* the numbering. That way a loan
whose latest change is in 2025 falls back to its last change of 2024. Postgres's `DISTINCT ON
(loan_id)` with the same `ORDER BY` is a shorter way to write the same thing.

## Common mistakes

- **`MAX(changed_at)` joined back to the table.** It finds the right time, but when two changes
  share that time both match the join, and the loan appears twice.
- **`GROUP BY loan_id` with `MAX(status)`.** `MAX` on text is alphabetical, so a loan that went
  `in_arrears` and then back to `active` reports `in_arrears`. Each `MAX` picks its own row; they
  don't have to come from the same change.
- **`ROW_NUMBER()` ordered by `changed_at` alone.** It still returns one row per loan, which looks
  right, but on a tie it picks whichever change the sort puts first. That can change between runs
  and isn't the higher `change_id`.
- **`RANK()` instead of `ROW_NUMBER()`.** Tied changes share rank 1, so both are kept.
- **Filtering 2025 out after picking the latest.** The latest change overall is in 2025 for some
  loans; dropping it afterwards drops the loan, instead of falling back to its 2024 status.
- **Highest `change_id` as the latest.** Ids follow the order changes were recorded, and a
  backdated correction gets a high id for an early `changed_at`.

## In an interview

For any "latest row per group" question, ask what happens on a tie before writing the query, and
put the answer into the `ORDER BY` as a tie-breaker. Mention that without one, `ROW_NUMBER` is
non-deterministic: the tests may pass today and fail after the table is rewritten.
