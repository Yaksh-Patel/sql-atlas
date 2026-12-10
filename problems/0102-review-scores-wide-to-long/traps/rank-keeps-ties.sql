-- Picks the best with RANK() = 1, which keeps every quarter that shares the top score, so a tie gives the person several rows.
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
           RANK() OVER (PARTITION BY employee_id
                              ORDER BY score DESC) AS rn,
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
