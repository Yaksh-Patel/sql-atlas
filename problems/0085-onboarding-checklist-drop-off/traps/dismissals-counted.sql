-- Forgets the action column, so a member who only dismissed a step is counted as having completed it.
SELECT s.step_no,
       s.step_name,
       COUNT(DISTINCT e.user_id) AS members
FROM onboarding_steps s
LEFT JOIN checklist_events e ON e.step_no = s.step_no
GROUP BY s.step_no, s.step_name
ORDER BY s.step_no;
