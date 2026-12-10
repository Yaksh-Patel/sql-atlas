---
id: 57
slug: unique-newsletter-subscribers
title: Unique newsletter subscribers after normalising emails
difficulty: medium
categories: [strings, data-cleaning, dedup]
domain: marketing
ordered: false
hints:
  - Build one clean address per signup first (trim, lower-case, drop the +tag), skip the blanks, and only then think about sources. `regexp_replace` or `split_part` can drop the tag.
  - The tag ends at the `@`. A pattern such as `'\+.*'` runs on to the end of the address and takes the domain with it. Once addresses are clean, keep one row per address, its earliest signup, before you count.
  - "regexp_replace(lower(btrim(email)), '\\+[^@]*@', '@') gives the clean address; DISTINCT ON (subscriber) … ORDER BY subscriber, signed_up_at, signup_id keeps the first signup."
added: 2026-12-09
---

Brightfern collects newsletter signups through several forms on its site. Each time someone
submits one, a row is added to `newsletter_signups` with the email address **exactly as it was
typed** and the form it came from in `source` (`footer`, `checkout`, `popup` or `quiz`, always
lower case). The marketing team wants to know how many **different people** each form has
brought in.

People type the same address in many ways, so first turn each email into a **clean address**
with these three rules, and no others:

1. Remove the spaces at the start and end.
2. Lower-case the whole address.
3. If there is a `+` before the `@`, remove everything from the first `+` up to, but not
   including, the `@`. The part from the `@` onwards stays: `ana+deals@leafmail.example` becomes
   `ana@leafmail.example`, and `ana+promo+june@post.example` becomes `ana@post.example`.

Nothing else changes: dots stay where they are, so `tom.h@post.example` and `tomh@post.example`
are two different people, and the same name at two domains is two people. Every email that isn't
blank has exactly one `@`, no spaces inside it, at least one character before any `+`, and never
a `+` after the `@`.

Two signups belong to the same **subscriber** when their clean addresses are equal. Leave out
signups whose email is NULL, empty, or nothing but spaces: they belong to no subscriber.

Many subscribers signed up more than once, through the same form or different ones. Credit each
subscriber to **one source only: the source of their first signup**, the one with the earliest
`signed_up_at`. If two of their signups share that earliest timestamp, the one with the lower
`signup_id` is first.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `source` | the form |
| `subscribers` | number of subscribers whose first signup came through it |

Return one row per source that is the first source of at least one subscriber; a source whose
signups are all repeats or blanks gets no row. Row order doesn't matter.
