---
id: 76
slug: over-budget-three-days-running
title: Campaigns over budget three days running
difficulty: medium
categories: [gaps-islands, window-functions, dates]
domain: marketing
ordered: true
hints:
  - The ad platform bills a campaign several times a day, so the charges have to be added up into one total per campaign per calendar date before you can compare anything with the daily cap.
  - Keep only the days over the cap. Within a run of consecutive dates, the date minus the day's position in the campaign's list of over-budget days (1, 2, 3…) is the same for every day of the run; a missing date makes it jump.
  - "spend_day - ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day)::int gives that run key. Group by campaign and key, and keep the groups with COUNT(*) >= 3."
added: 2026-12-10
---

Brightfern's marketing team sets a **daily cap** on most ad campaigns. The ad platform doesn't
enforce it: it keeps serving ads and bills the shop several times a day, one row in `ad_charges`
per charge. Finance wants to find every stretch where a campaign went over its cap **three or more
days running**, to claw the overspend back from the agency.

- A campaign's **spend on a day** is the sum of its charges whose `charged_at` falls on that
  calendar date (timestamps are UTC; a charge at `00:00:00` belongs to the day that midnight
  starts).
- A day is **over budget** when that spend is **strictly greater** than the campaign's
  `daily_cap`. Spending exactly the cap is not over. A campaign whose `daily_cap` is NULL has no
  cap and is never over budget.
- A **run** is a stretch of consecutive calendar dates on which the same campaign was over budget
  every day. Any date that isn't over budget ends the run, and that includes a date with no
  charges at all (its spend is 0).
- Report every run of **3 days or more**, as a whole: a 5-day run is one row, not three
  overlapping 3-day windows. A campaign can have several runs.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign |
| `first_day` | the first date of the run (a `date`) |
| `last_day` | the last date of the run (a `date`) |
| `days` | the number of days in the run (an integer) |
| `overspend` | the total spent above the cap over the run: the sum, over its days, of the day's spend minus `daily_cap` (exact, no rounding needed) |

Return one row per run of 3 or more days; if there are none, the result is empty. Order the rows
by `campaign_id`, then `first_day` (`ORDER BY campaign_id, first_day`).
