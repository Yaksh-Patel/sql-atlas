-- Anti-join with LEFT JOIN ... IS NULL on all five columns: unit = unit is never true when both units are NULL, so every no-unit or unanalysed result looks missing; and any one matching line hides missing repeat copies.
WITH lab AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM lab_export
),
rec AS (
    SELECT patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM record_export
)
SELECT 'record' AS missing_from, l.patient_id, l.test_code, l.taken_on, l.value, l.unit
FROM lab l
LEFT JOIN rec r
       ON r.patient_id = l.patient_id
      AND r.test_code = l.test_code
      AND r.taken_on = l.taken_on
      AND r.value = l.value
      AND r.unit = l.unit
WHERE r.patient_id IS NULL
UNION ALL
SELECT 'lab', r.patient_id, r.test_code, r.taken_on, r.value, r.unit
FROM rec r
LEFT JOIN lab l
       ON l.patient_id = r.patient_id
      AND l.test_code = r.test_code
      AND l.taken_on = r.taken_on
      AND l.value = r.value
      AND l.unit = r.unit
WHERE l.patient_id IS NULL;
