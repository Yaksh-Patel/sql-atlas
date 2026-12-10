-- Breaks ties by quarter before year, so Q1 2025 beats Q3 2024 although it came later.
WITH long AS (
    SELECT r.employee_id, r.review_year, q.quarter, q.score
    FROM review_scores AS r
    CROSS JOIN LATERAL (VALUES (1, r.q1_score),
                               (2, r.q2_score),
                               (3, r.q3_score),
                               (4, r.q4_score)) AS q (quarter, score)
    WHERE q.score IS NOT NULL
),
ranked AS (
    SELECT employee_id, review_year, quarter, score,
           ROW_NUMBER() OVER (PARTITION BY employee_id
                              ORDER BY score DESC, quarter, review_year) AS rn,
           COUNT(*) OVER (PARTITION BY employee_id) AS quarters_reviewed
    FROM long
)
SELECT employee_id,
       review_year AS best_year,
       quarter AS best_quarter,
       score AS best_score,
       quarters_reviewed
FROM ranked
WHERE rn = 1;
