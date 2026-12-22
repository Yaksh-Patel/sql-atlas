-- List who is in the base on each day from 30 April, then match each day's list to the day before's with a full join: only today means joined, only yesterday means left.
WITH active_days AS (
    SELECT DISTINCT user_id, occurred_at::date AS active_on
    FROM events
),
calendar AS (
    SELECT generate_series(date '2025-04-30', date '2025-05-31', interval '1 day')::date AS day
),
base AS (
    SELECT DISTINCT c.day, a.user_id
    FROM calendar AS c
    JOIN active_days AS a ON a.active_on BETWEEN c.day - 27 AND c.day
),
changes AS (
    SELECT COALESCE(t.day, y.day + 1) AS day,
           t.user_id AS today, y.user_id AS yesterday
    FROM base AS t
    FULL JOIN base AS y ON y.user_id = t.user_id AND y.day = t.day - 1
)
SELECT c.day,
       COUNT(h.today) AS active_base,
       COUNT(*) FILTER (WHERE h.today IS NOT NULL AND h.yesterday IS NULL) AS joined_base,
       COUNT(*) FILTER (WHERE h.today IS NULL AND h.yesterday IS NOT NULL) AS left_base
FROM calendar AS c
LEFT JOIN changes AS h ON h.day = c.day
WHERE c.day >= date '2025-05-01'
GROUP BY c.day
ORDER BY c.day;
