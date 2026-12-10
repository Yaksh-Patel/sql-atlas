-- Every pair owed, EXCEPT every pair completed, then join back to employees for the names.
WITH owed AS (
    SELECT e.employee_id, c.course_code
    FROM employees AS e
    CROSS JOIN courses AS c
    WHERE c.mandatory AND e.left_on IS NULL
    EXCEPT
    SELECT t.employee_id, t.course_code
    FROM training_completions AS t
)
SELECT o.employee_id, e.full_name, o.course_code
FROM owed AS o
JOIN employees AS e ON e.employee_id = o.employee_id;
