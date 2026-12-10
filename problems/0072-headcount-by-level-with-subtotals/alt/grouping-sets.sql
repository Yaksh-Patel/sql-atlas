-- Spells the three groupings out with GROUPING SETS (department and level, department alone, and the empty set for the grand total) and labels them with GROUPING().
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
WHERE e.left_on IS NULL
GROUP BY GROUPING SETS ((d.department_id, d.name, e.level),
                        (d.department_id, d.name),
                        ())
ORDER BY GROUPING(d.department_id),
         d.department_id NULLS LAST,
         GROUPING(e.level),
         e.level;
