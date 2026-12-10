---
id: 94
slug: click-through-rate-per-campaign
title: Click-through rate per campaign
difficulty: easy
categories: [aggregation, nulls, joins]
domain: marketing
ordered: false
hints:
  - A campaign's rate is its total clicks over its total impressions, worked out once from the two sums. Don't work out a rate for each day and then average them.
  - "`impressions` and `clicks` are whole numbers, and Postgres divides whole numbers in whole numbers: 140 / 10000 is 0. Start from `campaigns` with a LEFT JOIN so campaigns with no rows stay in."
  - "ROUND(100.0 * SUM(s.clicks) / NULLIF(SUM(s.impressions), 0), 2): NULLIF turns a zero total into NULL, and dividing by NULL gives NULL instead of an error."
added: 2026-12-10
---

Brightfern's marketing team compares campaigns by their **click-through rate** (CTR): the share
of the times an ad was shown that ended in a click.

The ad platform reports one row per campaign per day in `daily_ad_stats`: how many times the
campaign's ads were shown that day (`impressions`) and how many times they were clicked
(`clicks`). Both are whole numbers, never NULL. A paused day can still have a row, with 0
impressions and 0 clicks. A campaign that never went live has no rows at all.

A campaign's CTR is worked out over **all of its days together**: its total clicks divided by its
total impressions, as a percentage. It is **not** the average of the daily rates: a day with
200 impressions must count for less than a day with 90,000. For example, 275 clicks over 15,500
impressions is a CTR of `1.77`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign |
| `name` | its name (names can repeat when a campaign is re-run, so each `campaign_id` is its own row) |
| `impressions` | its total impressions; `0` when it has no rows |
| `clicks` | its total clicks; `0` when it has no rows |
| `ctr_pct` | `100 × clicks / impressions`, rounded to 2 decimal places with `ROUND(…, 2)`; **NULL** when the campaign has no impressions at all (no rows, or only days with 0 impressions) |

A campaign that had impressions but no clicks has a CTR of `0.00`; only a campaign that was
never shown has a NULL one. Return one row per campaign in `campaigns`. Row order doesn't
matter.
