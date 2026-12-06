-- Find the managers first, start a walk from each of them at level 0, and leave the manager's own row out when counting.
WITH RECURSIVE managers AS (
    SELECT m.employee_id, m.full_name
    FROM employees m
    WHERE m.left_on IS NULL
      AND EXISTS (SELECT 1 FROM employees r WHERE r.manager_id = m.employee_id AND r.left_on IS NULL)
),
walk AS (
    SELECT employee_id AS root_id, employee_id AS member_id, 0 AS depth
    FROM managers
    UNION ALL
    SELECT w.root_id, e.employee_id, w.depth + 1
    FROM walk w
    JOIN employees e ON e.manager_id = w.member_id AND e.left_on IS NULL
)
SELECT m.employee_id,
       m.full_name,
       COUNT(*) FILTER (WHERE w.depth = 1) AS direct_reports,
       COUNT(*) FILTER (WHERE w.depth > 0) AS total_reports,
       MAX(w.depth) AS levels_below
FROM managers m
JOIN walk w ON w.root_id = m.employee_id
GROUP BY m.employee_id, m.full_name
ORDER BY total_reports DESC, m.employee_id;
