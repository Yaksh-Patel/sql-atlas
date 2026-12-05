-- Treats 2019 as an exclusive end (habit from half-open date ranges), so 2019 releases are dropped.
SELECT title_id, name, release_year, runtime_minutes
FROM titles
WHERE genre = 'documentary'
  AND release_year >= 2015 AND release_year < 2019
  AND runtime_minutes IS NOT NULL
ORDER BY runtime_minutes DESC, title_id
LIMIT 5;
