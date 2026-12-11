-- Values are rounded to 1 decimal place before comparing, so 5.44 and 5.4 count as the same result.
WITH lab AS (SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, round(value, 1) AS value, upper(trim(unit)) AS unit FROM lab_export),
rec AS (SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, round(value, 1) AS value, upper(trim(unit)) AS unit FROM record_export)
SELECT 'record' AS missing_from, m.* FROM (SELECT * FROM lab EXCEPT ALL SELECT * FROM rec) AS m
UNION ALL
SELECT 'lab', m.* FROM (SELECT * FROM rec EXCEPT ALL SELECT * FROM lab) AS m;
