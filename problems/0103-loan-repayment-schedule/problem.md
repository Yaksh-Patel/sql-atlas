---
id: 103
slug: loan-repayment-schedule
title: A loan's repayment schedule
difficulty: hard
categories: [recursive-ctes, dates, case-when]
domain: finance
ordered: true
hints:
  - "Each month's interest depends on the balance left by the month before, and the rounding to the penny makes it impossible to jump straight to month n with a formula. Walk forward one month at a time with a recursive CTE that carries the balance."
  - "In each step: interest = ROUND(balance × annual_rate / 1200, 2); what is owed = balance + interest; the payment is the instalment, unless what is owed is no more than the instalment, in which case it is all of it. Stop recursing once the balance reaches 0, not when it goes negative."
  - "The recursive step can name the interest once with `CROSS JOIN LATERAL (SELECT ROUND(s.balance_after * l.annual_rate / 1200, 2) AS interest)`, then pay `LEAST(l.monthly_payment, s.balance_after + interest)`, keeping only rows `WHERE s.balance_after > 0`. Work out each due date from `issued_on`, not from the previous due date."
added: 2026-12-10
---

Quillfield Bank's lending team wants to send every borrower a **repayment schedule**: one line
per monthly payment, from the first to the one that clears the loan.

Each row of `loans` is a loan of `principal`, at `annual_rate` percent a year (`6.90` means
6.90%; `0.00` is interest-free), repaid by a fixed `monthly_payment`. A loan works like this:

1. The **balance** starts at the principal.
2. Each month, **interest** is charged on the balance: balance × `annual_rate` ÷ 1200, **rounded
   to the nearest penny** (halves round up, as `ROUND` does). The rounded interest is what is
   added, every month, so the next month's interest is worked out on a balance in whole pennies.
3. Then the **payment** is taken: the `monthly_payment`, unless the balance plus this month's
   interest is no more than the `monthly_payment`, in which case the payment is the balance plus
   the interest, and the loan is paid off. So the last payment is usually smaller than the
   others, and it clears the balance **exactly**.
4. The schedule ends with the payment that brings the balance to `0.00`. The balance never goes
   below zero, and there is no line after the loan is paid off.

The `monthly_payment` is always more than the first month's interest, so every loan is paid off
in the end.

Payment *n* is due *n* calendar months after `issued_on`: the same day of the month, or the last
day of the month when that month is shorter. Count every due date from `issued_on` (this is what
`issued_on + n months` gives in Postgres): a loan issued on 31 January is due on 29 February
(in 2024), 31 March, 30 April, and so on.

For example, a loan of £900.00 at 12.00% with a monthly payment of £400.00 is charged £9.00 in
its first month and owes £509.00 after the payment; then £5.09 interest, leaving £114.09; then
£1.14 interest and a last payment of **£115.23**.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `loan_id` | the loan |
| `payment_no` | 1 for the first payment, 2 for the second, and so on |
| `due_on` | the date the payment is due (a `date`, not a timestamp) |
| `interest` | the interest charged that month, rounded to the penny |
| `payment` | the amount paid that month |
| `balance_after` | the balance after the payment (`0.00` on the last line) |

Return one row per payment for every loan in the table. Order the rows by loan, then payment
(`ORDER BY loan_id, payment_no`).
