---
id: 46
slug: clicks-per-campaign-tag
title: Clicks per campaign tag in landing URLs
difficulty: easy
categories: [strings, aggregation]
domain: marketing
ordered: false
hints:
  - The tag is the text between `utm_campaign=` and the next `&` or `#` (or the end of the URL). Pull it out with one expression, lower-case it, and group by the result.
  - A pattern that just looks for `utm_campaign=` anywhere also finds it inside `orig_utm_campaign=`. The real parameter always comes straight after a `?` or an `&`. Clicks with no match still need a row.
  - "COALESCE(LOWER(substring(landing_url FROM '[?&]utm_campaign=([^&#]+)')), '(untagged)')"
added: 2026-12-06
---

Every Brightfern ad points at a page on the shop's own site, and the link carries tracking
parameters in its query string. The marketing team wants to count clicks by **campaign tag**: the
value of the `utm_campaign` parameter in each click's `landing_url`.

A landing URL looks like this:

```
https://brightfern.example/bulbs/tulips?utm_source=newsletter&utm_campaign=Spring-Bulbs#reviews
```

How to read it:

- The **query string** is everything after the `?`, up to a `#` or the end of the URL. Some URLs
  have no `?` at all.
- It is a list of `name=value` parameters joined by `&`, **in any order**. Parameter names are
  always lower case. Values contain only letters, digits, `-` and `_`, and are never empty.
- Anything from a `#` onwards is the **fragment** (a spot on the page), made of lower-case
  letters and `-`. It is never part of a value: the tag in the URL above is `Spring-Bulbs`, not
  `Spring-Bulbs#reviews`.
- The tag comes only from the parameter named exactly `utm_campaign`, which appears at most once
  per URL. Two other parameters look similar and are **not** the tag: the share button adds
  `orig_utm_campaign` (the campaign of the link that was shared), and some ads carry
  `utm_campaign_id`.
- Tags are typed by hand, so one campaign can appear as `Spring-Bulbs`, `spring-bulbs` and
  `SPRING-BULBS`. **Lower-case** every tag so these count as one: `spring-bulbs`.
- A click whose URL has no `utm_campaign` parameter is counted under the tag `(untagged)` (that
  exact text, brackets included).

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `campaign_tag` | the lower-cased tag, as `text`, or `(untagged)` |
| `clicks` | number of clicks with that tag |

Return one row per tag that has at least one click; the `(untagged)` row appears only when some
click has no tag. No column may be NULL. Row order doesn't matter.
