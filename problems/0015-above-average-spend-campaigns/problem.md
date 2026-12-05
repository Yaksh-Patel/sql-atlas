---
id: 15
slug: above-average-spend-campaigns
title: Campaigns that outspent the average
difficulty: easy
categories: [subqueries, filtering]
domain: marketing
ordered: true
hints:
  - Work out the 2025 average on its own first. A query inside parentheses that returns one value can be compared against like a constant.
  - The year filter has to apply twice, once to the campaigns you list and once to the campaigns you average. AVG already ignores NULL spend.
  - WHERE <in 2025> AND spend > (SELECT AVG(spend) FROM campaigns WHERE <in 2025>)
added: 2026-12-06
---

Brightfern's finance partner is reviewing last year's marketing costs and wants to see which
2025 campaigns cost more than a typical 2025 campaign.

A campaign **is in 2025** when its `start_date` falls in calendar year 2025, from 1 January to
31 December inclusive. Its cost is `spend`, which is NULL when no invoice has arrived yet; a
campaign with NULL spend is ignored entirely (not part of the average, and never in the result).

The **average** is the mean `spend` per campaign over the 2025 campaigns that have a spend.
Return every 2025 campaign whose spend is **strictly greater** than that average. A campaign
exactly at the average is not above it.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign |
| `name` | the campaign's name |
| `spend` | the campaign's spend |

Sort by `spend` from highest to lowest, then by `campaign_id` ascending for equal spend
(`ORDER BY spend DESC, campaign_id`).
