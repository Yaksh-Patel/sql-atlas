-- Number the qualifying titles with ROW_NUMBER() in the required order and keep the first five.
SELECT title_id, name, release_year, runtime_minutes
FROM (
    SELECT title_id, name, release_year, runtime_minutes,
           ROW_NUMBER() OVER (ORDER BY runtime_minutes DESC, title_id) AS rn
    FROM titles
    WHERE genre = 'documentary'
      AND release_year >= 2015 AND release_year <= 2019
      AND runtime_minutes IS NOT NULL
) ranked
WHERE rn <= 5
ORDER BY rn;
