-- Counts each step's members in a correlated subquery; a COUNT over no rows is already 0.
SELECT s.step_no,
       s.step_name,
       (SELECT COUNT(DISTINCT e.user_id)
        FROM checklist_events e
        WHERE e.step_no = s.step_no
          AND e.action = 'completed') AS members
FROM onboarding_steps s
ORDER BY s.step_no;
