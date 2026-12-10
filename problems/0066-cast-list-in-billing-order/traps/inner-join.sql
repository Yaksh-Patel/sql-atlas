-- An inner join keeps only titles with at least one credit, so uncredited titles vanish instead of showing NULL.
SELECT t.title_id, t.name,
       STRING_AGG(c.performer, ', ' ORDER BY c.billing_position) AS cast_list
FROM titles t
JOIN cast_credits c ON c.title_id = t.title_id
WHERE t.genre = 'drama'
  AND t.release_year BETWEEN 2021 AND 2023
GROUP BY t.title_id, t.name
ORDER BY t.title_id;
