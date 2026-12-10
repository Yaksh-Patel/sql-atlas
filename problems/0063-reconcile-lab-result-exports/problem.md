---
id: 63
slug: reconcile-lab-result-exports
title: Reconcile two lab-result exports
difficulty: hard
categories: [set-ops, data-cleaning, nulls]
domain: healthcare
ordered: false
hints:
  - Clean both exports into the same five columns first. Then treat each export as a bag of rows in which a row can appear more than once, and look for the copies one bag has that the other doesn't, in each direction.
  - "`EXCEPT` removes duplicates before it compares, so a result on 3 lines of one export and 1 line of the other disappears. `EXCEPT ALL` subtracts copy by copy. A join on every column won't do either: `unit = unit` is never true when both units are NULL."
  - "(lab EXCEPT ALL record) labelled 'record', then UNION ALL (record EXCEPT ALL lab) labelled 'lab', both on the cleaned columns."
added: 2026-12-09
---

Willowbank Health's clinics send the blood samples from routine check-ups to a lab. Every result
is stored twice: in the lab's own system, and in the patient-record system the clinicians read.
Each night both systems export their results, and the two exports should hold exactly the same
results. They don't always: some results get lost on the way, and the two systems format some
fields differently. The data team wants a list of every result that is in one export but not
the other.

The exports are in `lab_export` and `record_export`, which have the same columns. `line_no` is
only the line's number in that export file: it is not part of the result and is never compared.

A **result** is the five values `patient_id`, `test_code`, `taken_on`, `value` and `unit`. Two
lines hold the same result when all five match after cleaning:

- **`test_code` and `unit` are cleaned** by removing spaces at the start and end and putting
  them in capitals, `upper(trim(…))`. So `' hba1c'` and `'HBA1C'` are the same code, and
  `'mmol/L'` and `' MMOL/L '` are the same unit. No other cleaning is needed: a unit is never an
  empty string.
- **`value` is a number** (`numeric`) and compares as one, so `5.40` and `5.4` match.
- **NULL matches NULL.** A test with no unit (an `INR` ratio, for example) has a NULL `unit`,
  and a sample that couldn't be analysed has a NULL `value`. A NULL matches a NULL in the same
  column of the other export, like any other value; it doesn't match a number or a unit.
- **Repeats are real.** A patient can have the same test twice on one day (a repeat sample), so
  the same result can be on several lines of one export, and every line counts. If a result is
  on 3 lines of the lab export and 1 line of the record export, 2 copies of it are missing from
  the record export.

Lines that differ in any of the five columns, even only in `value`, hold different results, so
each one is missing from the other export.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `missing_from` | `'record'` for a copy that is in the lab export but missing from the record export, `'lab'` for a copy that is in the record export but missing from the lab export (text, lower case) |
| `patient_id` | the patient |
| `test_code` | the cleaned code (text, trimmed, in capitals) |
| `taken_on` | the date the sample was taken (a `date`) |
| `value` | the result, a number; NULL when it is NULL |
| `unit` | the cleaned unit (text, trimmed, in capitals); NULL when it is NULL |

Return **one row per missing copy**: a result with 2 copies missing from the same export gives
2 identical rows. When the exports reconcile, the answer is empty. Row order doesn't matter.
