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

Once a month, someone at Willowbank Health's Harbour Road clinic counts the consumables in the
supply room (gloves, masks, dressings and so on) and types each line of the sheet into a table.
The practice manager wants to see what changed between the previous stock take and the latest.

`previous_count` and `latest_count` have the same columns: one row per line of the sheet.

- **Codes are typed by hand.** Two codes are the same item when they match after removing spaces
  at either end and ignoring letter case: `' glv-02'` and `'GLV-02 '` are both `GLV-02`.
- **An item can have several lines** in one stock take (several shelves, or several boxes). Its
  quantity is the total of all its lines, even two lines that look identical. Shelves don't
  matter otherwise.
- **A blank quantity** (NULL) means none were found. It counts as 0, and the line still puts the
  item on that stock take.

Compare the two stock takes item by item and label each difference:

| `status` | When |
|---|---|
| `added` | the item has lines on the latest stock take but not on the previous one |
| `removed` | the item has lines on the previous stock take but not on the latest one |
| `changed` | the item is on both, with different totals |

An item on both with the same total is left out. For example, `DRS-31` counted as 40 and 15 on
two shelves last time and as 55 now is unchanged; `TAP-81` counted as 4 last time and as 4 and 5
now is `changed`, from 4 to 9; `ICE-70` counted as 6 last time and left blank now is `changed`,
from 6 to 0.

| Column | Meaning |
|---|---|
| `item_code` | the code, trimmed and in capitals |
| `status` | `added`, `removed` or `changed` |
| `previous_quantity` | its total on the previous stock take; blank (NULL) when `added` |
| `current_quantity` | its total on the latest stock take; blank (NULL) when `removed` |

One row per added, removed or changed item. Row order doesn't matter.
