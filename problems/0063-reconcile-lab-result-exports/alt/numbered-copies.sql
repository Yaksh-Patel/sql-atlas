-- Numbers the copies of each result within each export with ROW_NUMBER, then anti-joins with NOT EXISTS, comparing the nullable columns with IS NOT DISTINCT FROM and the copy numbers with =.
WITH lab AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM lab_export
),
rec AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM record_export
),
lab_n AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY patient_id, test_code, taken_on, value, unit) AS copy_no
    FROM lab
),
rec_n AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY patient_id, test_code, taken_on, value, unit) AS copy_no
    FROM rec
)
SELECT 'record' AS missing_from, l.patient_id, l.test_code, l.taken_on, l.value, l.unit
FROM lab_n l
WHERE NOT EXISTS (
    SELECT 1 FROM rec_n r
    WHERE r.patient_id = l.patient_id
      AND r.test_code = l.test_code
      AND r.taken_on = l.taken_on
      AND r.value IS NOT DISTINCT FROM l.value
      AND r.unit IS NOT DISTINCT FROM l.unit
      AND r.copy_no = l.copy_no
)
UNION ALL
SELECT 'lab', r.patient_id, r.test_code, r.taken_on, r.value, r.unit
FROM rec_n r
WHERE NOT EXISTS (
    SELECT 1 FROM lab_n l
    WHERE l.patient_id = r.patient_id
      AND l.test_code = r.test_code
      AND l.taken_on = r.taken_on
      AND l.value IS NOT DISTINCT FROM r.value
      AND l.unit IS NOT DISTINCT FROM r.unit
      AND l.copy_no = r.copy_no
);
