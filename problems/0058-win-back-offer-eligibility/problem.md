---
id: 58
slug: win-back-offer-eligibility
title: Who gets a win-back offer
difficulty: medium
categories: [filtering, nulls, dates]
domain: marketing
ordered: true
hints:
  - Write one condition per rule and join them with AND. Two of the rules need care with NULL, one mixes AND with OR, and one looks at another table.
  - "`last_order_at` has a time of day, so `BETWEEN … AND '2026-04-02'` stops at midnight. AND binds tighter than OR, so the country-or-VIP rule needs its own brackets. If the list holds a NULL `customer_id`, `NOT IN (SELECT customer_id …)` is never true."
  - "Use last_order_at >= '2026-01-02' AND last_order_at < '2026-04-03', (unsubscribed_at IS NULL OR unsubscribed_at >= '2026-07-01'), and NOT EXISTS (SELECT 1 FROM suppression_list s WHERE s.customer_id = c.customer_id)."
added: 2026-12-09
---

Brightfern is sending a **win-back email** to customers who have gone quiet: a discount for
people who used to order but haven't for a while. The report is run **as of the start of
1 July 2026** (`2026-07-01 00:00:00`). Using the `customers` and `suppression_list` tables,
list every customer who meets **all** of these rules:

1. **Lapsed.** Their last order was placed 90 to 180 days before the report date, counting
   calendar days: at any time of day from **2 January 2026 to 2 April 2026, both days
   included**. That is `last_order_at` on or after `2026-01-02 00:00:00` and before
   `2026-04-03 00:00:00`. A customer who has never ordered (`last_order_at` is NULL) is not
   lapsed.
2. **Still subscribed.** `unsubscribed_at` is NULL for a customer who never unsubscribed. The
   data was extracted a few days after the report date, so some unsubscribes are dated
   `2026-07-01 00:00:00` or later; at report time those customers were still subscribed and
   remain eligible. Anyone who unsubscribed before `2026-07-01 00:00:00` is out.
3. **Agreed to marketing.** `marketing_opt_in` must be `true`. It is `false` for customers who
   said no, and NULL for customers who were never asked; neither may be emailed.
4. **In the offer's area.** The offer runs in Great Britain and Ireland: `country` is `GB` or
   `IE` (always upper case). VIP customers (`is_vip` is true) get it **wherever they live**, as
   long as they meet the other rules.
5. **Not suppressed.** `suppression_list` holds customers who must never get marketing email
   (complaints, bounced addresses, legal requests). A customer with **any** row there is out,
   whatever its date. A row's `customer_id` is NULL when the address couldn't be matched to a
   customer; such rows suppress nobody.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `customer_id` | the eligible customer |
| `email` | their email address |

Return one row per eligible customer, ordered by `customer_id` ascending
(`ORDER BY customer_id`).
