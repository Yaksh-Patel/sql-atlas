-- Rolls up only the level inside each department (GROUP BY department, ROLLUP(level)), so every department gets its subtotal but the grand-total row is missing.
SELECT d.department_id,
       COALESCE(d.name, 'Unassigned') AS department,
       CASE WHEN GROUPING(e.level) = 1 THEN 'All levels'
            ELSE e.level
       END AS level,
       COUNT(*) AS headcount
FROM employees e
LEFT JOIN departments d ON d.department_id = e.department_id
WHERE e.left_on IS NULL
GROUP BY d.department_id, d.name, ROLLUP (e.level)
ORDER BY d.department_id NULLS LAST,
         GROUPING(e.level),
         e.level;
