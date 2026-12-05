-- RANK() <= 5 keeps every title tied at fifth place, so the answer can have more than five rows.
SELECT title_id, name, release_year, runtime_minutes
FROM (
    SELECT title_id, name, release_year, runtime_minutes,
           RANK() OVER (ORDER BY runtime_minutes DESC) AS rk
    FROM titles
    WHERE genre = 'documentary'
      AND release_year BETWEEN 2015 AND 2019
      AND runtime_minutes IS NOT NULL
) ranked
WHERE rk <= 5
ORDER BY runtime_minutes DESC, title_id;
