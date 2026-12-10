-- Separates the names with a bare comma, so 'Ana Ruiz,Tom Hale' doesn't match 'Ana Ruiz, Tom Hale'.
SELECT t.title_id, t.name,
       STRING_AGG(c.performer, ',' ORDER BY c.billing_position) AS cast_list
FROM titles t
LEFT JOIN cast_credits c ON c.title_id = t.title_id
WHERE t.genre = 'drama'
  AND t.release_year BETWEEN 2021 AND 2023
GROUP BY t.title_id, t.name
ORDER BY t.title_id;
