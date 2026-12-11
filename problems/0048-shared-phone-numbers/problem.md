---
id: 48
slug: shared-phone-numbers
title: Phone numbers on more than one account
difficulty: easy
categories: [strings, data-cleaning, dedup]
domain: social
ordered: false
hints:
  - Clean every number first, then group by the clean number. A number is shared when its group holds more than one distinct `user_id`.
  - One regular-expression replace with a bracket list of the separators removes them all, but only if you ask it to replace every match, not just the first. A second replace, anchored to the start of the text, can rewrite the prefix. Blank numbers clean to empty text.
  - "`regexp_replace(regexp_replace(phone_number, '[ ().-]', '', 'g'), '^(\\+44|0044|0)', '+44')`, then `WHERE clean_number <> ''` and `HAVING COUNT(DISTINCT user_id) > 1`."
added: 2026-12-06
---

Lumenreed lets people sign in with a code sent by text message. Each time someone confirms a
phone number, a row is added to `phone_verifications`. The trust and safety team wants every
number that is on **more than one account**, a common sign of one person running several
accounts.

Numbers are stored exactly as people typed them. To compare them, work out each one's **clean
number**:

1. Remove every space, hyphen, full stop and round bracket, wherever it is.
2. What's left starts with `+44`, `0044` or `0`, followed by exactly 10 digits. Replace that
   start with `+44`.

For example, `07700 900123`, `(07700) 900-123`, `+44 7700 900123` and `0044.7700.900.123` all
clean to `+447700900123`.

A row whose `phone_number` is blank (NULL, empty, or only spaces) has no number and is left out.
A number is **shared** when at least two different `user_id`s have it. An account that confirmed
the same number several times, however it was typed, is still one account.

| Column | Meaning |
|---|---|
| `phone_number` | the clean number, for example `+447700900123` |
| `accounts` | how many different accounts have it (2 or more) |

One row per shared number. Row order doesn't matter.
