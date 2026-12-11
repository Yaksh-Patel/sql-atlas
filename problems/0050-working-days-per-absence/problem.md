---
id: 50
slug: working-days-per-absence
title: Working days in each absence
difficulty: medium
categories: [dates, aggregation, anti-joins]
domain: hr
ordered: false
hints:
  - Turn each absence into its individual days with a date series, then count only the days that are working days. An absence with no working days still needs a row with 0.
  - Postgres has two day-of-week numberings, the ISO one (Monday 1 to Sunday 7) and the plain one (Sunday 0 to Saturday 6). For holidays, ask "is this date in the table?" rather than subtracting a count, so a weekend holiday or a date listed twice can't take off an extra day.
  - "`(SELECT COUNT(*) FROM generate_series(a.starts_on, a.ends_on, interval '1 day') AS g(day) WHERE EXTRACT(ISODOW FROM g.day) < 6 AND NOT EXISTS (… holiday on g.day::date))` for each absence."
added: 2026-12-06
---

Copperfern's payroll team needs to know how many **working days** each absence took out of
someone's working week, so leave balances and sick pay are charged correctly.

Each row of `absences` is one period away from work, from `starts_on` to `ends_on`, **both days
included**: an absence that starts and ends on the same day is one day long. Every `kind` of
absence counts the same way.

`public_holidays` is the company's closure calendar, merged from two regional lists. Copperfern
closes on every date in it, whatever the `region`. A date on both lists appears twice but is
still one day off. A holiday that falls on a weekend is listed on its real date, often with a
weekday substitute day listed as well.

A **working day** is a Monday to Friday whose date is not in `public_holidays`. For example, an
absence from Thursday 21 December 2023 to Wednesday 27 December 2023, with 25 and 26 December in
the holiday table, has 3 working days: the 21st, the 22nd and the 27th.

| Column | Meaning |
|---|---|
| `absence_id` | the absence |
| `employee_id` | the employee who was away |
| `working_days` | its number of working days, a whole number (0 if there are none) |

One row for every absence, including absences with no working days. Row order doesn't matter.
