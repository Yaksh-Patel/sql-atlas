-- Build the employee-course pairs, LEFT JOIN the completions on both employee and course in ON, and keep the pairs the join padded with NULLs.
SELECT e.employee_id, e.full_name, c.course_code
FROM employees AS e
JOIN courses AS c ON c.mandatory
LEFT JOIN training_completions AS t
       ON t.employee_id = e.employee_id
      AND t.course_code = c.course_code
WHERE e.left_on IS NULL
  AND t.completion_id IS NULL;
