-- Unpivot with four SELECTs joined by UNION ALL, then keep each person's first row with DISTINCT ON and count the quarters with a GROUP BY joined back.
WITH long AS (
    SELECT employee_id, review_year, 1 AS quarter, q1_score AS score FROM review_scores
    UNION ALL
    SELECT employee_id, review_year, 2, q2_score FROM review_scores
    UNION ALL
    SELECT employee_id, review_year, 3, q3_score FROM review_scores
    UNION ALL
    SELECT employee_id, review_year, 4, q4_score FROM review_scores
),
reviewed AS (
    SELECT * FROM long WHERE score IS NOT NULL
),
counts AS (
    SELECT employee_id, COUNT(*) AS quarters_reviewed
    FROM reviewed
    GROUP BY employee_id
),
best AS (
    SELECT DISTINCT ON (employee_id)
           employee_id, review_year, quarter, score
    FROM reviewed
    ORDER BY employee_id, score DESC, review_year, quarter
)
SELECT b.employee_id,
       b.review_year AS best_year,
       b.quarter AS best_quarter,
       b.score AS best_score,
       c.quarters_reviewed
FROM best AS b
JOIN counts AS c ON c.employee_id = b.employee_id;
