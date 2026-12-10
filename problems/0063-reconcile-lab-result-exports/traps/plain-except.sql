-- Plain EXCEPT both ways: EXCEPT removes duplicates first, so a result on 3 lines of one export and 1 line of the other counts as present on both, and its 2 missing copies vanish.
WITH lab AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM lab_export
),
rec AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM record_export
)
SELECT 'record' AS missing_from, m.*
FROM (SELECT * FROM lab EXCEPT SELECT * FROM rec) AS m
UNION ALL
SELECT 'lab', m.*
FROM (SELECT * FROM rec EXCEPT SELECT * FROM lab) AS m;
