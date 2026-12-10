-- NOT IN over (employee, course) pairs is safe once the contractors' NULL employee_ids are filtered out of the subquery.
SELECT e.employee_id, e.full_name, c.course_code
FROM employees AS e
CROSS JOIN courses AS c
WHERE c.mandatory
  AND e.left_on IS NULL
  AND (e.employee_id, c.course_code) NOT IN (
      SELECT t.employee_id, t.course_code
      FROM training_completions AS t
      WHERE t.employee_id IS NOT NULL
  );
