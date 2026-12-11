---
id: 71
slug: missing-cheque-number-ranges
title: Gaps in cheque numbering
difficulty: medium
categories: [gaps-islands, lag-lead]
domain: finance
ordered: true
hints:
  - "Sort each account's distinct cheque numbers and look at each one next to the number that follows it. When the step is bigger than 1, the numbers in between are missing."
  - "A window function can fetch the next number, but only within the right list: keep one account's numbers from running into the next account's. And make sure a repeated number (a step of 0) doesn't count as a gap."
  - "LEAD(cheque_number) OVER (PARTITION BY account_id ORDER BY cheque_number) AS next_number; keep the rows where next_number > cheque_number + 1, and report cheque_number + 1 to next_number - 1."
added: 2026-12-10
---

Quillfield Bank still clears paper cheques for some current accounts. Chequebooks are numbered in
sequence, so when a number in the middle never turns up, the operations team wants to know: the
cheque may have been lost or stopped, and some customers ask to have it cancelled.

`cheques` has one row per cheque presented. Numbers are per account, so two accounts can use the
same numbers. The same cheque is sometimes recorded twice; a number is **issued** if it appears
at least once, and a repeat is not a gap. Rows whose `cheque_number` is blank (NULL, unreadable)
are ignored completely.

For each account, look only between its lowest and highest issued numbers. A number in that
range that was never issued is **missing**, and missing numbers that follow each other form one
**run**. For example, issued numbers 41, 42, 44, 45, 45 and 49 give two runs: 43 (one number)
and 46 to 48 (three numbers). Nothing before the lowest number or after the highest counts.

| Column | Meaning |
|---|---|
| `account_id` | the account |
| `first_missing` | the first missing number in the run |
| `last_missing` | the last missing number in the run; the same as `first_missing` for a run of one |
| `missing_count` | how many numbers are missing in the run |

One row per run; an account with no missing numbers has no rows. Order by `account_id`, then by
`first_missing`, both lowest first.
