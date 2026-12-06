-- Treats anyone named in a manager_id as a manager, so a current employee whose reports have all left is listed with zeros.
WITH RECURSIVE org AS (
    SELECT manager_id AS root_id, employee_id AS member_id, 1 AS depth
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
       COUNT(org.member_id) FILTER (WHERE org.depth = 1) AS direct_reports,
       COUNT(org.member_id) AS total_reports,
       COALESCE(MAX(org.depth), 0) AS levels_below
FROM employees m
LEFT JOIN org ON org.root_id = m.employee_id
WHERE m.left_on IS NULL
  AND m.employee_id IN (SELECT manager_id FROM employees)
GROUP BY m.employee_id, m.full_name
ORDER BY total_reports DESC, m.employee_id;
