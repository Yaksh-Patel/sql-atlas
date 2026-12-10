---
id: 79
slug: applicant-records-to-merge
title: Applicant records to merge
difficulty: hard
categories: [dedup, data-cleaning, ranking]
domain: hr
ordered: true
hints:
  - Clean first, in a CTE. Build a matching key from the email (trimmed and lower-cased, with an empty result turned into NULL) and count each record's filled-in fields, treating a value that is empty after trimming as not filled. Then drop the records with no key; they can't match anything.
  - "Within each key, order the records by the survivor rule: most filled fields first, then earliest created_at, then lowest applicant_id. With all three, no two records tie, so the first record in each group is the survivor and every other record is a removal."
  - "PARTITION BY email_key ORDER BY filled DESC, created_at, applicant_id; FIRST_VALUE(applicant_id) over that window is kept_id, and the rows with ROW_NUMBER() > 1 are the ones to remove."
added: 2026-12-10
---

Copperfern's careers site creates a new applicant record every time someone applies, and
records from the old recruiting tool were imported in batches. Many people now have two or more
records. Before the recruiters move to a new system, each person's records will be merged into
one, and the data team needs the merge list: which records to remove, and which record each one
merges into.

`applicants` has one row per record. `phone`, `cv_url` and `portfolio_url` are optional, and
`email` can be missing too. The forms didn't clean what people typed, so values can have
leading or trailing spaces, capital letters, or be an empty string.

**Same person.** Two records belong to the same person when their **normalised emails** are
equal. To normalise an email, remove its leading and trailing spaces and lower-case it, so
`' Ana.Ruiz@Postbox.example'` and `'ana.ruiz@postbox.example '` match. A record whose email is
NULL, empty, or only spaces has no normalised email and **never matches any record**, not even
another record with no email. Names and phone numbers play no part in matching.

**Filled fields.** A record's filled fields are how many of `phone`, `cv_url` and
`portfolio_url` hold a real value (0 to 3). A field that is NULL, an empty string, or only
spaces is not filled.

**Survivor.** In each group of two or more records for the same person, exactly one record is
kept. It is the record with the **most filled fields**; if several have the most, the one with
the **earliest `created_at`**; if they were also created at the same moment (records imported in
one batch share a timestamp), the one with the **lowest `applicant_id`**. Every other record in
the group is removed and merges into the survivor.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `removed_id` | the `applicant_id` of a record to remove |
| `kept_id` | the `applicant_id` of the survivor it merges into |

Return one row per record to remove. Survivors, people with a single record, and records with
no normalised email don't appear. If nothing needs merging, the result is empty. Order the rows
by `removed_id` ascending.
