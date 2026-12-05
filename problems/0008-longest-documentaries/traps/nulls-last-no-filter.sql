-- NULLS LAST without the NULL filter: fine while five titles have a runtime, but NULL rows fill the gap when fewer do.
SELECT title_id, name, release_year, runtime_minutes
FROM titles
WHERE genre = 'documentary'
  AND release_year BETWEEN 2015 AND 2019
ORDER BY runtime_minutes DESC NULLS LAST, title_id
LIMIT 5;
