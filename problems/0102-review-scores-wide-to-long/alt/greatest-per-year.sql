-- Stays wide: GREATEST (which skips NULLs) gives each year's best score, a CASE finds its first quarter, and the person's best year is picked with ROW_NUMBER; reviewed quarters are counted with IS NOT NULL per column.
WITH per_year AS (
    SELECT employee_id, review_year,
           GREATEST(q1_score, q2_score, q3_score, q4_score) AS top,
           (q1_score IS NOT NULL)::int + (q2_score IS NOT NULL)::int
             + (q3_score IS NOT NULL)::int + (q4_score IS NOT NULL)::int AS reviewed,
           q1_score, q2_score, q3_score, q4_score
    FROM review_scores
),
ranked AS (
    SELECT employee_id, review_year, top,
           CASE top WHEN q1_score THEN 1 WHEN q2_score THEN 2
                    WHEN q3_score THEN 3 ELSE 4 END AS quarter,
           ROW_NUMBER() OVER (PARTITION BY employee_id
                              ORDER BY top DESC NULLS LAST, review_year) AS rn,
           SUM(reviewed) OVER (PARTITION BY employee_id) AS quarters_reviewed
    FROM per_year
)
SELECT employee_id,
       review_year AS best_year,
       quarter AS best_quarter,
       top AS best_score,
       quarters_reviewed
FROM ranked
WHERE rn = 1 AND top IS NOT NULL;
