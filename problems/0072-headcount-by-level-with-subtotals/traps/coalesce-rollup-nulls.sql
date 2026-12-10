-- Labels the totals with COALESCE on the ROLLUP output: the staff with no department also have a NULL name, so their rows are labelled 'All departments' as if they were the grand total.
SELECT d.department_id,
       COALESCE(d.name, 'All departments') AS department,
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
