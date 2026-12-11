---
id: 63
slug: reconcile-lab-result-exports
title: Reconcile two lab-result exports
difficulty: hard
categories: [set-ops, data-cleaning, nulls]
domain: healthcare
ordered: false
hints:
  - "Clean both exports into the same five columns first. Then treat each export as a bag of rows in which a row can appear more than once, and look for the copies one bag has that the other doesn't, in each direction."
  - "The plain set difference removes duplicates before it compares, so a result on 3 lines of one export and 1 line of the other disappears; there is a version that subtracts copy by copy. A join on every column won't do either: two NULL units are never equal in a join condition."
  - "(lab EXCEPT ALL record) labelled 'record', then UNION ALL (record EXCEPT ALL lab) labelled 'lab', both on the cleaned columns."
added: 2026-12-09
---

Willowbank Health stores every lab result twice: in the lab's own system and in the
patient-record system the clinicians read. Each night both export their results, to
`lab_export` and `record_export`, and the two should hold exactly the same results. The data
team wants every result that is in one export but not the other.

A **result** is the five values `patient_id`, `test_code`, `taken_on`, `value` and `unit`.
`line_no` is only the line's place in the file and is never compared. Two lines hold the same
result when all five match after cleaning:

- `test_code` and `unit` are cleaned by removing spaces at the start and end and putting them in
  capitals, so `' mmol/L'` and `'MMOL/L'` match. No other cleaning is needed.
- `value` compares as a number, so `5.40` and `5.4` match.
- A blank (NULL) `unit` or `value` matches a blank in the same column of the other export, and
  nothing else.

Lines that differ in any of the five, even only in `value`, hold different results.

The same result can be on several lines of one export (a repeat sample on the same day), and
every line counts: copies are matched one for one. For example, a result on 3 lines of the lab
export and 1 line of the record export has 2 copies missing from the record export, so it gives
2 identical rows with `missing_from` `record`.

| Column | Meaning |
|---|---|
| `missing_from` | `record` for a copy in the lab export but missing from the record export; `lab` for a copy in the record export but missing from the lab export |
| `patient_id` | the patient |
| `test_code` | the cleaned code |
| `taken_on` | the date the sample was taken |
| `value` | the result; blank (NULL) when it is blank |
| `unit` | the cleaned unit; blank (NULL) when it is blank |

One row per missing copy; when the exports reconcile, no rows. Row order doesn't matter.
