-- Numbers direct reports as level 0, so levels_below is one short.
WITH RECURSIVE org AS (
    SELECT manager_id AS root_id, employee_id AS member_id, 0 AS depth
    FROM employees
    WHERE left_on IS NULL AND manager_id IS NOT NULL
    UNION ALL
    SELECT org.root_id, e.employee_id, org.depth + 1
    FROM org
    JOIN employees e ON e.manager_id = org.member_id
    WHERE e.left_on IS NULL
)
SELECT m.employee_id,
       m.full_name,
       COUNT(*) FILTER (WHERE org.depth = 0) AS direct_reports,
       COUNT(*) AS total_reports,
       MAX(org.depth) AS levels_below
FROM org
JOIN employees m ON m.employee_id = org.root_id
GROUP BY m.employee_id, m.full_name
ORDER BY total_reports DESC, m.employee_id;
