-- Walk upwards instead: pair every current employee with each of their ancestors and the distance to it, then group by ancestor.
WITH RECURSIVE ancestry AS (
    SELECT employee_id AS member_id, manager_id AS ancestor_id, 1 AS distance
    FROM employees
    WHERE left_on IS NULL AND manager_id IS NOT NULL
    UNION ALL
    SELECT a.member_id, e.manager_id, a.distance + 1
    FROM ancestry a
    JOIN employees e ON e.employee_id = a.ancestor_id
    WHERE e.manager_id IS NOT NULL
)
SELECT m.employee_id,
       m.full_name,
       SUM(CASE WHEN a.distance = 1 THEN 1 ELSE 0 END) AS direct_reports,
       COUNT(*) AS total_reports,
       MAX(a.distance) AS levels_below
FROM ancestry a
JOIN employees m ON m.employee_id = a.ancestor_id
GROUP BY m.employee_id, m.full_name
ORDER BY total_reports DESC, m.employee_id;
