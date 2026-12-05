---
id: 24
slug: largest-pay-rise
title: Each employee's largest pay rise
difficulty: medium
categories: [lag-lead, ranking]
domain: hr
ordered: false
hints:
  - A change is measured against the salary just before it. LAG can put that previous salary on each row, as long as it only ever looks at the same person's history, in date order.
  - salary is an int. Make sure the percentage is worked out in numeric, not in integer arithmetic, and is a percentage of the old salary.
  - "LAG(salary) OVER (PARTITION BY employee_id ORDER BY effective_on), then ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY pct DESC, effective_on) = 1 among the rises."
added: 2026-12-06
---

Copperfern's reward team is reviewing how pay has moved over the years and wants, for every
employee, the **biggest single pay rise** they have had, in percentage terms.

`salary_history` has one row for each salary a person has been on, from the date it took
effect. Salaries are whole currency units (`int`). A person's **earliest** record is their
starting salary: it is not a rise. Every later record is a **change** from the record just before
it in `effective_on` order (a person never has two records on the same date). `record_id` is no
guide to that order: some history was back-filled after the payroll migration, with higher ids.

A change's percentage is measured against the **previous** salary:

    (new salary − previous salary) × 100 / previous salary

A **rise** is a change with a percentage above zero. A cut has a negative percentage, and a record
with the same salary as the one before (re-recorded on a change of job title, say) is neither.

For each employee, return their rise with the **highest percentage**. If two of their rises have
exactly the same percentage, return the **earlier** one. Employees with no rise at all (only a
starting salary, or only cuts and unchanged records) are left out.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `employee_id` | the employee |
| `effective_on` | the date the rise took effect (a `date`) |
| `previous_salary` | the salary just before the rise |
| `new_salary` | the salary after it |
| `rise_pct` | the percentage, as a numeric rounded with `ROUND(…, 2)`, e.g. `7.14` or `10.00` |

Return one row per employee with at least one rise. Row order doesn't matter.
