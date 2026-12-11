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
  - "`COALESCE(LOWER(substring(landing_url FROM '[?&]utm_campaign=([^&#]+)')), '(untagged)')`"
added: 2026-12-06
---

Every Brightfern ad links to a page on the shop's own site, with tracking parameters in the URL.
The marketing team wants clicks counted by **campaign tag**: the value of the `utm_campaign`
parameter in each click's `landing_url`.

For example, in
`https://brightfern.example/bulbs?utm_source=newsletter&utm_campaign=Spring-Bulbs#reviews`
the tag is `spring-bulbs`.

- Parameters come after a `?`, as `name=value` pairs joined by `&`, in any order. Values hold
  only letters, digits, `-` and `_`. Some URLs have no `?` at all.
- Anything from a `#` onwards is not part of any value.
- Only the parameter named exactly `utm_campaign` (at most one per URL) is the tag;
  `orig_utm_campaign` and `utm_campaign_id` are not.
- Tags are typed by hand, so lower-case them: `Spring-Bulbs` and `SPRING-BULBS` are both
  `spring-bulbs`.
- A click with no `utm_campaign` counts under the tag `(untagged)`, brackets included.

| Column | Meaning |
|---|---|
| `campaign_tag` | the lower-cased tag, or `(untagged)` |
| `clicks` | the number of clicks with that tag |

One row per tag with at least one click, so `(untagged)` appears only when some click has no
tag. Row order doesn't matter.
