-- Sorts NULLs last and counts only real scores, but never drops the unreviewed quarters, so someone with no reviewed quarter at all still gets a row with a NULL best.
WITH long AS (
    SELECT r.employee_id, r.review_year, q.quarter, q.score
    FROM review_scores AS r
    CROSS JOIN LATERAL (VALUES (1, r.q1_score),
                               (2, r.q2_score),
                               (3, r.q3_score),
                               (4, r.q4_score)) AS q (quarter, score)
),
ranked AS (
    SELECT employee_id, review_year, quarter, score,
           ROW_NUMBER() OVER (PARTITION BY employee_id
                              ORDER BY score DESC NULLS LAST, review_year, quarter) AS rn,
           COUNT(score) OVER (PARTITION BY employee_id) AS quarters_reviewed
    FROM long
)
SELECT employee_id,
       review_year AS best_year,
       quarter AS best_quarter,
       score AS best_score,
       quarters_reviewed
FROM ranked
WHERE rn = 1;
