## Approach

There are two questions per member. "Posted in October" is an ordinary join to the October
posts, and it also gives the count. "Posted nothing in November" is about a row that does not
exist, which is an anti-join: `LEFT JOIN` the November posts and keep the members for whom no
November row was found.

```sql
LEFT JOIN posts n
  ON n.user_id = u.user_id
 AND n.posted_at >= '2025-11-01'
 AND n.posted_at <  '2025-12-01'
WHERE n.post_id IS NULL
```

Where the November test sits is the whole point. In `ON`, it decides which posts may join: a
member with no November post gets one row with `n` all NULL, and `n.post_id IS NULL` keeps it.
Members with a November post get real rows, which `IS NULL` throws out. Since the members left
have no November rows, the join does not multiply anything, and `COUNT(*)` counts their
October posts.

Write each month as a half-open range: from the first of the month, up to but not including the
first of the next. That covers the last day to its final second and never needs to know how many
days a month has. `NOT EXISTS (… November …)` is an equally good anti-join, and so is one pass
over all posts with `COUNT(*) FILTER (…)` per month and a `HAVING` that wants October above 0
and November at 0.

## Common mistakes

- **The November filter in `WHERE`.** `WHERE` runs after the join. For a member with no November
  post, `n.posted_at` is NULL on the row the `LEFT JOIN` kept, so `n.posted_at >= '2025-11-01'`
  is not true and the row is dropped. Only members with November posts are left, and `n.post_id
  IS NULL` then drops them too: the answer is empty. Conditions on the right-hand table of an
  anti-join belong in `ON`.
- **`BETWEEN '2025-10-01' AND '2025-10-31'`.** On a timestamp, `'2025-10-31'` means midnight at
  the start of the 31st, so almost all of the last day is missed: October posts made later that
  day don't count, and neither do November posts on the 30th, which wrongly puts those members
  on the list.
- **Checking only the month number.** `EXTRACT(MONTH FROM posted_at) = 11` also matches November
  2023 and 2024, so a member who posted a year ago is ruled out, and old October posts are added
  to the count.
- **"Nothing since October".** `posted_at >= '2025-11-01'` with no upper end also rules out
  members who skipped November and came back in December. They went quiet in November too.
- **Forgetting deactivated accounts.** They stopped posting for an obvious reason, and they
  can't be emailed.

## In an interview

Name the pattern when you see "did X and not Y": "that's an anti-join". Then say which form you
will use. `NOT EXISTS` is the safest to write, because the condition can't drift into `WHERE`.
If you use `LEFT JOIN … IS NULL`, say out loud that every condition on the right-hand table goes
in `ON`.
