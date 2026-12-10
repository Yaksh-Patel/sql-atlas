-- Never merges: each absence's 2025 part is its own spell, so overlapping days are counted twice and overlapping absences count as separate spells.
WITH pieces AS (
    SELECT employee_id,
           LEAST(ends_on, DATE '2025-12-31') - GREATEST(starts_on, DATE '2025-01-01') + 1 AS days
    FROM absences
    WHERE starts_on <= DATE '2025-12-31'
      AND ends_on >= DATE '2025-01-01'
)
SELECT employee_id,
       SUM(days) AS leave_days,
       COUNT(*) AS spells,
       MAX(days) AS longest_spell_days
FROM pieces
GROUP BY employee_id
ORDER BY leave_days DESC, employee_id;
