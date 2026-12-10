-- Reads "hasn't done this course" as "has a completion for some other course" (<> instead of NOT EXISTS): people with no completions at all vanish, and anyone with two different completions owes everything.
SELECT DISTINCT e.employee_id, e.full_name, c.course_code
FROM employees AS e
JOIN training_completions AS t ON t.employee_id = e.employee_id
JOIN courses AS c ON c.mandatory AND c.course_code <> t.course_code
WHERE e.left_on IS NULL;
