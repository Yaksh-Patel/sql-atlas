-- Cleans the test code but compares the unit as typed: 'mmol/L' and ' MMOL/L' look like different results, so a matching pair is reported both ways.
WITH lab AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, unit
    FROM lab_export
),
rec AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, unit
    FROM record_export
)
SELECT 'record' AS missing_from, m.*
FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m
UNION ALL
SELECT 'lab', m.*
FROM (SELECT * FROM rec EXCEPT ALL SELECT * FROM lab) AS m;
