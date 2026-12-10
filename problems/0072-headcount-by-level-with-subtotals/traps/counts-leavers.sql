-- No filter on left_on: people who have left are counted in every row, subtotal and total.
SELECT d.department_id,
       CASE WHEN GROUPING(d.department_id) = 1 THEN 'All departments'
            ELSE COALESCE(d.name, 'Unassigned')
       END AS department,
       CASE WHEN GROUPING(e.level) = 1 THEN 'All levels'
            ELSE e.level
       END AS level,
       COUNT(*) AS headcount
FROM employees e
LEFT JOIN departments d ON d.department_id = e.department_id
GROUP BY ROLLUP ((d.department_id, d.name), e.level)
ORDER BY GROUPING(d.department_id),
         d.department_id NULLS LAST,
         GROUPING(e.level),
         e.level;
