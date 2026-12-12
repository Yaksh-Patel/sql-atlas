## Approach

Clean the email into a matching key, count distinct keys per clinic, and add back the records
that have no key at all:

```sql
COUNT(DISTINCT NULLIF(lower(trim(email)), ''))
  + COUNT(*) FILTER (WHERE NULLIF(trim(email), '') IS NULL) AS patients
```

`trim` removes the spaces at either end and `lower` removes the case differences; you need both,
in either order. Grouping by `clinic_id` keeps the matching within a clinic, so a person at two
clinics is counted at each.

An empty or all-spaces email trims to `''`, and `NULLIF(…, '')` turns that into NULL, so a
blank email becomes no email, exactly like a NULL one. The second term is there because
`COUNT(DISTINCT …)` ignores NULLs. The statement counts every record with no email as its own
patient, so they are added one each. Another way is to give each of them a unique key before
counting, for example `COALESCE(NULLIF(lower(trim(email)), ''), 'no email #' || patient_id)`.

## Common mistakes

- **`lower()` without `trim()`.** `' mina.rao@example.com'` and `'mina.rao@example.com'` are
  still different strings, so a padded duplicate counts as a new patient.
- **`trim()` without `lower()`.** Text comparison in Postgres is case-sensitive:
  `'TOBIAS.K@example.org'` is not `'tobias.k@example.org'`.
- **`COUNT(DISTINCT email)` on the raw column.** No cleaning at all; every variant spelling
  is another patient.
- **Forgetting the records with no email.** `COUNT(DISTINCT …)` skips NULLs, so they count as
  0 people instead of one each, and a clinic whose only record has no email shows 0.
- **`COALESCE(email, '')` before counting.** That turns every missing email into the same
  string, so all no-email records at a clinic collapse into a single patient.
- **Handling NULL but not blank emails.** `''` and `'   '` are real strings: after `trim` they
  are all `''`, so `COUNT(DISTINCT …)` counts every blank record at a clinic as one patient. The
  same happens with `NULLIF(email, '')` before `trim`: the all-spaces emails still merge.

## In an interview

Ask how missing values should count before you write the query: "unknown, so leave them out",
"one each" and "all the same person" are all defensible, and they give different numbers. Also
mention that in a real table you would store the cleaned email (or a unique index on
`lower(trim(email))`) so duplicates can't be entered in the first place.
