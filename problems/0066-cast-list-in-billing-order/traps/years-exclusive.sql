-- Uses > and < on the years, which leaves out titles released in 2021 and 2023 themselves.
SELECT t.title_id, t.name,
       STRING_AGG(c.performer, ', ' ORDER BY c.billing_position) AS cast_list
FROM titles t
LEFT JOIN cast_credits c ON c.title_id = t.title_id
WHERE t.genre = 'drama'
  AND t.release_year > 2021 AND t.release_year < 2023
GROUP BY t.title_id, t.name
ORDER BY t.title_id;
