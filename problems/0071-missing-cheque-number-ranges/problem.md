---
id: 71
slug: missing-cheque-number-ranges
title: Gaps in cheque numbering
difficulty: medium
categories: [gaps-islands, lag-lead]
domain: finance
ordered: true
hints:
  - Sort each account's distinct cheque numbers and look at each one next to the number that follows it. When the step is bigger than 1, the numbers in between are missing.
  - LEAD(cheque_number) gives the next number, but only within the right list. Which clause keeps one account's numbers from running into the next account's? And what should a repeated number (a step of 0) do?
  - "LEAD(cheque_number) OVER (PARTITION BY account_id ORDER BY cheque_number), keep the rows where next_number > cheque_number + 1, and report cheque_number + 1 to next_number - 1."
added: 2026-12-10
---

Quillfield Bank still clears paper cheques for some current accounts. Each chequebook is numbered
in sequence, and its holder usually writes the cheques in order, so when a number in the middle
never turns up the operations team wants to know: it may have been lost, stopped or not yet paid
in, and some customers ask to have it cancelled.

`cheques` has one row per cheque presented for payment from an account. `cheque_number` is the
serial number printed on it; numbers are per account, so two accounts can use the same numbers.
Two things in the data need care:

- **Repeats.** The same cheque is sometimes recorded twice (a clearing file loaded twice, or a
  re-presented cheque), so a number can appear more than once for an account. A number is
  **issued** if it appears at least once; a repeat is not a gap.
- **Unreadable numbers.** When the scanner can't read the number, `cheque_number` is NULL. Ignore
  those rows completely.

For each account, look only between its **lowest and highest issued numbers**. A number in that
range that was never issued is **missing**, and missing numbers that follow each other form one
**run**. For example, issued numbers 201, 202, 204, 205, 209 have two runs: 203 (one number) and
206 to 208 (three numbers). Nothing before an account's lowest number or after its highest counts.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `account_id` | the account |
| `first_missing` | the first missing number in the run (an integer) |
| `last_missing` | the last missing number in the run; equal to `first_missing` for a run of one |
| `missing_count` | how many numbers are missing in the run (an integer) |

Return one row per run, so an account with no missing numbers has no rows. Order by `account_id`,
then `first_missing`, both ascending (`ORDER BY account_id, first_missing`).
