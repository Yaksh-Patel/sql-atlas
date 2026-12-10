-- Leaves out the mandatory filter, so optional courses nobody has to take end up on the to-do list.
SELECT e.employee_id, e.full_name, c.course_code
FROM employees AS e
CROSS JOIN courses AS c
WHERE e.left_on IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM training_completions AS t
      WHERE t.employee_id = e.employee_id
        AND t.course_code = c.course_code
  );
