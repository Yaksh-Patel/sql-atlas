---
id: 120
slug: timesheets-with-missing-employee-details
title: Timesheets with missing employee details
difficulty: easy
categories: [joins, anti-joins, nulls, data-cleaning]
domain: hr
ordered: false
hints:
  - Two different things can go wrong, and every timesheet has to be checked for both. Which kind of join still shows a timesheet when nobody in the directory has its number?
  - After that join, a timesheet with no match has NULL in every employee column. A detail that was never filled in can also be an empty string or a few spaces, which is not the same as NULL, so turn all three into one thing before you test them.
  - "COALESCE(TRIM(e.job_title), '') = '' is true for NULL, empty and all-spaces alike, and also when the LEFT JOIN found no employee. To tell the two problems apart, look at e.employee_id."
added: 2026-12-22
---

Copperfern bills clients from its weekly timesheets. Before each billing run, the People team
chases the timesheets that can't be billed because something about the employee is missing.

People type their own employee number on a timesheet, so it can be blank (NULL) or a number nobody
in `employees` has. Billing also needs the employee's `job_title` and `cost_centre`. Either one is
**missing** when it is NULL, empty or only spaces. So a timesheet can have one of two problems:

- `no record`: no row in `employees` has its employee number.
- `incomplete record`: the employee is there, but `job_title`, `cost_centre` or both are missing.

For example, a timesheet for employee 4, whose cost centre is a single space, is an
`incomplete record`; one for employee 88, when the directory has no 88, is `no record`.

List every timesheet with a problem.

| Column | Meaning |
|---|---|
| `timesheet_id` | the timesheet |
| `employee_id` | the employee number as typed on it; blank (NULL) if none was typed |
| `problem` | `no record` or `incomplete record` |

One row per timesheet with a problem, even when both details are missing. Row order doesn't
matter.
