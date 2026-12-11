---
id: 79
slug: applicant-records-to-merge
title: Applicant records to merge
difficulty: hard
categories: [dedup, data-cleaning, ranking]
domain: hr
ordered: true
hints:
  - "Clean first, in a CTE. Build a matching key from the email (trimmed and lower-cased, with an empty result turned into NULL) and count each record's filled fields, treating a value that is empty after trimming as not filled. Then set aside the records with no key; they can't match anything."
  - "Within each key, put the records in survivor-rule order: most filled fields first, then earliest `created_at`, then lowest `applicant_id`. With all three no two records tie, so the first record in each group is the survivor and every other record is a removal."
  - "WINDOW w AS (PARTITION BY email_key ORDER BY filled DESC, created_at, applicant_id); FIRST_VALUE(applicant_id) OVER w is kept_id, and the rows with ROW_NUMBER() OVER w > 1 are the ones to remove."
added: 2026-12-10
---

Copperfern's careers site creates a new applicant record every time someone applies, and records
from the old recruiting tool were imported in batches, so many people have several records.
Before moving to a new system, the data team needs the merge list: which records to remove, and
which record each one merges into.

The forms didn't clean what people typed, so `email`, `phone`, `cv_url` and `portfolio_url` can
have stray spaces, capitals or be empty strings, as well as blank (NULL).

**Same person:** two records match when their emails are equal after removing spaces at the
start and end and lower-casing. A record whose email is NULL, empty or only spaces matches no
record, not even another with no email. Names and phones play no part in matching.

**Filled fields:** how many of `phone`, `cv_url` and `portfolio_url` hold a real value (0 to 3).
NULL, empty and all-spaces values are not filled.

**Survivor:** in each group of two or more matching records, one is kept: the one with the most
filled fields; on a tie, the earliest `created_at`; if still tied (one import batch), the lowest
`applicant_id`. Every other record in the group is removed and merges into it.

For example, take three records whose emails are all `kim@mail.example` in some mix of case and
spacing: 4 (created in January; a phone and an all-spaces CV link) and 7 and 9 (created at the
same moment in March; a phone and a CV each). Record 4 has 1 filled field, 7 and 9 have 2 and
tie on time, so 7 is kept, and 4 and 9 merge into it.

| Column | Meaning |
|---|---|
| `removed_id` | the `applicant_id` of a record to remove |
| `kept_id` | the `applicant_id` of the survivor it merges into |

One row per record to remove; if nothing needs merging, no rows. Order by `removed_id`, lowest
first.
