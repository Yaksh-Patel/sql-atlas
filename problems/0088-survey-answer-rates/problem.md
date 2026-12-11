---
id: 88
slug: survey-answer-rates
title: How often each survey question gets an answer
difficulty: medium
categories: [json, aggregation, nulls]
domain: marketing
ordered: false
hints:
  - Turn each response's `answers` object into one row per key, with Postgres's function that expands a JSON object into key and text-value pairs. Every key it returns is a question that customer was shown, so counting rows per key gives `shown`.
  - In the text form, a JSON `null` comes back as an SQL NULL and a JSON string `""` as empty text. A question counts as answered when its text, with spaces trimmed off, is not empty. Count that inside each group rather than dropping rows, so `shown` keeps the skips, and divide in decimals, not whole numbers.
  - "CROSS JOIN LATERAL jsonb_each_text(r.answers) AS a (key, value), then COUNT(*) FILTER (WHERE btrim(a.value) <> '') AS answered."
added: 2026-12-10
---

Brightfern emails a short survey a few days after each order arrives. The survey has been
rewritten twice, and the marketing team wants to know which questions customers actually answer,
so they can cut the ones that get skipped.

In `survey_responses`, `answers` is a JSON object with one key per question the customer was
**shown**, and that question's answer as the value:

```json
{"delivery_rating": 4, "plant_condition": "perfect", "comments": "", "heard_from": null}
```

- Which keys appear depends on the survey version. A question whose key is missing from a
  response was not shown in it. A response can be `{}`.
- An answer can be a number, a string or a boolean; `true` and `false` are both answers.
- A question that was shown but **skipped** has the JSON `null` value, or a string that is empty
  or only spaces (`""`, `"   "`).

For each question, count the responses that showed it and the responses that answered it. For
example, the response above showed four questions and answered two of them, `delivery_rating`
and `plant_condition`.

| Column | Meaning |
|---|---|
| `question` | the question code (the JSON key), as text |
| `shown` | the number of responses whose `answers` has this key, whatever its value |
| `answered` | how many of those have an answer rather than a skip |
| `answer_rate` | `answered` as a percentage of `shown`, rounded to 1 decimal place (2 of 3 is 66.7) |

One row per question code that appears in at least one response, even if nobody answered it
(`answered` and `answer_rate` are then 0). Row order doesn't matter.
