WITH RECURSIVE org AS (
    -- Each current employee is one level below their own manager.
    SELECT manager_id AS root_id, employee_id AS member_id, 1 AS depth
    FROM employees
    WHERE left_on IS NULL AND manager_id IS NOT NULL
    UNION ALL
    -- Step down: the current reports of a member are one level further below the same root.
    SELECT org.root_id, e.employee_id, org.depth + 1
    FROM org
    JOIN employees e ON e.manager_id = org.member_id
    WHERE e.left_on IS NULL
)
SELECT m.employee_id,
       m.full_name,
       COUNT(*) FILTER (WHERE org.depth = 1) AS direct_reports,
       COUNT(*) AS total_reports,
       MAX(org.depth) AS levels_below
FROM org
JOIN employees m ON m.employee_id = org.root_id
GROUP BY m.employee_id, m.full_name
ORDER BY total_reports DESC, m.employee_id;
