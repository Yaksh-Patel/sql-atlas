-- Correlated NOT IN: once a contractor (NULL employee_id) has completed a course, x NOT IN (…, NULL) is never true and every row for that course disappears.
SELECT e.employee_id, e.full_name, c.course_code
FROM employees AS e
CROSS JOIN courses AS c
WHERE c.mandatory
  AND e.left_on IS NULL
  AND e.employee_id NOT IN (
      SELECT t.employee_id
      FROM training_completions AS t
      WHERE t.course_code = c.course_code
  );
