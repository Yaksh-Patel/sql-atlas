---
id: 13
slug: unique-patients-per-clinic
title: Unique patients per clinic
difficulty: easy
categories: [strings, data-cleaning, dedup]
domain: healthcare
ordered: false
hints:
  - Two emails that differ only in letter case or in spaces at either end belong to the same person. Which two string functions remove those differences?
  - COUNT(DISTINCT …) ignores NULLs, so records with no email vanish from it. They have to be added back, one each.
  - COUNT(DISTINCT lower(trim(email))) + COUNT(*) FILTER (WHERE email IS NULL)
added: 2026-12-06
---

Willowbank Health wants to know how many different people each clinic has registered. The
front desk fills in a new registration form whenever a patient can't be found quickly, so the
`patients` table has duplicates: the same person can appear several times at a clinic, with the
email typed slightly differently each time.

Treat two records **at the same clinic** as the same patient when their emails match after
ignoring letter case and any spaces at the start or end (`' Mina.Rao@example.com'` and
`'mina.rao@example.com '` are one patient). Emails contain no other differences worth cleaning.

Some records have no email (`email` is NULL). They can't be matched to anything, so **count
each record with no email as a separate patient**.

A person registered at two clinics counts once at each clinic.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `clinic_id` | the clinic |
| `patients` | number of different patients registered at that clinic |

Return one row per clinic that has at least one record in `patients`. Row order doesn't matter.
