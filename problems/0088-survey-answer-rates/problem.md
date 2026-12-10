---
id: 88
slug: survey-answer-rates
title: How often each survey question gets an answer
difficulty: medium
categories: [json, aggregation, nulls]
domain: marketing
ordered: false
hints:
  - "Turn each response's `answers` object into one row per key with `jsonb_each_text(answers)` in a `LATERAL` join. Every key it returns is a question that customer was shown."
  - "`jsonb_each_text` gives JSON `null` back as an SQL NULL and every other value as text, so a JSON string `\"\"` becomes the empty text `''`. A question counts as answered when its text, with spaces trimmed off, is not empty."
  - "COUNT(*) FILTER (WHERE btrim(a.value) <> '') AS answered, and divide by COUNT(*) with 100.0, not 100, so the division isn't done in whole numbers."
added: 2026-12-10
---

Brightfern emails a short survey a few days after each order arrives. The survey has been
rewritten twice, and the marketing team wants to know which questions customers actually
bother to answer, so they can cut the ones that get skipped.

Each row in `survey_responses` is one submitted survey. Its `answers` column is a `jsonb`
object with one key per question the customer was **shown**, and that question's answer as the
value:

```json
{"delivery_rating": 4, "plant_condition": "perfect", "comments": "", "heard_from": null}
```

- The keys are question codes in lower snake case. Which keys appear depends on the survey
  version (`survey_version`), and sometimes on earlier answers: version 1 had no `packaging_rating`, version 3 dropped
  `plant_condition`, and so on. A question whose key is missing from a response was **not
  shown** in it, which is different from being skipped.
- An answer can be a JSON number (a rating), a JSON string (a choice or free text) or a JSON
  boolean (`true` or `false`, both real answers).
- A question that was shown but **skipped** has either the JSON `null` value or a string that is
  empty or made only of spaces (`""`, `"   "`), depending on the survey version.
- A response can be `{}` when the customer opened the survey and closed it without seeing a
  question.

For each question, count the responses that showed it and the responses that answered it, and
work out the **answer rate**: answered as a percentage of shown, `100 × answered / shown`,
rounded to 1 decimal place with `ROUND(…, 1)` (for example `66.7`).

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `question` | the question code (the JSON key), as `text` |
| `shown` | number of responses whose `answers` has this key, whatever its value |
| `answered` | number of those responses where the value is an answer (not JSON `null`, not an empty or all-spaces string) |
| `answer_rate` | `100 × answered / shown`, rounded to 1 decimal place |

Return one row per question code that appears in at least one response, even if nobody ever
answered it (`answered` is then `0` and `answer_rate` `0.0`). Row order doesn't matter.
