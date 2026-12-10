---
id: 102
slug: review-scores-wide-to-long
title: Review scores, from wide to long
difficulty: medium
categories: [pivoting, nulls, ranking]
domain: hr
ordered: false
hints:
  - "Turn each row's four quarter columns into four rows first, each with its quarter number and score. `CROSS JOIN LATERAL (VALUES (1, q1_score), (2, q2_score), …)` does it in one step. Then it is a top-1-per-group problem."
  - "A quarter with no review becomes a row with a NULL score. Drop those rows before you rank or count: `ORDER BY score DESC` puts NULLs first in Postgres, and `COUNT(*)` counts them."
  - "ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY score DESC, review_year, quarter), with the NULL scores already filtered out. Earliest means the year first, then the quarter."
added: 2026-12-10
---

Copperfern's People team keeps quarterly review scores in an old spreadsheet layout:
`review_scores` has **one row per employee per year**, with a column for each quarter
(`q1_score` to `q4_score`). Scores are whole numbers from 1 to 5. A quarter's score is **NULL**
when no review took place that quarter (the person joined mid-year, was on long leave, or had
left); a row can have all four quarters NULL.

For the promotion panel they want each person's **best quarter** across every year in the
table.

- Only reviewed quarters count. A NULL score is not a score of 0 and not a quarter to pick.
- The best quarter is the one with the **highest score**. If several quarters share the highest
  score, take the **earliest** of them: the earliest year, then the earliest quarter in that
  year (Q3 2024 comes before Q1 2025).
- `quarters_reviewed` is the number of quarters with a score, over all of the person's years.

**Output columns**, in this order:

| Column | Meaning |
|---|---|
| `employee_id` | the employee |
| `best_year` | the year of their best quarter (an integer) |
| `best_quarter` | the quarter of their best quarter, `1` to `4` (an integer) |
| `best_score` | the score in that quarter |
| `quarters_reviewed` | how many quarters have a score, across all their years |

Return one row per employee with at least one reviewed quarter; someone whose rows are all NULL
has no row. Row order doesn't matter.
