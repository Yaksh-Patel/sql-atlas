-- Starts from the events and looks the names up afterwards: retired steps appear with a NULL name and an untouched step is missing.
SELECT e.step_no,
       s.step_name,
       COUNT(DISTINCT e.user_id) AS members
FROM checklist_events e
LEFT JOIN onboarding_steps s ON s.step_no = e.step_no
WHERE e.action = 'completed'
GROUP BY e.step_no, s.step_name
ORDER BY e.step_no;
