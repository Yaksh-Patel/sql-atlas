---
id: 14
slug: valid-clicks-per-campaign
title: Valid clicks per campaign
difficulty: easy
categories: [joins, nulls]
domain: marketing
ordered: false
hints:
  - Every campaign must appear, even one nobody clicked. Which join keeps all rows of one table?
  - A condition on the clicks table in WHERE runs after the join, and throws away the rows the outer join added. Where else can it go?
  - COUNT(*) counts the NULL-filled row a LEFT JOIN adds for a campaign with no match; COUNT(k.click_id) does not.
added: 2026-12-06
---

Brightfern's marketing team is reviewing which campaigns bring real visitors to the shop. The ad
platform flags clicks it believes came from automated traffic (`is_bot = true`); those don't
count.

For **every campaign** in `campaigns`, report how many valid clicks (clicks with
`is_bot = false`) it has received. A campaign with no valid clicks, because nobody clicked it or
because all of its clicks were bots, must still appear, with `0`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `campaign_id` | the campaign |
| `name` | the campaign's name |
| `clicks` | number of valid clicks on the campaign; `0` when there are none, never NULL |

Return exactly one row per campaign. Names can repeat (a re-run campaign keeps its old name),
so treat each `campaign_id` as its own campaign. Row order doesn't matter.
