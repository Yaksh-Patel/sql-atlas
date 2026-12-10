-- EXCEPT ALL both ways, but UNION instead of UNION ALL to stack them: UNION removes duplicate rows, so 2 identical missing copies of a result collapse into 1.
WITH lab AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM lab_export
),
rec AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM record_export
)
SELECT 'record' AS missing_from, m.*
FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m
UNION
SELECT 'lab', m.*
FROM (SELECT * FROM rec EXCEPT ALL SELECT * FROM lab) AS m;
