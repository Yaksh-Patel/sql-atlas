-- Gives the unplaced staff their 'Unassigned' label in a CTE before grouping, so the only NULLs left after ROLLUP are its own; GROUPING() still decides the total labels and the order.
WITH staff AS (
    SELECT e.department_id,
           COALESCE(d.name, 'Unassigned') AS dept_name,
           e.level
    FROM employees e
    LEFT JOIN departments d ON d.department_id = e.department_id
    WHERE e.left_on IS NULL
)
SELECT department_id,
       CASE WHEN GROUPING(dept_name) = 1 THEN 'All departments' ELSE dept_name END AS department,
       CASE WHEN GROUPING(level) = 1 THEN 'All levels' ELSE level END AS level,
       COUNT(*) AS headcount
FROM staff
GROUP BY ROLLUP ((department_id, dept_name), level)
ORDER BY GROUPING(dept_name), department_id NULLS LAST, GROUPING(level), staff.level;
