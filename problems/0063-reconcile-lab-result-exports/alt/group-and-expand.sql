-- Stacks both cleaned exports with a source tag, counts each result's copies per export with GROUP BY (which puts NULLs together), and expands the difference into rows with generate_series.
WITH lines AS (
    SELECT 'lab' AS src, patient_id, upper(trim(test_code)) AS test_code, taken_on, value, upper(trim(unit)) AS unit
    FROM lab_export
    UNION ALL
    SELECT 'record', patient_id, upper(trim(test_code)), taken_on, value, upper(trim(unit))
    FROM record_export
),
copies AS (
    SELECT patient_id, test_code, taken_on, value, unit,
           COUNT(*) FILTER (WHERE src = 'lab')    AS in_lab,
           COUNT(*) FILTER (WHERE src = 'record') AS in_record
    FROM lines
    GROUP BY patient_id, test_code, taken_on, value, unit
)
SELECT CASE WHEN in_lab > in_record THEN 'record' ELSE 'lab' END AS missing_from,
       patient_id, test_code, taken_on, value, unit
FROM copies
CROSS JOIN generate_series(1, abs(in_lab - in_record)) AS g(n)
WHERE in_lab <> in_record;
