---
id: 45
slug: stock-take-changes
title: Changes between two stock takes
difficulty: medium
categories: [set-ops, joins, data-cleaning, nulls]
domain: healthcare
ordered: false
hints:
  - Get to one row per item on each side first. Clean the code with upper(trim(…)) and add up the item's lines with SUM, grouped by the cleaned code. What should a blank quantity add?
  - A FULL OUTER JOIN of the two totals keeps the items found on only one count; the missing side comes back as NULL. Be careful what you filter on, because p.quantity <> l.quantity is NULL when one side is missing. (EXCEPT in both directions works too.)
  - "COALESCE(SUM(quantity), 0) per cleaned code on each side, then, after the full join: WHERE p.quantity IS DISTINCT FROM l.quantity."
added: 2026-12-06
---

Once a month, someone at Willowbank Health's Harbour Road clinic walks round the supply room
with a clipboard and counts the consumables on every shelf: boxes of gloves, face masks,
dressings, ice packs and so on. Each line of the sheet is typed into a table. The practice
manager wants to compare the latest stock take with the previous one and see what has changed.

The two stock takes are in `previous_count` and `latest_count`, which have the same columns:
one row per line of the sheet, with the `shelf`, the `item_code` and the `quantity` found.

- **Codes are typed by hand.** Two codes are the same item when they match after removing
  spaces at the start and end and ignoring letter case: `' glv-02'` and `'GLV-02 '` are both
  `GLV-02`. Codes have no other differences worth cleaning. Report each code trimmed and in
  capitals.
- **An item can have several lines** in the same stock take: it is kept on more than one
  shelf, or a shelf holds more than one box of it. Every line is a separate count, even when
  two lines look identical, so an item's quantity in a stock take is the **total of all its
  lines**. Shelves don't matter otherwise: an item that moved shelf with the same total is
  unchanged.
- **A blank quantity** (`quantity` is NULL) means the counter found none; treat it as `0`.
  The line still puts the item on that stock take.

An item is **on** a stock take when it has at least one line there, whatever the quantity.
Compare the two stock takes item by item and label each difference:

| `status` | When |
|---|---|
| `added` | the item is on the latest stock take but not the previous one |
| `removed` | the item is on the previous stock take but not the latest one |
| `changed` | the item is on both, and its totals differ |

An item on both with the same total is unchanged and left out. So an item counted as `0` last
time and missing now is `removed`, while an item left blank last time and counted as `0` now
is unchanged.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `item_code` | the cleaned code (text, trimmed, in capitals) |
| `status` | `added`, `removed` or `changed`, in lower case |
| `previous_quantity` | the item's total on the previous stock take (blank lines count as 0); NULL when the item is `added` |
| `current_quantity` | the item's total on the latest stock take (blank lines count as 0); NULL when the item is `removed` |

Return one row per added, removed or changed item. Row order doesn't matter.
