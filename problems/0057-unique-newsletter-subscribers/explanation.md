## Approach

Two steps, in this order: clean the addresses, then keep each subscriber's first signup.

The cleaning is one expression. `btrim` removes the padding, `lower` folds the case, and the
regular expression removes the tag:

```sql
regexp_replace(lower(btrim(email)), '\+[^@]*@', '@')
```

`\+` is a literal plus (a bare `+` means "one or more" in a pattern), `[^@]*` is anything that
isn't an `@`, and the final `@` anchors the match at the end of the local part, so it can never
reach the domain. The match is replaced with the `@` it consumed. `WHERE btrim(email) <> ''`
drops empty and all-space emails, and NULLs too, because `NULL <> ''` is not true.

Then keep one row per clean address. `DISTINCT ON (subscriber)` keeps the first row of each
group in the `ORDER BY`, so sorting by `subscriber, signed_up_at, signup_id` keeps the earliest
signup with the pinned tie-break. Counting the rows left per source is the answer.

The alternatives use `split_part` (local part up to the first `+`, then `'@'`, then the domain)
with `ROW_NUMBER() … WHERE rn = 1`, or `position` with a `NOT EXISTS` that looks for an earlier
signup by comparing `(signed_up_at, signup_id)` pairs.

## Common mistakes

- **No `lower` or no `trim`.** `Ana@…` and `ana@…`, or `' tom@…'` and `'tom@…'`, stay two keys,
  so one person counts twice. `COUNT(DISTINCT email)` on the raw column has this problem and the
  next two as well.
- **`regexp_replace(email, '\+.*', '')`.** `.*` runs to the end of the string, so
  `ana+deals@leafmail.example` becomes `ana`: it no longer matches `ana@leafmail.example`, and
  it does match `ana+news@inbox.example`, a different person.
- **Counting a subscriber under every source.** `COUNT(DISTINCT subscriber) … GROUP BY source`
  answers "how many people used each form", not "which form brought each person in".
- **Blank emails.** Filtering only `email IS NOT NULL` lets `''` and `'   '` through; they all
  clean to `''`, which then counts as a subscriber.
- **Joining back on `MIN(signed_up_at)`.** When two signups share the earliest timestamp, both
  match the join and the subscriber is credited to both sources. A tie-break needs a second sort
  key, which `DISTINCT ON` or `ROW_NUMBER` take directly.

## In an interview

Say which rules you apply and which you don't. Some mail providers ignore dots in the local part
and others don't, and the `+tag` convention isn't universal, so how far to normalise is a
business decision. Also mention that "first touch" is one attribution choice; "every touch" (a
person counts under each form) answers a different question.
