-- Counts completed events rather than members, so a member who completed a step twice counts twice.
SELECT s.step_no,
       s.step_name,
       COUNT(e.user_id) AS members
FROM onboarding_steps s
LEFT JOIN checklist_events e
       ON e.step_no = s.step_no
      AND e.action = 'completed'
GROUP BY s.step_no, s.step_name
ORDER BY s.step_no;
