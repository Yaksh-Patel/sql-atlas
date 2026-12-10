-- Take the running MAX of the end date including the current piece, then compare each start with the previous row's running max (LAG) plus one day.
WITH pieces AS (
    SELECT absence_id, employee_id,
           GREATEST(starts_on, DATE '2025-01-01') AS starts,
           LEAST(ends_on, DATE '2025-12-31') AS ends
    FROM absences
    WHERE starts_on <= DATE '2025-12-31' AND ends_on >= DATE '2025-01-01'
),
running AS (
    SELECT *, MAX(ends) OVER (PARTITION BY employee_id ORDER BY starts, absence_id
                              ROWS UNBOUNDED PRECEDING) AS reach
    FROM pieces
),
flagged AS (
    SELECT *,
           CASE WHEN starts - LAG(reach) OVER (PARTITION BY employee_id ORDER BY starts, absence_id) <= 1
                THEN 0 ELSE 1 END AS new_spell
    FROM running
),
numbered AS (
    SELECT *, SUM(new_spell) OVER (PARTITION BY employee_id ORDER BY starts, absence_id) AS spell_no
    FROM flagged
),
spells AS (
    SELECT employee_id, MAX(ends) - MIN(starts) + 1 AS days
    FROM numbered
    GROUP BY employee_id, spell_no
)
SELECT employee_id, SUM(days) AS leave_days, COUNT(*) AS spells, MAX(days) AS longest_spell_days
FROM spells
GROUP BY employee_id
ORDER BY leave_days DESC, employee_id;
