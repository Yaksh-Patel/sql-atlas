-- Builds the three kinds of row as three separate GROUP BY queries glued with UNION ALL, with a block number and a row kind to sort on.
WITH staff AS (
    SELECT e.department_id,
           COALESCE(d.name, 'Unassigned') AS dept_name,
           e.level
    FROM employees e
    LEFT JOIN departments d ON d.department_id = e.department_id
    WHERE e.left_on IS NULL
),
report AS (
    SELECT 0 AS block, department_id, dept_name AS department, 0 AS kind, level, COUNT(*) AS headcount
    FROM staff
    GROUP BY department_id, dept_name, level
    UNION ALL
    SELECT 0, department_id, dept_name, 1, 'All levels', COUNT(*)
    FROM staff
    GROUP BY department_id, dept_name
    UNION ALL
    SELECT 1, NULL, 'All departments', 1, 'All levels', COUNT(*)
    FROM staff
)
SELECT department_id, department, level, headcount
FROM report
ORDER BY block, department_id NULLS LAST, kind, level;
