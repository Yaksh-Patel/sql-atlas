## Approach

Do the cleaning in one place, then the deduplication is a standard "first row per group".

The matching key is the email with the spaces trimmed and the case folded. `NULLIF(…, '')` turns
an email that was empty or only spaces into NULL, so all three kinds of missing email look the
same and one filter removes them:

```sql
NULLIF(LOWER(TRIM(email)), '') AS email_key
...
WHERE email_key IS NOT NULL
```

That filter matters. `PARTITION BY` and `GROUP BY` treat NULLs as equal, so without it every
applicant with no email would land in one group and be merged into a stranger.

Each optional field counts as filled when something is left after trimming, the same
`NULLIF(TRIM(x), '') IS NOT NULL` test cast to `int` and added up for the three fields.

Then one window, ordered by the survivor rule, does the rest:

```sql
WINDOW w AS (PARTITION BY email_key ORDER BY filled DESC, created_at, applicant_id)
```

`applicant_id` is unique, so the order inside each group is total: no ties, and the same answer
whatever order the rows are stored in. `FIRST_VALUE(applicant_id) OVER w` gives every record its
group's survivor, and keeping `ROW_NUMBER() OVER w > 1` leaves exactly the records to remove. A
person with one record has only row 1, so they drop out without a separate `HAVING COUNT(*) > 1`.

The alternatives pick each survivor with `DISTINCT ON (email_key)` under the same `ORDER BY`
and join the other records to it, or find the survivor as the record that no other record in
its group beats, comparing `(-filled, created_at, applicant_id)` as a row value.

## Common mistakes

- **Matching the raw email.** Without `TRIM` and `LOWER`, a stray space or a capital letter
  makes the same person look like two, and their records are never merged.
- **Grouping the missing emails.** `PARTITION BY LOWER(TRIM(email))` puts every NULL email in
  one group and every empty or blank one in another, so unrelated applicants are merged.
- **Keeping the lowest id.** "Keep the first record" is the habit, but here the record with the
  most detail wins, and it is often a later one.
- **A partial tie-break.** `ORDER BY filled DESC, created_at` leaves records from one import
  batch tied; `ROW_NUMBER` then picks one by the order rows happen to be read, so the answer can
  change from run to run. End the order on the unique id.
- **`IS NOT NULL` as "filled".** An empty phone or an all-spaces link is not NULL, so it counts,
  and a record full of blanks can beat one with real details.
- **Listing the survivor too.** Filtering on "the email appears more than once" instead of
  `rn > 1` keeps the survivor, which then appears as merging into itself.

## In an interview

Say the survivor rule out loud before writing any SQL, and point out that it must end on a
unique column, or the result isn't deterministic. Then mention that merging usually also needs
the removed records' child rows (applications, interview notes) re-pointed to `kept_id`, which
is why the output is a mapping and not just a list of ids to delete.
