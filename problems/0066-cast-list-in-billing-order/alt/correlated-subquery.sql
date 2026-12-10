-- Builds each title's list in a correlated subquery, so no GROUP BY is needed; a title with no credits gets NULL from the empty aggregate.
SELECT t.title_id,
       t.name,
       (SELECT STRING_AGG(c.performer, ', ' ORDER BY c.billing_position)
        FROM cast_credits c
        WHERE c.title_id = t.title_id) AS cast_list
FROM titles t
WHERE t.genre = 'drama'
  AND t.release_year BETWEEN 2021 AND 2023
ORDER BY t.title_id;
