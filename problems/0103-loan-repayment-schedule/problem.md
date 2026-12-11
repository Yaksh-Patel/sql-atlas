---
id: 103
slug: loan-repayment-schedule
title: A loan's repayment schedule
difficulty: hard
categories: [recursive-ctes, dates, case-when]
domain: finance
ordered: true
hints:
  - Each month's interest depends on the balance left by the month before, and the rounding to the penny makes it impossible to jump straight to month n with a formula. Walk forward one month at a time with a recursive query that carries the balance.
  - In each step, round the interest to the penny first, then add it to the balance to get what is owed. The payment is the instalment, or all that is owed if that is no more than the instalment. Stop once the balance reaches 0, not when it goes negative, and work out each due date from `issued_on`, not from the previous due date.
  - "CROSS JOIN LATERAL (SELECT ROUND(s.balance_after * l.annual_rate / 1200, 2) AS interest) names the interest once; pay LEAST(l.monthly_payment, s.balance_after + interest), and recurse only WHERE s.balance_after > 0."
added: 2026-12-10
---

Quillfield Bank's lending team wants to send every borrower a **repayment schedule**: one line per
monthly payment, from the first to the one that clears the loan.

Each row of `loans` is a loan of `principal` at `annual_rate` percent a year (`0.00` is
interest-free), repaid by a fixed `monthly_payment`. The payment is always more than the first
month's interest, so every loan is paid off in the end. The balance starts at the principal, and
each month:

1. **Interest** is charged on the balance: a twelfth of `annual_rate` percent of it, rounded to
   the nearest penny, halves rounding up. The rounded figure is what is added, so the balance is
   always in whole pennies.
2. The **payment** is the `monthly_payment`, unless the balance plus this month's interest is no
   more than that. Then the payment is the balance plus the interest, the balance becomes exactly
   0.00, and the schedule ends there.

Payment n is due n calendar months after `issued_on`, always counted from `issued_on`: the same
day of the month, or the last day of a shorter month. A loan issued on 31 January 2024 is due on
29 February, 31 March, 30 April and so on.

For example, £500.00 at 6.00% with a monthly payment of £300.00 is charged £2.50 of interest in
month 1 and left at £202.50. Month 2 charges £1.01, so the last payment is £203.51.

List every loan's repayment schedule.

| Column | Meaning |
|---|---|
| `loan_id` | the loan |
| `payment_no` | 1 for the first payment, 2 for the second, and so on |
| `due_on` | the date the payment is due, as a date, not a timestamp |
| `interest` | the interest charged that month, rounded to the penny |
| `payment` | the amount paid that month |
| `balance_after` | the balance after the payment (0.00 on the last line) |

One row per payment, for every loan in the table. Order by `loan_id`, then by `payment_no`.
