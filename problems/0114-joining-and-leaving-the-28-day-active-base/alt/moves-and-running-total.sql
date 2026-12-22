-- Turn every joining and leaving into a +1 or -1 on its day, using LAG and LEAD, and let a running total over the whole history give the size of the base.
WITH active_days AS (
    SELECT DISTINCT user_id, occurred_at::date AS active_on
    FROM events
),
neighbours AS (
    SELECT user_id, active_on,
           LAG(active_on)  OVER (PARTITION BY user_id ORDER BY active_on) AS prev_on,
           LEAD(active_on) OVER (PARTITION BY user_id ORDER BY active_on) AS next_on
    FROM active_days
),
moves AS (
    SELECT active_on AS day, 1 AS joined, 0 AS gone
    FROM neighbours
    WHERE prev_on IS NULL OR active_on - prev_on > 28
    UNION ALL
    SELECT active_on + 28, 0, 1
    FROM neighbours
    WHERE next_on IS NULL OR next_on - active_on > 28
    UNION ALL
    SELECT generate_series(date '2025-05-01', date '2025-05-31', interval '1 day')::date, 0, 0
),
daily AS (
    SELECT day,
           SUM(SUM(joined) - SUM(gone)) OVER (ORDER BY day) AS active_base,
           SUM(joined) AS joined_base,
           SUM(gone)   AS left_base
    FROM moves
    GROUP BY day
)
SELECT day, active_base, joined_base, left_base
FROM daily
WHERE day BETWEEN date '2025-05-01' AND date '2025-05-31'
ORDER BY day;
