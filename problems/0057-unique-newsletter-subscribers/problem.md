---
id: 57
slug: unique-newsletter-subscribers
title: Unique newsletter subscribers after normalising emails
difficulty: medium
categories: [strings, data-cleaning, dedup]
domain: marketing
ordered: false
hints:
  - "Build one clean address per signup first and skip the blank ones; only then think about sources. Postgres has functions to trim, lower-case and replace by pattern."
  - "The tag ends at the `@`: a pattern that runs on to the end of the address takes the domain with it. Once addresses are clean, keep one row per address, its earliest signup, before you count. Matching on the earliest time alone credits a same-moment pair to both sources."
  - "regexp_replace(lower(btrim(email)), '\\+[^@]*@', '@') gives the clean address; DISTINCT ON (subscriber) … ORDER BY subscriber, signed_up_at, signup_id keeps the first signup."
added: 2026-12-09
---

Brightfern collects newsletter signups through several forms on its site, named in `source`. The
marketing team wants to know how many **different people** each form brought in.

`email` is stored exactly as typed. Turn each one into a **clean address** with these three
rules and no others: remove the spaces at the start and end; lower-case it; and remove
everything from the first `+` up to, but not including, the `@`. Dots stay, and so does
everything from the `@` on. Every email that isn't blank has exactly one `@` and no `+` after it.

Signups with the same clean address belong to one **subscriber**. Signups whose email is NULL,
empty or only spaces belong to nobody. Credit each subscriber to one source only: the source of
their **first signup**, the earliest `signed_up_at`, with the lower `signup_id` first on a tie.

For example, `Joe+win@mail.example ` through `quiz` at 10:00 and `joe@mail.example` through
`footer` at 09:00 the same day are one subscriber, credited to `footer`. `j.oe@mail.example`
and `joe+x@other.example` are two more subscribers.

| Column | Meaning |
|---|---|
| `source` | the form |
| `subscribers` | how many subscribers had their first signup through it |

One row per source that is the first source of at least one subscriber. Row order doesn't
matter.
