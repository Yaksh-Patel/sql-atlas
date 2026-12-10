-- Counts members per step first, then joins the counts to the checklist and turns a missing count into 0 with COALESCE.
WITH done AS (
    SELECT step_no, COUNT(DISTINCT user_id) AS members
    FROM checklist_events
    WHERE action = 'completed'
    GROUP BY step_no
)
SELECT s.step_no,
       s.step_name,
       COALESCE(d.members, 0) AS members
FROM onboarding_steps s
LEFT JOIN done d ON d.step_no = s.step_no
ORDER BY s.step_no;
