-- Measures a spell as MAX(ends) - MIN(starts), forgetting that both days are included, so every spell is one day short.
WITH pieces AS (
    SELECT absence_id, employee_id,
           GREATEST(starts_on, DATE '2025-01-01') AS starts,
           LEAST(ends_on, DATE '2025-12-31') AS ends
    FROM absences
    WHERE starts_on <= DATE '2025-12-31'
      AND ends_on >= DATE '2025-01-01'
),
flagged AS (
    SELECT absence_id, employee_id, starts, ends,
           CASE WHEN starts <= MAX(ends) OVER (
                         PARTITION BY employee_id
                         ORDER BY starts, absence_id
                         ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) + 1
                THEN 0 ELSE 1 END AS new_spell
    FROM pieces
),
numbered AS (
    SELECT employee_id, starts, ends,
           SUM(new_spell) OVER (PARTITION BY employee_id
                                ORDER BY starts, absence_id) AS spell_no
    FROM flagged
),
spells AS (
    SELECT employee_id, MAX(ends) - MIN(starts) AS days
    FROM numbered
    GROUP BY employee_id, spell_no
)
SELECT employee_id,
       SUM(days) AS leave_days,
       COUNT(*) AS spells,
       MAX(days) AS longest_spell_days
FROM spells
GROUP BY employee_id
ORDER BY leave_days DESC, employee_id;
