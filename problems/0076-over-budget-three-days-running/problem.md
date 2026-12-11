---
id: 76
slug: over-budget-three-days-running
title: Campaigns over budget three days running
difficulty: medium
categories: [gaps-islands, window-functions, dates]
domain: marketing
ordered: true
hints:
  - "The ad platform bills a campaign several times a day, so the charges have to be added up into one total per campaign per calendar date before you can compare anything with the daily cap."
  - "Keep only the days over the cap. Within a run of consecutive dates, the date minus the day's position in the campaign's list of over-budget days (1, 2, 3 and so on) is the same for every day of the run; a missing date makes it jump."
  - "spend_day - ROW_NUMBER() OVER (PARTITION BY campaign_id ORDER BY spend_day)::int gives that run key. Group by campaign and key, and keep the groups with COUNT(*) >= 3."
added: 2026-12-10
---

Brightfern's marketing team sets a daily cap on most ad campaigns, but the ad platform doesn't
enforce it: it keeps serving ads and bills the shop several times a day. Finance wants every
stretch where a campaign went over its cap three or more days running, to claw the overspend
back from the agency.

A campaign's **spend on a day** is the sum of its charges on that calendar date (UTC; a charge
at 00:00:00 belongs to the day that midnight starts). A day is **over budget** when that spend is
strictly more than `daily_cap`. A campaign with no cap (blank `daily_cap`) is never over budget.

A **run** is a stretch of consecutive calendar dates on which the campaign was over budget every
day. Any date that isn't over budget ends it, including a date with no charges at all. Report
every run of 3 or more days as one row; a campaign can have several.

For example, with a cap of 100.00: spends of 120.00 (two charges of 70.00 and 50.00), 130.00 and
105.00 on 1 to 3 June, then exactly 100.00 on 4 June, make one run from 1 to 3 June with an
overspend of 55.00.

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign |
| `first_day` | the first date of the run, as a date |
| `last_day` | the last date of the run, as a date |
| `days` | how many days the run lasted |
| `overspend` | the sum over its days of the day's spend minus `daily_cap` |

One row per run of 3 or more days; if there are none, no rows. Order by `campaign_id`, then by
`first_day`, both earliest or lowest first.
