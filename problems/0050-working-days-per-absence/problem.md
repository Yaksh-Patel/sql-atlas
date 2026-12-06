---
id: 50
slug: working-days-per-absence
title: Working days in each absence
difficulty: medium
categories: [dates, aggregation, anti-joins]
domain: hr
ordered: false
hints:
  - Turn each absence into its individual days with generate_series, then count only the days that are working days. An absence with no working days still needs a row with 0.
  - EXTRACT(ISODOW …) numbers Monday 1 to Sunday 7; EXTRACT(DOW …) numbers Sunday 0 to Saturday 6. For holidays, ask "is this day in the table?" (NOT EXISTS) rather than subtracting a count, so a weekend holiday or a date listed twice can't take off an extra day.
  - "A correlated count per absence: SELECT COUNT(*) FROM generate_series(a.starts_on, a.ends_on, interval '1 day') AS g(day) WHERE EXTRACT(ISODOW FROM g.day) < 6 AND NOT EXISTS (… holiday on g.day::date)."
added: 2026-12-06
---

Copperfern's payroll team needs to know how many **working days** each absence took out of
someone's working week, so leave balances and sick pay are charged correctly.

Each row of `absences` is one period away from work. `starts_on` is the first day away and
`ends_on` is the last day away: **both days are part of the absence**, so an absence that starts
and ends on the same day is one day long. `ends_on` is never before `starts_on`. Every kind of
absence (`annual`, `sick`, `parental`, `unpaid`) is counted the same way.

`public_holidays` is the company's closure calendar, put together from the England and Wales
list and the Scotland list. Copperfern closes on **every date in the table**, in every office,
whichever region the row belongs to. A date that is on both lists appears **twice** (once per
region); it is still a single day off. A holiday that falls on a weekend is listed on its real
date, usually with a weekday "substitute day" listed as well.

A day is a **working day** when it is Monday to Friday **and** its date is not in
`public_holidays`. Saturdays and Sundays are never working days, so a holiday on a weekend
takes nothing extra off.

For example, an absence from Thursday 21 December 2023 to Wednesday 27 December 2023, with
25 and 26 December in the holiday table, has **3** working days: the 21st, the 22nd and the
27th.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `absence_id` | the absence |
| `employee_id` | the employee who was away |
| `working_days` | the number of working days from `starts_on` to `ends_on`, both included, as a whole number (`0` if there are none) |

Return one row for **every** absence, including those with 0 working days (an absence recorded
over a weekend, say). Row order doesn't matter.
