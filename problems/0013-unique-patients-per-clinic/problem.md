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
  - A count of distinct values skips blanks, so records with no email vanish from it. They have to be added back, one each, and not merged into a single blank patient.
  - COUNT(DISTINCT lower(trim(email))) + COUNT(*) FILTER (WHERE email IS NULL)
added: 2026-12-06
---

Willowbank Health wants to know how many different people each clinic has registered. The front
desk fills in a new form whenever a patient can't be found quickly, so the same person can appear
several times at a clinic, with the email typed slightly differently each time.

Two records **at the same clinic** are the same patient when their emails match after ignoring
letter case and any spaces at the start or end. Emails have no other differences worth cleaning.
A record with no email (`email` is NULL; it is never empty or only spaces) can't be matched to
anything, so it is a patient of its own. A person registered at two clinics counts once at each.

For example, a clinic with the records `' Mina.Rao@example.com'`, `'mina.rao@example.com '` and
two with no email has 3 patients.

| Column | Meaning |
|---|---|
| `clinic_id` | the clinic |
| `patients` | number of different patients registered there |

One row per clinic with at least one record in `patients`. Row order doesn't matter.
