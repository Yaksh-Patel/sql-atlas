## Approach

The two tables describe the same thing, a contact, with different column names and types. Turn
each into the same two columns and stack them with `UNION ALL`, then aggregate once:

```sql
SELECT customer_id, sent_at::date AS contact_on FROM customer_emails WHERE NOT bounced AND …
UNION ALL
SELECT recipient_id, posted_on FROM letters WHERE …
```

Set operations match columns by **position**, not by name, so `recipient_id` lines up under
`customer_id` without a rename; the result takes its column names from the first `SELECT`. Each
branch keeps its own `WHERE`, because each table has its own rules (bounces only exist for
email). Grouping the stacked list by `customer_id` gives `COUNT(*)` contacts and the latest
`contact_on`, and a customer present in only one table still gets a row, since stacking never
needs a match.

The `::date` on `sent_at` does two jobs: it gives the contact day the statement asks for, and it
keeps the stacked column a `date`. Without it, Postgres unifies `timestamp` and `date` as
`timestamp`, and the answer prints `2025-09-30 21:40:00`.

## Common mistakes

- **`UNION` instead of `UNION ALL`.** `UNION` removes duplicate rows, and after the columns have
  been reduced to (customer, day), two letters on the same day, two emails on the same day, or an
  email and a letter on the same day look identical, so the count comes out low. Plain `UNION`
  would only be safe if every row stayed unique, for example by carrying the channel and the
  email or letter id.
- **Joining the tables instead of stacking them.** `emails JOIN letters ON …customer` keeps only
  customers reached by both channels, and without `DISTINCT` it multiplies each customer's emails
  by their letters.
- **Counting bounced emails.** They never reached anyone.
- **`sent_at BETWEEN '2025-07-01' AND '2025-09-30'`.** The upper bound is midnight at the start of
  30 September, so that day's emails are lost. On `posted_on`, a `date`, `BETWEEN` is fine; a
  half-open range works for both.

## In an interview

Say why you chose `UNION ALL`: it's both correct here and cheaper, since `UNION` has to sort or
hash the whole result to remove duplicates. "Use `UNION` unless you want duplicates" is the wrong
rule; the right one is to use `UNION ALL` unless you have a reason to remove duplicates.
