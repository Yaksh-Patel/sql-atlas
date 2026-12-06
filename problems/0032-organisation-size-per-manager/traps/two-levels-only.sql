-- Uses two self-joins instead of recursion, so it only sees direct reports and their reports, never anyone deeper.
SELECT m.employee_id,
       m.full_name,
       COUNT(DISTINCT r1.employee_id) AS direct_reports,
       COUNT(DISTINCT r1.employee_id) + COUNT(DISTINCT r2.employee_id) AS total_reports,
       CASE WHEN COUNT(r2.employee_id) > 0 THEN 2 ELSE 1 END AS levels_below
FROM employees m
JOIN employees r1 ON r1.manager_id = m.employee_id AND r1.left_on IS NULL
LEFT JOIN employees r2 ON r2.manager_id = r1.employee_id AND r2.left_on IS NULL
WHERE m.left_on IS NULL
GROUP BY m.employee_id, m.full_name
ORDER BY total_reports DESC, m.employee_id;
