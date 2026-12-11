---
id: 58
slug: win-back-offer-eligibility
title: Who gets a win-back offer
difficulty: medium
categories: [filtering, nulls, dates]
domain: marketing
ordered: true
hints:
  - "Write one condition per rule; all of them must hold. Two of the rules need care with NULL, one mixes 'and' with 'or', and one looks at another table."
  - "`last_order_at` has a time of day, so a range that ends at midnight on 2 April misses that day. 'And' binds tighter than 'or', so the area rule needs its own brackets. If the list holds a NULL `customer_id`, an 'is not in the list' test is never true for anyone."
  - "last_order_at >= '2026-01-02' AND last_order_at < '2026-04-03', (unsubscribed_at IS NULL OR unsubscribed_at >= '2026-07-01'), and NOT EXISTS (SELECT 1 FROM suppression_list s WHERE s.customer_id = c.customer_id)."
added: 2026-12-09
---

Brightfern is emailing a win-back discount to customers who used to order but have gone quiet.
The list is drawn up as of 00:00 on 1 July 2026, from `customers` and `suppression_list`.

A customer gets the offer only if **all** of these hold:

1. **Lapsed:** their last order was placed at any time from 00:00 on 2 January 2026 up to, but
   not including, 00:00 on 3 April 2026 (90 to 180 calendar days before the report). A customer
   who has never ordered is not lapsed.
2. **Still subscribed:** they never unsubscribed, or `unsubscribed_at` is 00:00 on 1 July 2026
   or later (the data was extracted a few days after the report date).
3. **Agreed to marketing:** `marketing_opt_in` is `true`. NULL means they were never asked,
   which isn't agreement.
4. **In the offer's area:** `country` is `GB` or `IE`; VIPs (`is_vip`) qualify in any country.
5. **Not suppressed:** they have no row in `suppression_list`, whatever its date. Rows with a
   NULL `customer_id` couldn't be matched to anyone and suppress nobody.

For example, a VIP in `DE` who last ordered at 16:45 on 2 April 2026, opted in, and unsubscribed
on 3 July gets the offer, unless they have a suppression row. The same customer without VIP
status doesn't.

| Column | Meaning |
|---|---|
| `customer_id` | the eligible customer |
| `email` | their email address |

One row per eligible customer. Order by `customer_id`, lowest first.
