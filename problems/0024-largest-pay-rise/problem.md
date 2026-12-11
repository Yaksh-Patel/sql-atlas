---
id: 24
slug: largest-pay-rise
title: Each employee's largest pay rise
difficulty: medium
categories: [lag-lead, ranking]
domain: hr
ordered: false
hints:
  - A change is measured against the salary just before it. Put that previous salary on each row, looking only at the same person's history, in `effective_on` order (not `record_id` order).
  - "`salary` is a whole number, so make sure the percentage is worked out with decimals, not in whole-number arithmetic, and as a share of the old salary. Then pick each person's best rise: highest percentage, earliest date on a tie, exactly one row."
  - "LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on), then ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY pct DESC, effective_on) = 1 among the rises."
added: 2026-12-06
---

Copperfern's reward team is reviewing how pay has moved over the years and wants, for every
employee, the **biggest single pay rise** they have had, in percentage terms.

`salary_history` has one row for each salary a person has been on, from the date it took effect;
salaries are whole currency units. A person's earliest record is their starting salary, not a
rise. Every later record is a **change** from the record just before it in `effective_on` order
(never two on one date). `record_id` is no guide to that order: some history was back-filled
later, with higher ids.

A change's **percentage** is the new salary minus the previous salary, as a percentage of the
previous salary. A **rise** has a percentage above zero; cuts and records with an unchanged
salary are not rises, though the next change is measured from them.

For each employee, return their rise with the highest percentage; if two rises tie exactly,
return the earlier. For example, 50,000 to 55,000 in 2018 and 55,000 to 60,500 in 2020 are both
10%, so the 2018 rise is returned, with `rise_pct` 10.00. Employees with no rise are left out.

| Column | Meaning |
|---|---|
| `employee_id` | the employee |
| `effective_on` | the date the rise took effect (a date) |
| `previous_salary` | the salary just before it |
| `new_salary` | the salary after it |
| `rise_pct` | its percentage, rounded to 2 decimal places (7.14, 10.00) |

One row per employee with at least one rise. Row order doesn't matter.
