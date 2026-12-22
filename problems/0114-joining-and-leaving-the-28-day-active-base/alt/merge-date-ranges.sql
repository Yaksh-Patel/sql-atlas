-- Let Postgres find the stays: each active date covers a range of 28 days, and range_agg merges the ranges that overlap or touch.
WITH stays AS (
    SELECT user_id, unnest(range_agg(daterange(occurred_at::date, occurred_at::date + 28))) AS stay
    FROM events
    GROUP BY user_id
)
SELECT g.d::date AS day,
       COUNT(*) FILTER (WHERE s.stay @> g.d::date)       AS active_base,
       COUNT(*) FILTER (WHERE lower(s.stay) = g.d::date) AS joined_base,
       COUNT(*) FILTER (WHERE upper(s.stay) = g.d::date) AS left_base
FROM generate_series(date '2025-05-01', date '2025-05-31', interval '1 day') AS g(d)
LEFT JOIN stays AS s
       ON g.d::date BETWEEN lower(s.stay) AND upper(s.stay)
GROUP BY g.d
ORDER BY g.d;
