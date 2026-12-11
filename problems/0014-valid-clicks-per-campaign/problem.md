---
id: 14
slug: valid-clicks-per-campaign
title: Valid clicks per campaign
difficulty: easy
categories: [joins, nulls]
domain: marketing
ordered: false
hints:
  - Every campaign must appear, even one nobody clicked, so start from `campaigns` and keep campaigns that have no matching clicks.
  - A filter on the clicks that runs after the tables are combined also throws away the empty rows kept for unclicked campaigns, and a campaign clicked only by bots has no empty row to keep. Apply the bot rule while matching clicks to campaigns.
  - "LEFT JOIN clicks k ON k.campaign_id = c.campaign_id AND NOT k.is_bot, then COUNT(k.click_id): COUNT(*) would count the empty row as 1."
added: 2026-12-06
---

Brightfern's marketing team is reviewing which campaigns bring real visitors to the shop. The ad
platform flags clicks it believes came from automated traffic (`is_bot` is true); those don't
count.

For **every campaign** in `campaigns`, report how many valid clicks (`is_bot` false) it has
received. Campaign names can repeat when a campaign is re-run, so each `campaign_id` is its own
campaign. For example, a campaign with 3 clicks, one of them flagged as a bot, has 2 valid
clicks; a campaign clicked only by bots, or never clicked, has 0.

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign |
| `name` | its name |
| `clicks` | number of valid clicks on it; 0 when there are none, never blank (NULL) |

Exactly one row per campaign. Row order doesn't matter.
