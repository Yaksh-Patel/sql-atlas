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
  - A count of distinct values skips NULLs, so records with no email vanish from it. An empty or all-spaces email is no email too, so turn it into NULL first, then add every no-email record back, one each, not merged into a single blank patient.
  - COUNT(DISTINCT NULLIF(lower(trim(email)), '')) + COUNT(*) FILTER (WHERE NULLIF(trim(email), '') IS NULL)
added: 2026-12-06
---

Willowbank Health wants to know how many different people each clinic has registered. The front
desk fills in a new form whenever a patient can't be found quickly, so the same person can appear
several times at a clinic, with the email typed slightly differently each time.

Two records **at the same clinic** are the same patient when their emails match after ignoring
letter case and any spaces at the start or end. Emails have no other differences worth cleaning.
A record with no email can't be matched to anything, so it is a patient of its own; an email
that is NULL, empty or only spaces counts as no email. A person registered at two clinics counts
once at each.

For example, a clinic with the records `' Mina.Rao@example.com'`, `'mina.rao@example.com '`, one
with a NULL email and one whose email is `'  '` has 3 patients.

| Column | Meaning |
|---|---|
| `clinic_id` | the clinic |
| `patients` | number of different patients registered there |

One row per clinic with at least one record in `patients`. Row order doesn't matter.
