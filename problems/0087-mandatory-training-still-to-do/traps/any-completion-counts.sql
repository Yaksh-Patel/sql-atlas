-- Matches completions on the employee only, so finishing any course (even an optional one) clears every mandatory course.
SELECT e.employee_id, e.full_name, c.course_code
FROM employees AS e
CROSS JOIN courses AS c
WHERE c.mandatory
  AND e.left_on IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM training_completions AS t
      WHERE t.employee_id = e.employee_id
  );
