---
id: 91
slug: contacts-across-email-and-post
title: Contacts per customer across email and post
difficulty: easy
categories: [set-ops, aggregation, dates]
domain: finance
ordered: false
hints:
  - Stack the two tables into one list of contacts, one row per email or letter, with the same two columns from each side (customer and day), and then group that list by customer. The columns don't share names, but stacking matches them by position.
  - The plain way of stacking two queries removes duplicate rows. A customer who got two letters on the same day, or an email and a letter on the same day, has two identical (customer, day) rows, and both are contacts. Turn the email time into a date too, or the stacked column becomes a timestamp.
  - "SELECT customer_id, sent_at::date FROM customer_emails WHERE NOT bounced AND … UNION ALL SELECT recipient_id, posted_on FROM letters WHERE …"
added: 2026-12-10
---

After complaints about being chased too often, Quillfield Bank's customer-care team is reviewing
how often it contacted each customer in the third quarter of 2025, by email and by post together.

- `customer_emails` has one row per email sent; `bounced` is true when the email never reached the
  customer.
- `letters` has one row per letter posted. Its `recipient_id` is a customer id, like
  `customer_id`.

A **contact** is every email that didn't bounce, and every letter, each counted on its own. Its
**contact day** is the calendar date of `sent_at`, or the `posted_on` date. The quarter runs from
00:00 on 1 July 2025 up to, but not including, 00:00 on 1 October 2025.

For each customer, count their contacts in the quarter and find the latest contact day. For
example, a customer emailed at 20:15 on 30 September 2025 and posted two letters that same day
has 3 contacts that day, and their last contact day is 2025-09-30.

| Column | Meaning |
|---|---|
| `customer_id` | the customer |
| `contacts` | their contacts in the quarter, emails and letters together |
| `last_contact_on` | their latest contact day in the quarter, as a date, not a timestamp |

One row per customer with at least one contact in the quarter, by either channel. Row order
doesn't matter.
