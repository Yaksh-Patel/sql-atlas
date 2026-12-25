---
id: 122
slug: buy-it-again-favourites
title: Buy it again, the top three and how many more
difficulty: medium
categories: [having, aggregation, strings, ranking]
domain: e-commerce
ordered: true
hints:
  - "There are two levels here. Decide first, for each customer and product together, whether it is a repeat buy; only then bring the surviving products together into one line per customer."
  - "Number each customer's repeat buys from the highest spend down before you join any names. The names need only the first three places, but the count and the total need every repeat buy, so don't throw the rest away."
  - "STRING_AGG(name, ', ' ORDER BY place) FILTER (WHERE place <= 3) keeps every row in the group, so COUNT(*) - 3 and SUM(spend) beside it still cover all the repeat buys."
added: 2026-12-25
---

Lantern & Loom's "Buy it again" email greets each customer with one line naming the products they
keep coming back for. The line has room for three names, then says how many more there are.

A product is a customer's **repeat buy** when at least two of their different `delivered` orders
include it. Two orders on the same day are still two orders. An order can list the same product on
more than one line (a quantity split in two), and that is still one order. Orders with any other
`status` count for nothing.

The customer's **spend** on a repeat buy adds up `quantity` times `unit_price` over all its lines
in their delivered orders. Repeat buys are placed by spend, highest first; equal spend goes to the
lower `product_id`.

For example, a customer whose repeat buys are Oak tray (90.00), Wool throw (72.00), Brass hook
(40.00), Linen napkin (22.00) and Gift tag (6.00) gets the line
`Oak tray, Wool throw, Brass hook + 2 more` and a repeat spend of 230.00.

| Column | Meaning |
|---|---|
| `customer_id` | the customer |
| `favourites` | the names of their first three repeat buys, in place order, with a comma and a space between names; with more than three, followed by ` + N more`, where N is how many aren't named |
| `repeat_spend` | their spend on all their repeat buys, named or not |

One row per customer with at least one repeat buy; with three or fewer, the line is just the names.
Order by `repeat_spend`, highest first, then by `customer_id`, lowest first.
