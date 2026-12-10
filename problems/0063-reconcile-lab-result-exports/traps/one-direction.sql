-- Checks one direction only (lab EXCEPT ALL record): results that reached the record system but are missing from the lab export are never reported.
WITH lab AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM lab_export
),
rec AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM record_export
)
SELECT 'record' AS missing_from, m.*
FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m;
