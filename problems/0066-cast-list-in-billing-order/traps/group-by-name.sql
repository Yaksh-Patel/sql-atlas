-- Groups by the title's name alone, so a remake and its original (same name) are merged into one row with both casts.
SELECT MIN(t.title_id) AS title_id, t.name,
       STRING_AGG(c.performer, ', ' ORDER BY c.billing_position) AS cast_list
FROM titles t
LEFT JOIN cast_credits c ON c.title_id = t.title_id
WHERE t.genre = 'drama'
  AND t.release_year BETWEEN 2021 AND 2023
GROUP BY t.name
ORDER BY 1;
