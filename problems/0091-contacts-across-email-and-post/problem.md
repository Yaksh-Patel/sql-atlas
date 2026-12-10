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
  - Plain UNION removes duplicate rows. A customer who got two letters on the same day, or an email and a letter on the same day, has two identical (customer, day) rows, and both are contacts.
  - "SELECT customer_id, sent_at::date FROM customer_emails WHERE NOT bounced AND … UNION ALL SELECT recipient_id, posted_on FROM letters WHERE …, then COUNT(*) and MAX(…) per customer."
added: 2026-12-10
---

After complaints about being chased too often, Quillfield Bank's customer-care team is reviewing
how much it contacted each customer in the **third quarter of 2025** (July, August and
September), by email and by post together.

Two systems keep the records, and they don't name things the same way:

- `customer_emails` has one row per email sent: the customer is `customer_id`, and `sent_at` is
  a UTC `timestamp`. `bounced` is true when the email was rejected and never reached the
  customer.
- `letters` has one row per letter posted: the customer is `recipient_id` (a customer id, just
  like `customer_id`), and `posted_on` is a `date`.

A **contact** is every email that did **not** bounce, and every letter. Each one counts
separately: two letters posted to a customer on the same day are two contacts, and so are an
email and a letter on the same day.

The quarter runs from `2025-07-01 00:00:00` up to, but not including, `2025-10-01 00:00:00`: an
email sent late in the evening of 30 September counts, and so does a letter posted on 30
September. An email's **contact day** is the calendar date of its `sent_at`; a letter's is its
`posted_on`.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `customer_id` | the customer |
| `contacts` | the number of contacts in the quarter, emails and letters together |
| `last_contact_on` | the latest contact day in the quarter, as a `date` (`2025-09-30`, not a timestamp) |

Return one row per customer with at least one contact in the quarter, whether they were reached
by email, by post, or both. Customers with no contact in the quarter (including those whose only
emails bounced) get no row. Row order doesn't matter.
