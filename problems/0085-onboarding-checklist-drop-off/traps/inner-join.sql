-- An inner join keeps only steps that have a completed event, so a step nobody completed disappears instead of showing 0.
SELECT s.step_no,
       s.step_name,
       COUNT(DISTINCT e.user_id) AS members
FROM onboarding_steps s
JOIN checklist_events e
  ON e.step_no = s.step_no
 AND e.action = 'completed'
GROUP BY s.step_no, s.step_name
ORDER BY s.step_no;
