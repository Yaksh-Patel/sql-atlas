-- No tie-breaker: titles with equal runtimes come back in whatever order the sort leaves them, and a tie at fifth place is cut arbitrarily.
SELECT title_id, name, release_year, runtime_minutes
FROM titles
WHERE genre = 'documentary'
  AND release_year BETWEEN 2015 AND 2019
  AND runtime_minutes IS NOT NULL
ORDER BY runtime_minutes DESC
LIMIT 5;
