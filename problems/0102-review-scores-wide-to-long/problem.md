---
id: 102
slug: review-scores-wide-to-long
title: Review scores, from wide to long
difficulty: medium
categories: [pivoting, nulls, ranking]
domain: hr
ordered: false
hints:
  - Turn each row's four quarter columns into four rows first, each with its quarter number and score; a lateral join to a small list of four (quarter, score) pairs built from the row does it in one step. Then it is a top-1-per-group problem.
  - A quarter with no review becomes a row with a NULL score. Drop those rows before you rank or count. In Postgres a highest-first sort puts NULLs at the top, and a count of all rows counts them.
  - "ROW_NUMBER() OVER (PARTITION BY employee_id ORDER BY score DESC, review_year, quarter), with the NULL scores already filtered out. Earliest means the year first, then the quarter."
added: 2026-12-10
---

Copperfern's People team keeps quarterly review scores in an old spreadsheet layout:
`review_scores` has one row per employee per year, with a column for each quarter (`q1_score` to
`q4_score`). A blank (NULL) score means no review took place that quarter, and a row can be
blank in all four.

For the promotion panel they want each person's **best quarter** across every year in the table.
Only reviewed quarters count. The best quarter has the highest score; when several quarters share
it, take the earliest: the earliest year, then the earliest quarter in that year.

For example, an employee scored 4 in Q4 2023, 5 in Q2 2024 and 5 in Q1 2025, with every other
quarter blank, has Q2 2024 as their best quarter, with a score of 5 and 3 quarters reviewed.

| Column | Meaning |
|---|---|
| `employee_id` | the employee |
| `best_year` | the year of their best quarter |
| `best_quarter` | the quarter of their best quarter, 1 to 4 |
| `best_score` | the score in that quarter |
| `quarters_reviewed` | how many quarters have a score, across all their years |

One row per employee with at least one reviewed quarter; someone never reviewed has no row. Row
order doesn't matter.
