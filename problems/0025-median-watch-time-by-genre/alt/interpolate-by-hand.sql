-- Interpolates by hand: number the sorted durations, find the two entries either side of 1 + p * (n - 1), and blend them.
WITH known AS (
    SELECT t.genre,
           p.seconds_watched::numeric AS secs,
           ROW_NUMBER() OVER (PARTITION BY t.genre ORDER BY p.seconds_watched) AS pos,
           COUNT(*) OVER (PARTITION BY t.genre) AS n
    FROM plays p
    JOIN titles t ON t.title_id = p.title_id
    WHERE p.seconds_watched IS NOT NULL
),
targets AS (
    SELECT DISTINCT genre, n, q, 1 + q * (n - 1) AS target
    FROM known
    CROSS JOIN (VALUES (0.5), (0.9)) AS pct (q)
),
blended AS (
    SELECT g.genre, g.n, g.q,
           lo.secs + (g.target - FLOOR(g.target)) * (hi.secs - lo.secs) AS secs
    FROM targets g
    JOIN known lo ON lo.genre = g.genre AND lo.pos = FLOOR(g.target)
    JOIN known hi ON hi.genre = g.genre AND hi.pos = CEIL(g.target)
)
SELECT genre,
       n AS plays,
       ROUND(MAX(secs) FILTER (WHERE q = 0.5) / 60, 2) AS median_minutes,
       ROUND(MAX(secs) FILTER (WHERE q = 0.9) / 60, 2) AS p90_minutes
FROM blended
GROUP BY genre, n;
