-- A contractor's completion is matched to an employee with the same name, so it settles the course for that employee.
SELECT e.employee_id, e.full_name, c.course_code
FROM employees AS e
CROSS JOIN courses AS c
WHERE c.mandatory
  AND e.left_on IS NULL
  AND NOT EXISTS (
      SELECT 1
      FROM training_completions AS t
      WHERE (t.employee_id = e.employee_id OR t.contractor_name = e.full_name)
        AND t.course_code = c.course_code
  );
