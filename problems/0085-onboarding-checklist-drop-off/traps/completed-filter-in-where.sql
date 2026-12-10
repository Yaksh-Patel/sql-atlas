-- Puts the completed test in WHERE: the NULL row a LEFT JOIN keeps for an empty step fails it, so steps with no completions vanish after all.
SELECT s.step_no,
       s.step_name,
       COUNT(DISTINCT e.user_id) AS members
FROM onboarding_steps s
LEFT JOIN checklist_events e ON e.step_no = s.step_no
WHERE e.action = 'completed'
GROUP BY s.step_no, s.step_name
ORDER BY s.step_no;
