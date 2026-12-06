-- Joins the direct reports and the walked organisation in one FROM: each organisation row repeats once per direct report, so total_reports is multiplied.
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
       COUNT(DISTINCT d.employee_id) AS direct_reports,
       COUNT(org.member_id) AS total_reports,
       MAX(org.depth) AS levels_below
FROM employees m
JOIN employees d ON d.manager_id = m.employee_id AND d.left_on IS NULL
JOIN org ON org.root_id = m.employee_id
GROUP BY m.employee_id, m.full_name
ORDER BY total_reports DESC, m.employee_id;
