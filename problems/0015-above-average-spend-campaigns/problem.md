---
id: 15
slug: above-average-spend-campaigns
title: Campaigns that outspent the average
difficulty: easy
categories: [subqueries, filtering]
domain: marketing
ordered: true
hints:
  - Work out the 2025 average on its own first. A query in parentheses that returns one value can be compared against like a constant.
  - The year rule applies twice, once to the campaigns you list and once to the campaigns you average. The average function already skips blank spend, so don't turn it into 0.
  - "spend > (SELECT AVG(spend) FROM campaigns WHERE start_date >= DATE '2025-01-01' AND start_date < DATE '2026-01-01'), with the same year rule on the outer query."
added: 2026-12-06
---

Brightfern's finance partner is reviewing last year's marketing costs and wants to see which 2025
campaigns cost more than a typical 2025 campaign.

A campaign **is in 2025** when its `start_date` is from 1 January to 31 December 2025, both days
included. Its cost is `spend`, which is NULL when no invoice has arrived yet; such a campaign is
not part of the average and never in the result.

The **average** is the mean `spend` of the 2025 campaigns that have a spend. Return every 2025
campaign whose spend is strictly greater than that average. For example, if the billed 2025
campaigns spent 1,000, 2,000 and 3,000, the average is 2,000, and only the 3,000 campaign is
returned. A lone billed 2025 campaign equals its own average, so it is not returned.

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign |
| `name` | its name |
| `spend` | its spend |

One row per campaign above the average. Order by `spend`, highest first, then by `campaign_id`,
lowest first.
