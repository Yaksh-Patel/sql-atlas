---
id: 94
slug: click-through-rate-per-campaign
title: Click-through rate per campaign
difficulty: easy
categories: [aggregation, nulls, joins]
domain: marketing
ordered: false
hints:
  - Work out each campaign's rate once, from its two totals.
  - Postgres divides whole numbers as whole numbers (140 over 10,000 gives 0). Campaigns with no rows still need a row, so start from `campaigns`.
  - "ROUND(100.0 * SUM(s.clicks) / NULLIF(SUM(s.impressions), 0), 2): NULLIF turns a zero total into NULL, so the division gives NULL instead of an error."
added: 2026-12-10
---

Brightfern's marketing team compares campaigns by **click-through rate** (CTR): the share of ad
views that ended in a click.

`daily_ad_stats` has one row per campaign per day: that day's `impressions` (times shown) and
`clicks`. A paused day can have a row with 0 and 0. A campaign that never went live has no rows.

A campaign's CTR covers all its days together: its total clicks over its total impressions, as a
percentage. For example, a day with 100 clicks from 5,000 impressions and a day with 10 clicks
from 100 impressions make 110 clicks over 5,100 impressions, a CTR of 2.16.

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign (names can repeat, so each id is its own row) |
| `name` | its name |
| `impressions` | total impressions; 0 if it has no rows |
| `clicks` | total clicks; 0 if it has no rows |
| `ctr_pct` | CTR, rounded to 2 decimal places; blank (NULL) if it was never shown (no rows, or only days with 0 impressions). Shown but never clicked is 0. |

One row per campaign in `campaigns`. Row order doesn't matter.
