---
id: 48
slug: shared-phone-numbers
title: Phone numbers on more than one account
difficulty: easy
categories: [strings, data-cleaning, dedup]
domain: social
ordered: false
hints:
  - Clean every number first, then group by the clean number. A number is shared when its group holds more than one distinct user_id.
  - regexp_replace(phone_number, '[ ().-]', '', 'g') removes every separator; without the 'g' flag it stops after the first one. A second regexp_replace anchored with ^ can rewrite the start.
  - "Rewrite the start with regexp_replace(stripped, '^(\\+44|0044|0)', '+44'), skip blank numbers with WHERE clean_number <> '', and keep HAVING COUNT(DISTINCT user_id) > 1."
added: 2026-12-06
---

Lumenreed lets people sign in with a code sent by text message. Each time someone confirms a
phone number on their account, a row is added to `phone_verifications`. The trust and safety
team wants every phone number that is on **more than one account**, a common sign of one person
running several accounts.

Numbers are stored exactly as people typed them, so the same number turns up in many shapes:
`07700 900123`, `(07700) 900-123`, `+44 7700 900123` and `0044.7700.900.123` are all one
number. Text sign-in is only offered in the UK so far, and the app checked each number as it was
typed, so this rule is all you need to compare them:

1. Remove every space, hyphen (`-`), full stop (`.`) and round bracket (`(` and `)`), wherever
   they are.
2. What's left always starts with `+44`, `0044` or `0`, followed by exactly 10 digits. Replace
   that leading `+44`, `0044` or `0` with `+44`.

The result is the **clean number**: all four examples above become `+447700900123`. Two rows
hold the same number when their clean numbers are equal.

Some rows have no number: verifications from before numbers were stored have `phone_number`
NULL, an empty string, or nothing but spaces. Leave those rows out; a blank isn't a number that
two accounts can share.

A number is **shared** when rows for at least two different accounts (`user_id`) have it as
their clean number. The same account often confirms the same number more than once (a new phone,
a reinstall), typed differently each time: that is still one account.

Every number here is from the UK ranges set aside for films and TV, so none of them is real.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `phone_number` | the clean number, as text, for example `+447700900123` |
| `accounts` | how many different accounts have this number (at least 2) |

Return one row per shared number. Row order doesn't matter.
