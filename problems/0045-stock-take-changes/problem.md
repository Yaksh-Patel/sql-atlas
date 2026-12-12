---
id: 45
slug: stock-take-changes
title: Changes between two stock takes
difficulty: medium
categories: [set-ops, joins, data-cleaning, nulls]
domain: healthcare
ordered: false
hints:
  - Get to one row per item on each side first. Clean the code (trimmed, in capitals) and add up the item's lines, grouped by the cleaned code. What should a blank quantity add?
  - A full outer join of the two sets of totals keeps the items found on only one count, with NULLs on the missing side. Be careful what you filter on, because "not equal" between a number and a NULL is NULL, not true. (Set differences in both directions work too.)
  - "`COALESCE(SUM(quantity), 0)` per `upper(trim(item_code))` on each side, then, after the full join, `WHERE p.quantity IS DISTINCT FROM l.quantity`."
added: 2026-12-06
---

Willowbank Health's Harbour Road clinic counts the consumables in its supply room once a month
and types each line of the count sheet into a table. The practice manager wants to see what
changed between the previous stock take and the latest.

`previous_count` and `latest_count` have one row per line of the sheet.

- **Codes are typed by hand.** Two codes are the same item when they match after removing spaces
  at either end and ignoring letter case: `' glv-02'` and `'GLV-02 '` are both `GLV-02`.
- An item's quantity is the **total of all its lines** on that stock take, even two lines that
  look identical, whatever their shelf.
- A **blank quantity** (NULL) counts as 0, and the line still puts the item on that stock take.

An item on both stock takes with the same total is left out. For example, `DRS-31` counted as 40
and 15 last time and as 55 now is unchanged; `TAP-81` counted as 4 last time and as 4 and 5 now
is `changed`, from 4 to 9; `ICE-70` counted as 6 last time and left blank now is `changed`, from
6 to 0.

| Column | Meaning |
|---|---|
| `item_code` | the code, trimmed and in capitals |
| `status` | `added` (on the latest stock take only), `removed` (on the previous one only) or `changed` (on both, with different totals) |
| `previous_quantity` | its total on the previous stock take; blank (NULL) when `added` |
| `current_quantity` | its total on the latest stock take; blank (NULL) when `removed` |

One row per added, removed or changed item. Row order doesn't matter.
