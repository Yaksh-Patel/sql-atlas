-- Joins every event of the step and keeps only the completed ones inside the count with FILTER.
SELECT s.step_no,
       s.step_name,
       COUNT(DISTINCT e.user_id) FILTER (WHERE e.action = 'completed') AS members
FROM onboarding_steps s
LEFT JOIN checklist_events e ON e.step_no = s.step_no
GROUP BY s.step_no, s.step_name
ORDER BY s.step_no;
