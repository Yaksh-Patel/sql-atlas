-- Forgets that leavers owe nothing: people with a left_on date are still listed.
SELECT e.employee_id, e.full_name, c.course_code
FROM employees AS e
CROSS JOIN courses AS c
WHERE c.mandatory
  AND NOT EXISTS (
      SELECT 1
      FROM training_completions AS t
      WHERE t.employee_id = e.employee_id
        AND t.course_code = c.course_code
  );
