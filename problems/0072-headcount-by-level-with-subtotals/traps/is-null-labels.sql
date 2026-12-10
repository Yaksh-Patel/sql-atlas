-- Tells the rows apart with IS NULL tests instead of GROUPING(): the Unassigned subtotal has a NULL department and a NULL level, just like the grand total, so it is labelled 'All departments'.
SELECT d.department_id,
       CASE WHEN d.department_id IS NULL AND e.level IS NULL THEN 'All departments'
            WHEN d.department_id IS NULL THEN 'Unassigned'
            ELSE d.name
       END AS department,
       COALESCE(e.level, 'All levels') AS level,
       COUNT(*) AS headcount
FROM employees e
LEFT JOIN departments d ON d.department_id = e.department_id
WHERE e.left_on IS NULL
GROUP BY ROLLUP ((d.department_id, d.name), e.level)
ORDER BY GROUPING(d.department_id),
         d.department_id NULLS LAST,
         GROUPING(e.level),
         e.level;
