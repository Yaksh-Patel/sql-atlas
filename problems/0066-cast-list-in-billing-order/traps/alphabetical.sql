-- Orders the names alphabetically instead of by billing position.
SELECT t.title_id, t.name,
       STRING_AGG(c.performer, ', ' ORDER BY c.performer) AS cast_list
FROM titles t
LEFT JOIN cast_credits c ON c.title_id = t.title_id
WHERE t.genre = 'drama'
  AND t.release_year BETWEEN 2021 AND 2023
GROUP BY t.title_id, t.name
ORDER BY t.title_id;
