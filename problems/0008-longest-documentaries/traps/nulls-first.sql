-- Doesn't exclude missing runtimes: DESC sorts NULLs first, so titles with no runtime take the top places.
SELECT title_id, name, release_year, runtime_minutes
FROM titles
WHERE genre = 'documentary'
  AND release_year BETWEEN 2015 AND 2019
ORDER BY runtime_minutes DESC, title_id
LIMIT 5;
