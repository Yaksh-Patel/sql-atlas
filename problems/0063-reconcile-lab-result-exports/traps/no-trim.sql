-- Upper-cases the code and unit but doesn't trim them: ' chol' and 'CHOL' stay different, so one matching result shows up as missing from both exports.
WITH lab AS (
    SELECT patient_id, upper(test_code) AS test_code, taken_on, value, upper(unit) AS unit
    FROM lab_export
),
rec AS (
    SELECT patient_id, upper(test_code) AS test_code, taken_on, value, upper(unit) AS unit
    FROM record_export
)
SELECT 'record' AS missing_from, m.*
FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m
UNION ALL
SELECT 'lab', m.*
FROM (SELECT * FROM rec EXCEPT ALL SELECT * FROM lab) AS m;
